import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:csv/csv.dart';
import 'package:share_plus/share_plus.dart';
import 'package:uuid/uuid.dart';
import 'package:intl/intl.dart';
import '../models/models.dart';
import '../models/estimate.dart';
import '../services/storage_service.dart';
import '../services/xlsx_export.dart';
import '../services/report_theme.dart';
import '../widgets/form_dialog.dart';

String _candidateLabel(dynamic candidate,String fallback){if(candidate is Map&&candidate['manufacturer'] is String&&candidate['model'] is String)return '${candidate['manufacturer']} ${candidate['model']}';return fallback;}
final _format = NumberFormat('#,##0.00','en_US');
String _gh(double n) => 'GH₵${_format.format(n)}';

Future<EstimateLine?> editEstimateLine(BuildContext context, {EstimateLine? line}) async {
  final fields = [TextEditingController(text:line?.description ?? ''),
    TextEditingController(text:line?.unit ?? 'No.'),
    TextEditingController(text:line?.quantity.toString() ?? '1'),
    TextEditingController(text:line?.materialRate.toString() ?? '0'),
    TextEditingController(text:line?.labourRate.toString() ?? '0'),
    TextEditingController(text:line?.notes ?? '')];
  String? error;
  try {
    return await showFormDialog<EstimateLine>(context:context,builder:(ctx)=>StatefulBuilder(
      builder:(ctx,refresh)=>AlertDialog(title:Text(line==null?'Add BOQ item':'Edit BOQ item'),
        content:SingleChildScrollView(child:Column(spacing:12,mainAxisSize:MainAxisSize.min,children:[
          for(var i=0;i<fields.length;i++) Padding(padding:const EdgeInsets.only(bottom:12),
            child:TextField(controller:fields[i],decoration:InputDecoration(labelText:
              ['Description','Unit','Quantity','Material rate (GHS/unit)','Labour rate (GHS/unit)','Notes'][i]),
              keyboardType:i>=2&&i<=4?const TextInputType.numberWithOptions(decimal:true):TextInputType.text)),
          PopupMenuButton<String>(tooltip:'Choose common BOQ unit',onSelected:(u)=>refresh(()=>fields[1].text=u),itemBuilder:(_)=>[for(final u in const ['No.','m','m²','m³','kg','L','set','roll','lot','pair']) PopupMenuItem(value:u,child:Text(u))],child:const ListTile(title:Text('Common measurement units'),trailing:Icon(Icons.arrow_drop_down))),
          if(error!=null)Text(error!,style:TextStyle(color:Theme.of(ctx).colorScheme.error)),
        ])),actions:[
          TextButton(onPressed:()=>Navigator.pop(ctx),child:const Text('Cancel')),
          FilledButton(onPressed:(){
            try {
              final v=EstimateLine(fields[0].text.trim(),fields[1].text.trim(),
                double.parse(fields[2].text),double.parse(fields[3].text),double.parse(fields[4].text),fields[5].text.trim());
              Navigator.pop(ctx,v);
            } catch(e){refresh(()=>error='Enter a description, unit and valid non-negative quantities and rates.');}
          },child:const Text('Apply')),
        ])));
  } finally { for(final c in fields){c.dispose();} }
}

class BoqGeneratorScreen extends StatefulWidget {
  const BoqGeneratorScreen({super.key});
  @override
  State<BoqGeneratorScreen> createState()=>_BoqGeneratorScreenState();
}
class _BoqGeneratorScreenState extends State<BoqGeneratorScreen>{
  final _store=StorageService.instance;
  List<Project> _projects=[];
  Project? _project;
  Estimate _estimate=Estimate();
  bool _busy=true;
  String? _error;
  @override
  void initState(){super.initState();_load();}
  void _message(String s){if(mounted)ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text(s)));}
  Future<Estimate> _newEstimate() async {final c=await _store.getCompany();return Estimate(company:c['company']??'',preparedBy:c['preparedBy']??'');}
  Future<void> _load() async{
    try{
      final projects=await _store.getProjects();
      final p=projects.isEmpty?null:projects.first;
      final estimate=p==null?null:(await _store.getEstimate(p.id)??await _newEstimate());
      if(mounted)setState((){_projects=projects;_project=p;_estimate=estimate??Estimate();_busy=false;_error=null;});
    }catch(e){if(mounted)setState((){_busy=false;_error='Unable to load estimates.';});}
  }
  Future<void> _select(Project p) async{
    setState(()=>_busy=true);
    try{
      final estimate=await _store.getEstimate(p.id)??await _newEstimate();
      if(mounted)setState((){_project=p;_estimate=estimate;});
    }catch(e){_message('Could not open estimate.');}
    finally{if(mounted)setState(()=>_busy=false);}
  }
  Estimate _withLines(List<EstimateLine> lines,{Set<String>? importedIds})=>Estimate(lines:lines,importedCalculationIds:importedIds??_estimate.importedCalculationIds,
    wastePercent:_estimate.wastePercent,overheadPercent:_estimate.overheadPercent,
    profitPercent:_estimate.profitPercent,taxPercent:_estimate.taxPercent,
    transport:_estimate.transport,company:_estimate.company,preparedBy:_estimate.preparedBy);
  Future<void> _save(Estimate next) async{
    final p=_project;if(p==null||_busy)return;
    setState(()=>_busy=true);
    try{await _store.saveEstimate(p.id,next);
      if(mounted)setState(()=>_estimate=next);
    }catch(e){_message('Could not save estimate. Previous data retained.');}
    finally{if(mounted)setState(()=>_busy=false);}
  }
  Future<void> _edit([int? index]) async{
    final line=await editEstimateLine(context,line:index==null?null:_estimate.lines[index]);
    if(line==null||!mounted)return;
    final lines=[..._estimate.lines];
    if(index==null){lines.add(line);}else{lines[index]=line;}
    try{await _save(_withLines(lines));}catch(e){_message('Estimate total is outside supported range.');}
  }
  Future<void> _remove(int i) async{
    final confirmed=await showDialog<bool>(context:context,builder:(ctx)=>AlertDialog(
      title:const Text('Remove item?'),content:Text(_estimate.lines[i].description),
      actions:[TextButton(onPressed:()=>Navigator.pop(ctx,false),child:const Text('Cancel')),
        TextButton(onPressed:()=>Navigator.pop(ctx,true),child:const Text('Remove'))]));
    if(confirmed==true&&mounted)await _save(_withLines([..._estimate.lines]..removeAt(i)));
  }
  Future<void> _settings() async{
    final e=_estimate;
    final c=[TextEditingController(text:e.company),TextEditingController(text:e.preparedBy),
      for(final n in [e.wastePercent,e.transport,e.overheadPercent,e.profitPercent,e.taxPercent])
        TextEditingController(text:n.toString())];
    String? error;
    try{
      final next=await showFormDialog<Estimate>(context:context,builder:(ctx)=>StatefulBuilder(builder:(ctx,refresh)=>AlertDialog(
        title:const Text('Estimate settings'),content:SingleChildScrollView(child:Column(spacing:12,mainAxisSize:MainAxisSize.min,children:[
          for(var i=0;i<c.length;i++)Padding(padding:const EdgeInsets.only(bottom:12),child:TextField(
            controller:c[i],decoration:InputDecoration(labelText:['Company name','Prepared by','Material wastage (%)',
            'Transport (GHS)','Overhead (%)','Profit markup (%)','Combined tax (%)'][i]),
            keyboardType:i<2?TextInputType.text:const TextInputType.numberWithOptions(decimal:true))),
          const Text('Wastage applies to materials only. Overhead applies to direct cost including transport; profit to direct cost plus overhead; tax to the pre-tax total. Enter your applicable tax; default is zero.'),
          if(error!=null)Text(error!,style:TextStyle(color:Theme.of(ctx).colorScheme.error)),
        ])),actions:[TextButton(onPressed:()=>Navigator.pop(ctx),child:const Text('Cancel')),
          FilledButton(onPressed:(){try{
            Navigator.pop(ctx,Estimate(lines:e.lines,importedCalculationIds:e.importedCalculationIds,company:c[0].text.trim(),preparedBy:c[1].text.trim(),
              wastePercent:double.parse(c[2].text),transport:double.parse(c[3].text),
              overheadPercent:double.parse(c[4].text),profitPercent:double.parse(c[5].text),taxPercent:double.parse(c[6].text)));
          }catch(ex){refresh(()=>error='Check the allowances and rates.');}},child:const Text('Save'))])));
      if(next!=null&&mounted)await _save(next);
    }finally{for(final ctrl in c){ctrl.dispose();}}
  }
  Future<void> _import() async{
    final p=_project;if(p==null||_busy)return;
    try{
      final calcs=await _store.getCalculationsForProject(p.id);
      if(!mounted||_project?.id!=p.id||_busy)return;
      final compatible=calcs.where((c)=>!_estimate.importedCalculationIds.contains(c.id)&&const ['Room electrical design','electrical','Automatic cable selection','Water supply network','Gravity drainage network','Generator capacity','cable','lighting','plumbing','ac'].contains(c.type)).toList();
      if(compatible.isEmpty){_message('No new compatible calculations to import.');return;}
      final selected=<String>{};
      final yes=await showDialog<bool>(context:context,builder:(ctx)=>StatefulBuilder(builder:(ctx,refresh)=>AlertDialog(
       title:const Text('Select calculation records'),content:SizedBox(width:500,child:SingleChildScrollView(child:Column(spacing:12,mainAxisSize:MainAxisSize.min,children:[
        const Text('Only new records are shown. Choose non-overlapping scopes and current revisions. Previously imported records stay excluded even if a draft line was removed. Older BOQs without import history require manual duplicate review.'),
        for(final c in compatible)CheckboxListTile(value:selected.contains(c.id),title:Text(c.label.isEmpty?c.type:c.label),subtitle:Text([c.type,c.building,c.floor,c.room,c.createdAt.toLocal().toString()].where((v)=>v.isNotEmpty).join(' · ')),onChanged:(v)=>refresh((){if(v==true){selected.add(c.id);}else{selected.remove(c.id);}})),
       ]))),actions:[TextButton(onPressed:()=>Navigator.pop(ctx,false),child:const Text('Cancel')),FilledButton(onPressed:selected.isEmpty?null:()=>Navigator.pop(ctx,true),child:const Text('Import selected'))])));
      if(yes!=true||!mounted||_project?.id!=p.id||_busy)return;
      final added=<EstimateLine>[];
      final imported={..._estimate.importedCalculationIds};
      for(final c in compatible.where((c)=>selected.contains(c.id)&&!imported.contains(c.id))){
        final before=added.length;
        final o=jsonDecode(c.outputJson) as Map<String,dynamic>;
        double qty(String key)=> (o[key] as num?)?.toDouble()??1;
        switch(c.type){
          case 'Room electrical design':
            if(o['routesSized']!=true||o['pathDropPass']!=true)break;
            void addRoute(String label,dynamic cable){
              if(cable is! Map||cable['areaMm2'] is! num||cable['lengthM'] is! num||cable['breakerA'] is! num)return;
              added.add(EstimateLine('$label — ${cable['areaMm2']} mm² ${cable['material']} / ${cable['insulation']} cable','m',(cable['lengthM'] as num).toDouble(),0,0,'Route length only; verify actual cores, PE, neutral, fittings and protection.'));
              added.add(EstimateLine('$label — trial ${cable['breakerA']} A protective device','No.',1,0,0,'Check fault rating, poles, trip curve and coordination.'));
            }
            final main=o['mainBoard'];if(main is Map){addRoute('Incoming main',main['cable']);added.add(EstimateLine('Main DB — minimum ${main['minimumWaysPerPhase']} ways per phase, ${main['trialIncomerA']} A trial incomer','No.',1,0,0,'Confirm assembly, busbar and enclosure ratings.'));}
            if(o['boards'] is List){for(final b in o['boards'] as List){if(b is Map){addRoute('Feeder ${b['name']}',b['feeder']);added.add(EstimateLine('${b['name']} — ${b['trialWaysPerPhase']??b['minimumWaysPerPhase']} ways per phase, ${b['trialIncomerA']} A trial incomer','No.',1,0,0,'Confirm assembly and spare way/module requirements.'));}}}
            if(o['circuits'] is List){for(final c in o['circuits'] as List){if(c is Map)addRoute('${c['board']} / ${c['name']} / ${c['phase']}',c['cable']);}}
            break;
          case 'electrical':
          case 'Automatic cable selection':
            if(o['areaMm2'] is num&&o['breakerA'] is num){
              added.add(EstimateLine('${_candidateLabel(o['breakerCandidate'],'Trial circuit breaker')} ${o['breakerA']} A','No.',1,0,0,'Confirm fault protection and device specification.'));
              final input=jsonDecode(c.inputJson) as Map<String,dynamic>;
              final design=input['cableDesign'];
              final length=design is Map?double.tryParse('${design['length']}'):null;
              added.add(EstimateLine('Selected power cable ${o['areaMm2']} mm²','m',length??0,0,0,'Route length only; verify conductor count, material, insulation and installation.'));
            }
            break;
          case 'Water supply network':
            if(o['segments'] is List){for(final segment in o['segments'] as List){if(segment is Map&&segment['outsideDiameterMm'] is num&&segment['lengthM'] is num){
              added.add(EstimateLine('Water pipe ${o['materialSeries']} ${segment['outsideDiameterMm']} mm OD — ${segment['name']}','m',(segment['lengthM'] as num).toDouble(),0,0,'Verify fittings, pressure class and route.'));
            }}}
            break;
          case 'Gravity drainage network':
            if(o['segments'] is List){for(final segment in o['segments'] as List){if(segment is Map&&segment['boreMm'] is num&&segment['lengthM'] is num){added.add(EstimateLine('Gravity drainage pipe ${segment['boreMm']} mm bore — ${segment['name']}','m',(segment['lengthM'] as num).toDouble(),0,0,'Confirm actual nominal size, fittings and pipe series.'));}}}
            break;
          case 'Generator capacity':
            if(o['manufacturerCandidate'] is Map){final candidate=o['manufacturerCandidate'] as Map;final d=candidate['data'];final rating=d is Map?d['${o['manufacturerDuty']}Kva']:null;added.add(EstimateLine('${_candidateLabel(candidate,'Trial generator')} — ${rating??'verify'} kVA ${o['manufacturerDuty']??''}','No.',1,0,0,'Manufacturer nameplate candidate; confirm voltage, duty and site rating. ${candidate['source']??''}'));}else if(o['trialKva'] is num)added.add(EstimateLine('Trial generator ${o['trialKva']} kVA','No.',1,0,0,'Confirm manufacturer rating, starting duty and site derating.'));
            break;
          case 'cable':
            added.add(EstimateLine('Power cable - size and length to verify','m',0,0,0,'Trial conductor only.'));
            break;
          case 'lighting':
            if(o['zones'] is List){for(final zone in o['zones'] as List){if(zone is Map&&zone['fittingsRequired'] is num){added.add(EstimateLine('${_candidateLabel(zone['manufacturerCandidate'],'LED fitting')} (${zone['wattsPerFitting']} W) — ${zone['room']??''}','No.',(zone['fittingsRequired'] as num).toDouble(),0,0,'Verify lighting layout.'));}}}else{added.add(EstimateLine('LED fitting (${o['wattsPerFitting']??18} W)','No.',qty('fittingsRequired'),0,0,'Verify lighting layout.'));}
            break;
          case 'plumbing':
            if(o['outsideDiameterMm'] is num&&o['lengthM'] is num){added.add(EstimateLine('Water pipe ${o['materialSeries']} ${o['outsideDiameterMm']} mm OD','m',(o['lengthM'] as num).toDouble(),0,0,'Verify pressure class and fittings.'));}else{added.add(EstimateLine('Water pipe - size and length to verify','m',0,0,0,'Verify actual nominal pipe size.'));}
            break;
          case 'ac':
            if(o['zones'] is List){for(final zone in o['zones'] as List){if(zone is Map&&zone['unitCount'] is num){added.add(EstimateLine('${_candidateLabel(zone['manufacturerCandidate'],'AC unit')} (${zone['recommendedSizeBtu']} BTU/h) — ${zone['room']??''}','No.',(zone['unitCount'] as num).toDouble(),0,0,'Preliminary capacity; verify selection.'));}}}else{added.add(EstimateLine('AC unit (${o['recommendedSizeBtu']??'verify'} BTU/h)','No.',qty('unitCount'),0,0,'Preliminary capacity; verify selection.'));}
            break;
        }
        if(added.length>before)imported.add(c.id);
      }
      if(!mounted||_project?.id!=p.id||_busy)return;
      if(added.isEmpty){_message('No compatible calculations to import.');return;}
      await _save(_withLines([..._estimate.lines,...added],importedIds:imported));
    }catch(e){_message('Could not import saved calculations.');}
  }
  Future<void> _library() async{
    final picked=await Navigator.push<EstimateLine>(context,MaterialPageRoute(builder:(_)=>const PriceLibraryScreen()));
    if(picked!=null&&mounted){
      final line=await editEstimateLine(context,line:picked);
      if(line!=null&&mounted){try{await _save(_withLines([..._estimate.lines,line]));}catch(e){_message('Estimate amount out of range.');}}
    }
  }
  List<List<dynamic>> _summary(Estimate e)=>[
    ['Materials',e.materials],['Labour',e.labour],['Material wastage (${e.wastePercent}%)',e.waste],
    ['Transport',money(e.transport)],['Overhead (${e.overheadPercent}%)',e.overhead],
    ['Profit markup (${e.profitPercent}%)',e.profit],['Before tax',e.beforeTax],
    ['Tax (${e.taxPercent}%)',e.tax],['Grand total',e.grandTotal]];
  // Prevent spreadsheet formula execution on user-entered text.
  String _safeCell(String s)=>RegExp(r'^[\s]*[=+\-@]|^[\t\r\n]').hasMatch(s)?"'$s":s;
  String _pdfText(String s)=>ReportTheme.text(s);
  Future<void> _export(String format) async{
    if(_project==null||_estimate.lines.isEmpty||_busy)return;
    final e=_estimate,p=_project!;
    setState(()=>_busy=true);
    try{
      final name='BOQ_${p.id}';
      if(format=='pdf'){
        final doc=pw.Document(theme:await ReportTheme.load());
        doc.addPage(pw.MultiPage(pageFormat:PdfPageFormat.a4.landscape,
          footer:(ctx)=>pw.Align(alignment:pw.Alignment.centerRight,child:pw.Text('Page ${ctx.pageNumber}')),
          build:(_)=>[
          ReportTheme.header(e.company.isEmpty?'Ikanos MEP ToolBox':e.company,'Bill of quantities | GHS | Draft estimate'),
          pw.SizedBox(height:8),
          pw.Text('Project: ${_pdfText(p.name)}'),
          if(p.client.isNotEmpty)pw.Text('Client: ${_pdfText(p.client)}'),
          if(p.location.isNotEmpty)pw.Text('Location: ${_pdfText(p.location)}'),
          if(p.reference.isNotEmpty)pw.Text('Reference: ${_pdfText(p.reference)}'),
          pw.Text('Date: ${DateFormat.yMMMd().format(DateTime.now())}'),
          if(e.preparedBy.isNotEmpty)pw.Text('Prepared by: ${_pdfText(e.preparedBy)}'),
          pw.SizedBox(height:12),
          pw.TableHelper.fromTextArray(headers:['Description','Qty','Unit','Material/unit','Labour/unit','Amount','Notes'],
            data:e.lines.map((l)=>[_pdfText(l.description),l.quantity.toString(),_pdfText(l.unit),
              l.materialRate.toStringAsFixed(2),l.labourRate.toStringAsFixed(2),l.total.toStringAsFixed(2),_pdfText(l.notes)]).toList(),
            headerDecoration:const pw.BoxDecoration(color:PdfColors.blue100),
            cellStyle:const pw.TextStyle(fontSize:9),headerStyle:pw.TextStyle(fontWeight:pw.FontWeight.bold,fontSize:9)),
          pw.SizedBox(height:12),
          pw.TableHelper.fromTextArray(headers:['Cost summary','GHS'],data:_summary(e).map((r)=>[r[0],(r[1] as double).toStringAsFixed(2)]).toList()),
          pw.SizedBox(height:8),pw.Text('User-entered rates and tax. Review all quantities and engineering specifications before use.'),
        ]));
        await Printing.sharePdf(bytes:await doc.save(),filename:'$name.pdf');
      }else{
        final sanitize=format=='csv';
        String cell(String text)=>sanitize?_safeCell(text):text;
        final rows=<List<dynamic>>[
          ['Company',cell(e.company)],['Project',cell(p.name)],['Prepared by',cell(e.preparedBy)],
          ['Currency','GHS'],['Description','Quantity','Unit','Material rate','Labour rate','Amount','Notes'],
          for(final l in e.lines)[cell(l.description),l.quantity,cell(l.unit),l.materialRate,l.labourRate,l.total,cell(l.notes)],
          [],..._summary(e)];
        final dir=await getTemporaryDirectory();final file=File('${dir.path}/$name.$format');
        if(format=='xlsx'){await file.writeAsBytes(XlsxExport.build(rows));}
        else{await file.writeAsString('\uFEFF'+const ListToCsvConverter().convert(rows));}
        await Share.shareXFiles([XFile(file.path)],text:'BOQ estimate (GHS)');
      }
    }catch(e){_message('Export failed. Try again.');}
    finally{if(mounted)setState(()=>_busy=false);}
  }
  @override
  Widget build(BuildContext context){
    return Scaffold(appBar:AppBar(title:const Text('BOQ & costing'),actions:[
      IconButton(tooltip:'Price library',onPressed:_busy||_project==null?null:_library,icon:const Icon(Icons.book_outlined)),
      IconButton(tooltip:'Estimate settings',onPressed:_busy||_project==null?null:_settings,icon:const Icon(Icons.tune)),
    ]),body:_busy?const Center(child:CircularProgressIndicator()):_error!=null?
      Center(child:Column(spacing:12,mainAxisSize:MainAxisSize.min,children:[Text(_error!),TextButton(onPressed:_load,child:const Text('Retry'))])):
      _project==null?const Center(child:Padding(padding:EdgeInsets.all(24),child:Text('Create a project in the Projects tab first.'))):
      ListView(padding:const EdgeInsets.all(16),children:[
        DropdownButtonFormField<Project>(initialValue:_project,isExpanded:true,decoration:const InputDecoration(labelText:'Project'),
          items:_projects.map((p)=>DropdownMenuItem(value:p,child:Text(p.name,overflow:TextOverflow.ellipsis))).toList(),
          onChanged:(p){if(p!=null)_select(p);}),
        const SizedBox(height:12),Text('Draft estimate • GHS',style:Theme.of(context).textTheme.titleLarge),
        const Text('Rates start at zero. Enter current supplier and labour rates; verify specifications and quantities. Changes save automatically.'),
        const SizedBox(height:12),
        Wrap(spacing:8,runSpacing:8,children:[
          FilledButton.icon(onPressed:()=>_edit(),icon:const Icon(Icons.add),label:const Text('Add item')),
          OutlinedButton.icon(onPressed:_import,icon:const Icon(Icons.download),label:const Text('Import calculations')),
          OutlinedButton.icon(onPressed:_library,icon:const Icon(Icons.book_outlined),label:const Text('Price library')),
        ]),
        const SizedBox(height:12),
        for(var i=0;i<_estimate.lines.length;i++) ...[
          Card(child:ListTile(title:Text(_estimate.lines[i].description),
            subtitle:Text('${_estimate.lines[i].quantity} ${_estimate.lines[i].unit} • Material ${_gh(_estimate.lines[i].materialRate)}/unit • Labour ${_gh(_estimate.lines[i].labourRate)}/unit\nAmount: ${_gh(_estimate.lines[i].total)}'),
            onTap:()=>_edit(i),trailing:IconButton(tooltip:'Remove item',onPressed:()=>_remove(i),icon:const Icon(Icons.delete_outline)))),
          const SizedBox(height:8),
        ],
        if(_estimate.lines.isEmpty)const Padding(padding:EdgeInsets.symmetric(vertical:12),child:Text('No BOQ items yet. Add manually or import a draft.')),
        Card(child:Padding(padding:const EdgeInsets.all(16),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
          Text('Cost summary',style:Theme.of(context).textTheme.titleLarge),
          for(final r in _summary(_estimate))Padding(padding:const EdgeInsets.symmetric(vertical:5),child:Row(children:[
            Expanded(child:Text(r[0] as String)),Text(_gh(r[1] as double),style:const TextStyle(fontWeight:FontWeight.w600))])),
        ]))),
        const SizedBox(height:12),
        OutlinedButton(onPressed:_settings,child:const Text('Edit allowances, tax and report details')),
        if(_estimate.lines.isNotEmpty)Wrap(spacing:8,children:[
          FilledButton.icon(onPressed:()=>_export('pdf'),icon:const Icon(Icons.picture_as_pdf),label:const Text('Share PDF')),
          OutlinedButton.icon(onPressed:()=>_export('csv'),icon:const Icon(Icons.table_chart),label:const Text('Share CSV')),
          OutlinedButton.icon(onPressed:()=>_export('xlsx'),icon:const Icon(Icons.table_view),label:const Text('Share Excel')),
        ]),
      ]));
  }
}

class PriceLibraryScreen extends StatefulWidget{
  const PriceLibraryScreen({super.key});
  @override
  State<PriceLibraryScreen> createState()=>_PriceLibraryScreenState();
}
class _PriceLibraryScreenState extends State<PriceLibraryScreen>{
  final _store=StorageService.instance;
  List<MapEntry<String,EstimateLine>> _prices=[];
  bool _busy=true;
  String? _error;
  @override
  void initState(){super.initState();_load();}
  Future<void> _load() async{
    try{final rows=await _store.getPrices();
      if(mounted)setState((){_prices=rows;_busy=false;_error=null;});
    }catch(e){if(mounted)setState((){_busy=false;_error='Unable to load price library.';});}
  }
  Future<void> _edit([MapEntry<String,EstimateLine>? entry]) async{
    final line=await editEstimateLine(context,line:entry?.value);
    if(line==null||!mounted)return;
    setState(()=>_busy=true);
    try{await _store.savePrice(entry?.key??const Uuid().v4(),line);await _load();}
    catch(e){if(mounted)setState((){_busy=false;_error='Could not save price.';});}
  }
  Future<void> _delete(String id) async{
    final ok=await showDialog<bool>(context:context,builder:(ctx)=>AlertDialog(title:const Text('Delete saved rate?'),
      content:const Text('Existing estimates will not change.'),actions:[
        TextButton(onPressed:()=>Navigator.pop(ctx,false),child:const Text('Cancel')),
        FilledButton(onPressed:()=>Navigator.pop(ctx,true),child:const Text('Delete'))]));
    if(ok!=true||!mounted)return;
    setState(()=>_busy=true);
    try{await _store.deletePrice(id);await _load();}
    catch(e){if(mounted)setState((){_busy=false;_error='Could not delete price.';});}
  }
  @override
  Widget build(BuildContext context)=>Scaffold(appBar:AppBar(title:const Text('Offline price library')),
    floatingActionButton:FloatingActionButton(onPressed:_busy?null:()=>_edit(),child:const Icon(Icons.add)),
    body:_busy?const Center(child:CircularProgressIndicator()):ListView(padding:const EdgeInsets.fromLTRB(16,16,16,80),children:[
      if(_error!=null)Text(_error!),
      const Text('Save your supplier and labour rates. Tap an entry to use it in a BOQ. Existing estimates keep their original rates.'),
      const SizedBox(height:12),
      if(_prices.isEmpty)const Text('No rates saved. Use + to add one.'),
      for(final entry in _prices)Card(child:ListTile(title:Text(entry.value.description),
        subtitle:Text('Material ${_gh(entry.value.materialRate)} • Labour ${_gh(entry.value.labourRate)} / ${entry.value.unit}'),
        onTap:()=>Navigator.pop(context,entry.value),trailing:PopupMenuButton<String>(
          onSelected:(v){if(v=='edit'){_edit(entry);}else{_delete(entry.key);}},
          itemBuilder:(_)=>const [PopupMenuItem(value:'edit',child:Text('Edit')),PopupMenuItem(value:'delete',child:Text('Delete'))]))),
    ]));
}
