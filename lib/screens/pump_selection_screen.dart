import 'package:flutter/material.dart';
import '../utils/pump_curves.dart';
import 'equipment_library_screen.dart';
import '../widgets/result_card.dart';
import '../widgets/save_dialog.dart';

class PumpSelectionScreen extends StatefulWidget{
 const PumpSelectionScreen({super.key});
 @override State<PumpSelectionScreen> createState()=>_PumpSelectionScreenState();
}
class _PumpSelectionScreenState extends State<PumpSelectionScreen>{
 final settings={'design':'','static':'','loss':'','maximum':'','npsha':'','margin':''};
 final models=<Map<String,String>>[];
 List<Map<String,dynamic>>? result;
 Map<String,dynamic>? inputs;
 String? error;
 void clear(){result=null;inputs=null;error=null;}
 double n(String? s,String label){final v=double.tryParse(s??'');if(v==null||!v.isFinite)throw ArgumentError('Enter valid $label.');return v;}
 Widget field(Map<String,String> m,String k,String label,{bool numeric=true,int lines=1})=>Padding(padding:const EdgeInsets.only(bottom:8),child:TextFormField(initialValue:m[k],maxLines:lines,keyboardType:numeric?const TextInputType.numberWithOptions(decimal:true):TextInputType.multiline,decoration:InputDecoration(labelText:label),onChanged:(v)=>setState((){m[k]=v;clear();})));
 Future<void> loadModel()async{try{final r=await chooseEquipment(context,'Water pump');if(r!=null&&mounted)setState((){models.add({'model':'${r.title} — ${r.conditions}','source':'${r.source} · ${r.revision}',for(final k in ['motor','min','max','curve'])k:r.data[k]??''});clear();});}catch(e){if(mounted)setState(()=>error='Unable to load equipment reference.');}}
 void calculate(){setState(clear);try{
  if(models.isEmpty)throw ArgumentError('Add at least one manufacturer pump.');
  final out=<Map<String,dynamic>>[];
  for(final m in models){
   final points=<PumpPoint>[];
   for(final line in m['curve']!.split('\n').where((s)=>s.trim().isNotEmpty)){
    final v=line.split(',');if(v.length!=4)throw ArgumentError('Each curve row requires four comma-separated numbers.');
    points.add(PumpPoint(n(v[0],'curve flow'),n(v[1],'curve head'),n(v[2],'curve efficiency'),n(v[3],'curve NPSHr')));
   }
   out.add(evaluatePump(PumpCandidate(m['model']!,m['source']!,n(m['motor'],'motor rating'),n(m['min'],'minimum flow'),n(m['max'],'maximum flow'),points),designFlow:n(settings['design'],'design flow'),staticHead:n(settings['static'],'static head'),designLoss:n(settings['loss'],'design friction loss'),maxFlow:n(settings['maximum'],'maximum system flow'),npsha:n(settings['npsha'],'available NPSH'),npshMargin:n(settings['margin'],'required NPSH margin')));
  }
  out.sort((a,b){final x=(b['pass']==true?1:0).compareTo(a['pass']==true?1:0);if(x!=0)return x;return ((a['shaftKw'] as num?)??double.infinity).compareTo((b['shaftKw'] as num?)??double.infinity);});
  setState((){result=out;inputs={...settings,'models':models.map((m)=>Map<String,String>.from(m)).toList()};});
 }on ArgumentError catch(e){setState(()=>error=e.message.toString());}}
 @override Widget build(BuildContext context)=>Scaffold(appBar:AppBar(title:const Text('Manufacturer pump selection')),body:ListView(padding:const EdgeInsets.all(16),children:[
  const Text('Compare actual manufacturer curves at the calculated system operating point (water, fixed speed, H = static head + friction × (Q/Qdesign)²). Enter measured or catalogue data for the same impeller and speed. No extrapolation.'),
  field(settings,'design','Minimum design flow (m³/h)'),field(settings,'static','Static head including required terminal pressure (m)'),field(settings,'loss','Friction head at design flow (m)'),field(settings,'maximum','Maximum permissible system flow (m³/h)'),field(settings,'npsha','Minimum available NPSH over operating range (m)'),field(settings,'margin','Required NPSH margin (m)'),
  for(var i=0;i<models.length;i++)Card(key:ObjectKey(models[i]),child:Padding(padding:const EdgeInsets.all(12),child:Column(children:[
   field(models[i],'model','Model, speed and impeller',numeric:false),field(models[i],'source','Manufacturer datasheet source and revision',numeric:false),field(models[i],'motor','Motor shaft rating (kW)'),field(models[i],'min','Manufacturer minimum permitted flow (m³/h)'),field(models[i],'max','Manufacturer maximum permitted flow (m³/h)'),
   field(models[i],'curve','Curve rows: m³/h, m head, efficiency %, NPSHr m',numeric:false,lines:5),
   TextButton(onPressed:()=>setState((){models.removeAt(i);clear();}),child:const Text('Remove candidate')),
  ]))),
  OutlinedButton(onPressed:models.length>=20?null:()=>setState((){models.add({'model':'','source':'','motor':'','min':'','max':'','curve':''});clear();}),child:const Text('Add manufacturer candidate')),
  OutlinedButton(onPressed:models.length>=20?null:loadModel,child:const Text('Load water pump from library')),
  FilledButton(onPressed:calculate,child:const Text('Compare candidates')),
  if(error!=null)Text(error!,style:TextStyle(color:Theme.of(context).colorScheme.error)),
  if(result!=null)...[
   Text(result!.any((r)=>r['pass']==true)?'Passing candidates sorted by estimated shaft power.':'No candidate meets all entered checks.'),
   for(final r in result!)ResultCard(title:r['model'] as String,isWarning:r['pass']!=true,rows:[ResultRow('Duty check',r['reason'] as String),for(final e in {'flowM3h':'Operating flow (m³/h)','headM':'Operating head (m)','shaftKw':'Shaft power (kW)','efficiencyPercent':'Pump efficiency (%)','npshrM':'NPSHr (m)'}.entries)if(r[e.key]!=null)ResultRow(e.value,(r[e.key] as num).toStringAsFixed(2)),ResultRow('Data source',r['source'] as String)],note:'Verify manufacturer tolerances, maximum shaft power over the entire operating range, control strategy, motor efficiency, materials and application approvals. Not fire pump listing verification.'),
   OutlinedButton(onPressed:()=>showSaveCalculationDialog(context,calcType:'Manufacturer pump selection',inputData:inputs!,outputData:{'candidates':result!}),child:const Text('Save to project')),
  ],
 ]));
}
