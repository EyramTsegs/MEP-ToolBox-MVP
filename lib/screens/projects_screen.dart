import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:uuid/uuid.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import '../models/models.dart';
import '../utils/space_catalog.dart';
import '../services/storage_service.dart';
import '../services/report_theme.dart';
import '../widgets/form_dialog.dart';

String _area(CalculationRecord c)=>[c.building,c.floor,c.room].where((s)=>s.isNotEmpty).join(' / ');
String _pretty(String raw){
 try{return const JsonEncoder.withIndent('  ').convert(jsonDecode(raw));}catch(_){return raw;}
}
String _pdf(String s)=>ReportTheme.text(s);

class ProjectsScreen extends StatefulWidget{
 const ProjectsScreen({super.key});
 @override
 State<ProjectsScreen> createState()=>_ProjectsScreenState();
}
class _ProjectsScreenState extends State<ProjectsScreen>{
 final _store=StorageService.instance;
 List<Project> _projects=[];
 String _query='',_error='';
 bool _busy=true;
 @override
 void initState(){super.initState();_load();}
 Future<void> _load()async{
  try{final rows=await _store.getProjects();if(mounted)setState((){_projects=rows;_error='';});}
  catch(e){if(mounted)setState(()=>_error='Unable to load projects.');}
  finally{if(mounted)setState(()=>_busy=false);}
 }
 Future<void> _edit([Project? p])async{
  final ctrls=[for(final text in [p?.name??'',p?.client??'',p?.location??'',p?.reference??'',p?.notes??''])TextEditingController(text:text)];
  String type=p?.type??'residential';
  final types=[...spaceCatalog.keys.map((c)=>c.toLowerCase()),'institutional','other'];
  if(!types.contains(type))type='other';
  String? error;
  try{
   final result=await showFormDialog<Project>(context:context,builder:(ctx)=>StatefulBuilder(builder:(ctx,refresh)=>AlertDialog(
    title:Text(p==null?'New project':'Edit project'),
    content:SingleChildScrollView(child:Column(spacing:12,mainAxisSize:MainAxisSize.min,children:[
      for(var i=0;i<ctrls.length;i++)Padding(padding:const EdgeInsets.only(bottom:12),child:TextField(controller:ctrls[i],
        decoration:InputDecoration(labelText:['Project name','Client','Site location','Project reference','Notes'][i]))),
      DropdownButtonFormField<String>(initialValue:type,decoration:const InputDecoration(labelText:'Project type'),
        items:types.map((t)=>DropdownMenuItem(value:t,child:Text(t))).toList(),onChanged:(v)=>refresh(()=>type=v??type)),
      if(error!=null)Text(error!),
    ])),actions:[TextButton(onPressed:()=>Navigator.pop(ctx),child:const Text('Cancel')),
     FilledButton(onPressed:(){
      if(ctrls[0].text.trim().isEmpty){refresh(()=>error='Enter a project name.');return;}
      FocusScope.of(ctx).unfocus();
      Navigator.pop(ctx,Project(id:p?.id??const Uuid().v4(),name:ctrls[0].text.trim(),type:type,
       client:ctrls[1].text.trim(),location:ctrls[2].text.trim(),reference:ctrls[3].text.trim(),notes:ctrls[4].text.trim(),
       createdAt:p?.createdAt??DateTime.now()));
     },child:const Text('Save'))])));
   if(result!=null&&mounted){setState(()=>_busy=true);try{await _store.saveProject(result);await _load();}catch(e){_fail();}}
  }finally{for(final c in ctrls){c.dispose();}}
 }
 void _fail(){if(mounted)setState((){_busy=false;_error='Unable to complete the operation.';});}
 Future<void> _action(Project p,String action)async{
  if(action=='edit'){await _edit(p);return;}
  final yes=await showDialog<bool>(context:context,builder:(ctx)=>AlertDialog(
   title:Text(action=='duplicate'?'Duplicate project?':'Delete project?'),
   content:Text(action=='duplicate'?'Creates an independent copy including calculations and estimate.':'Permanently removes this project, calculations and estimate.'),
   actions:[TextButton(onPressed:()=>Navigator.pop(ctx,false),child:const Text('Cancel')),
   FilledButton(onPressed:()=>Navigator.pop(ctx,true),child:Text(action=='duplicate'?'Duplicate':'Delete'))]));
  if(yes!=true||!mounted)return;
  setState(()=>_busy=true);
  try{if(action=='duplicate'){await _store.duplicateProject(p);}else{await _store.deleteProject(p.id);}await _load();}
  catch(e){_fail();}
 }
 @override
 Widget build(BuildContext context){
  final q=_query.toLowerCase();
  final matches=_projects.where((p)=>[p.name,p.client,p.location,p.reference,p.type].join(' ').toLowerCase().contains(q)).toList();
  return Scaffold(appBar:AppBar(title:const Text('Projects'),actions:[IconButton(tooltip:'New project',onPressed:_busy?null:()=>_edit(),icon:const Icon(Icons.add))]),
   body:_busy?const Center(child:CircularProgressIndicator()):Column(children:[
    Padding(padding:const EdgeInsets.all(16),child:TextField(decoration:const InputDecoration(labelText:'Search projects',prefixIcon:Icon(Icons.search)),onChanged:(v)=>setState(()=>_query=v.trim()))),
    if(_error.isNotEmpty)Text(_error),
    Expanded(child:matches.isEmpty?Center(child:Text(_projects.isEmpty?'No projects yet. Tap + to create one.':'No matching projects.')):
     RefreshIndicator(onRefresh:_load,child:ListView.separated(padding:const EdgeInsets.fromLTRB(16,0,16,16),itemCount:matches.length,
      separatorBuilder:(_,__)=>const SizedBox(height:8),itemBuilder:(ctx,i){
       final p=matches[i];
       return Card(child:ListTile(leading:const CircleAvatar(child:Icon(Icons.folder_open)),title:Text(p.name),
        subtitle:Text([p.type,p.client,p.location,p.reference].where((s)=>s.isNotEmpty).join(' • ')),
        onTap:()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>ProjectDetailScreen(project:p))).then((_)=>_load()),
        trailing:PopupMenuButton<String>(onSelected:(v)=>_action(p,v),itemBuilder:(_)=>const [
          PopupMenuItem(value:'edit',child:Text('Edit')),PopupMenuItem(value:'duplicate',child:Text('Duplicate')),PopupMenuItem(value:'delete',child:Text('Delete'))])));
      }))),
   ]));
 }
}
class ProjectDetailScreen extends StatefulWidget{
 final Project project;
 const ProjectDetailScreen({super.key,required this.project});
 @override
 State<ProjectDetailScreen> createState()=>_ProjectDetailScreenState();
}
class _ProjectDetailScreenState extends State<ProjectDetailScreen>{
 List<CalculationRecord> _records=[];
 bool _busy=true;
 String _query='',_error='';
 @override
 void initState(){super.initState();_load();}
 Future<void> _load()async{
  try{final rows=await StorageService.instance.getCalculationsForProject(widget.project.id);
   if(mounted)setState((){_records=rows;_error='';});}
  catch(e){if(mounted)setState(()=>_error='Unable to load calculations.');}
  finally{if(mounted)setState(()=>_busy=false);}
 }
 Future<void> _remove(CalculationRecord c)async{
  final yes=await showDialog<bool>(context:context,builder:(ctx)=>AlertDialog(title:const Text('Delete calculation?'),
   content:const Text('This does not change any previously saved BOQ.'),actions:[
   TextButton(onPressed:()=>Navigator.pop(ctx,false),child:const Text('Cancel')),
   FilledButton(onPressed:()=>Navigator.pop(ctx,true),child:const Text('Delete'))]));
  if(yes!=true||!mounted)return;
  try{await StorageService.instance.deleteCalculation(c.id);await _load();}
  catch(e){if(mounted)setState(()=>_error='Unable to delete calculation.');}
 }
 Future<void> _report()async{
  setState(()=>_busy=true);
  try{
   final profile=await StorageService.instance.getCompany(), p=widget.project;
   final doc=pw.Document(theme:await ReportTheme.load());
   doc.addPage(pw.MultiPage(pageFormat:PdfPageFormat.a4,
    footer:(ctx)=>pw.Align(alignment:pw.Alignment.centerRight,child:pw.Text('Page ${ctx.pageNumber}')),
    build:(_)=>[
     ReportTheme.header(profile['company']?.isNotEmpty==true?profile['company']!:'Ikanos MEP ToolBox','Preliminary calculation report'),
     pw.SizedBox(height:8),
     if((profile['phone']??'').isNotEmpty||(profile['email']??'').isNotEmpty)pw.Text(_pdf([profile['phone']??'',profile['email']??''].where((v)=>v.isNotEmpty).join(' | '))),
     pw.Text(_pdf('Project: ${p.name}\nClient: ${p.client}\nLocation: ${p.location}\nReference: ${p.reference}\nPrepared by: ${profile['preparedBy']??''}')),
     pw.SizedBox(height:12),
     for(final c in _records)...[
      pw.Text(_pdf(c.label.isEmpty?c.type:'${c.label} - ${c.type}'),style:pw.TextStyle(fontWeight:pw.FontWeight.bold,fontSize:14)),
      pw.Text(_pdf('${_area(c)} | ${DateFormat.yMMMd().format(c.createdAt)}')),
      pw.Text('Inputs',style:pw.TextStyle(fontWeight:pw.FontWeight.bold)),
      for(final entry in (jsonDecode(c.inputJson) as Map).entries)pw.Text(_pdf('${entry.key}: ${entry.value}')),
      pw.Text('Results',style:pw.TextStyle(fontWeight:pw.FontWeight.bold)),
      for(final entry in (jsonDecode(c.outputJson) as Map).entries)pw.Text(_pdf('${entry.key}: ${entry.value}')),
      pw.SizedBox(height:12),
     ],
     pw.Text('Saved preliminary results; verify all assumptions and applicable design requirements.'),
    ]));
   await Printing.sharePdf(bytes:await doc.save(),filename:'MEP_Report_${p.id}.pdf');
  }catch(e){if(mounted)setState(()=>_error='Unable to export report.');}
  finally{if(mounted)setState(()=>_busy=false);}
 }
 @override
 Widget build(BuildContext context){
  final p=widget.project,q=_query.toLowerCase();
  final matches=_records.where((c)=>[c.type,c.label,c.building,c.floor,c.room].join(' ').toLowerCase().contains(q)).toList();
  return Scaffold(appBar:AppBar(title:Text(p.name),actions:[IconButton(tooltip:'Share full calculation report',icon:const Icon(Icons.picture_as_pdf),onPressed:_busy||_records.isEmpty?null:_report)]),
   body:_busy?const Center(child:CircularProgressIndicator()):Column(children:[
    Padding(padding:const EdgeInsets.all(16),child:Column(spacing:12,crossAxisAlignment:CrossAxisAlignment.stretch,children:[
     Text([p.client,p.location,p.reference].where((s)=>s.isNotEmpty).join(' • ')),
     if(p.notes.isNotEmpty)Text(p.notes),
     const SizedBox(height:8),
     TextField(decoration:const InputDecoration(labelText:'Search label, tool, building, floor or room',prefixIcon:Icon(Icons.search)),onChanged:(v)=>setState(()=>_query=v.trim())),
    ])),
    if(_error.isNotEmpty)Text(_error),
    Expanded(child:matches.isEmpty?Center(child:Text(_records.isEmpty?'No saved calculations.':'No matching calculations.')):
     ListView.separated(padding:const EdgeInsets.fromLTRB(16,0,16,16),itemCount:matches.length,separatorBuilder:(_,__)=>const SizedBox(height:8),
      itemBuilder:(ctx,i){final c=matches[i];return Card(child:ListTile(
       leading:const Icon(Icons.calculate),title:Text(c.label.isEmpty?c.type:c.label),
       subtitle:Text([c.type,_area(c),DateFormat.yMMMd().format(c.createdAt)].where((s)=>s.isNotEmpty).join(' • ')),
       onTap:()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>CalculationDetailScreen(record:c))),
       trailing:IconButton(tooltip:'Delete calculation',icon:const Icon(Icons.delete_outline),onPressed:()=>_remove(c))));})),
   ]));
 }
}
class CalculationDetailScreen extends StatelessWidget{
 final CalculationRecord record;
 const CalculationDetailScreen({super.key,required this.record});
 @override
 Widget build(BuildContext context){
  final input=_pretty(record.inputJson),output=_pretty(record.outputJson);
  return Scaffold(appBar:AppBar(title:Text(record.label.isEmpty?record.type:record.label),actions:[
   IconButton(tooltip:'Copy calculation',icon:const Icon(Icons.copy),onPressed:()async{
    await Clipboard.setData(ClipboardData(text:'${record.type}\n${_area(record)}\nInputs\n$input\nResults\n$output'));
    if(context.mounted)ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('Calculation copied.')));
   })]),body:ListView(padding:const EdgeInsets.all(16),children:[
    if(_area(record).isNotEmpty)Text(_area(record)),
    Text('Inputs',style:Theme.of(context).textTheme.titleLarge),SelectableText(input),
    const SizedBox(height:20),Text('Results',style:Theme.of(context).textTheme.titleLarge),SelectableText(output),
    const SizedBox(height:16),const Text('Verify saved results and assumptions before use.'),
   ]));
 }
}
