import 'package:flutter/material.dart';
import '../utils/pipe_design.dart';
import '../utils/network_design.dart';
import '../widgets/result_card.dart';
import '../widgets/save_dialog.dart';

class WaterNetworkScreen extends StatefulWidget{
 const WaterNetworkScreen({super.key});
 @override State<WaterNetworkScreen> createState()=>_WaterNetworkScreenState();
}
class _WaterNetworkScreenState extends State<WaterNetworkScreen>{
 String series='PP-R SDR6';
 final settings={'inlet':'','velocity':'1.5','roughness':'0.007','rating':'','peak':''};
 final rows=<Map<String,String>>[{'name':'Main','parent':'0','flow':'0','length':'','rise':'0','k':'0','pressure':'0'}];
 Map<String,dynamic>? result,inputs;
 String? error;
 void clear(){result=null;inputs=null;error=null;}
 double n(String? s,String label){final v=double.tryParse(s??'');if(v==null||!v.isFinite)throw ArgumentError('Enter valid $label.');return v;}
 Widget field(Map<String,String> m,String key,String label,{bool numeric=true})=>Padding(padding:const EdgeInsets.only(bottom:8),child:TextFormField(initialValue:m[key],decoration:InputDecoration(labelText:label),keyboardType:numeric?const TextInputType.numberWithOptions(decimal:true,signed:true):TextInputType.text,onChanged:(v)=>setState((){m[key]=v;clear();})));
 void calculate(){setState(clear);try{
  final rating=n(settings['rating'],'allowable operating pressure'),peak=n(settings['peak'],'maximum pressure including surge');
  if(rating<=0||peak<=0||rating<peak||peak<n(settings['inlet'],'inlet pressure'))throw ArgumentError('Pipe allowable pressure must cover peak pressure, including inlet pressure and surge.');
  final branches=<WaterBranch>[];
  for(final r in rows){final parent=int.tryParse(r['parent']!);if(parent==null)throw ArgumentError('Parent must be a whole segment number.');branches.add(WaterBranch(parent-1,r['name']!,n(r['flow'],'local demand'),n(r['length'],'length'),n(r['rise'],'rise'),n(r['k'],'fitting K'),n(r['pressure'],'residual pressure')));}
  final r=sizeWaterNetwork(branches:branches,sizes:series=='PP-R SDR6'?pprSizes:peSizes,inletKpa:n(settings['inlet'],'inlet pressure'),maxVelocity:n(settings['velocity'],'velocity limit'),roughnessMm:n(settings['roughness'],'roughness'));
  if((r['segments'] as List).any((s)=>(s['residualKpa'] as num)>rating))throw ArgumentError('A flowing node exceeds the entered allowable pressure.');
  setState((){result={...r,'materialSeries':series};inputs={'materialSeries':series,...settings,'branches':rows.map((v)=>Map<String,String>.from(v)).toList()};});
 }on ArgumentError catch(e){setState(()=>error=e.message.toString());}}
 @override Widget build(BuildContext context)=>Scaffold(appBar:AppBar(title:const Text('Water supply network')),body:ListView(padding:const EdgeInsets.all(16),children:[
  const Text('Branched network with fixed simultaneous local demands. Enter the parent segment number (0 = supply); each parent must appear before its children. Enter local demand only, not the downstream total. No loops, pressure-dependent demands or automatic diversity.'),
  DropdownButtonFormField<String>(initialValue:series,items:['PP-R SDR6','PE100 SDR11'].map((s)=>DropdownMenuItem(value:s,child:Text(s))).toList(),onChanged:(v)=>setState((){series=v!;clear();}),decoration:const InputDecoration(labelText:'Pipe series')),
  field(settings,'inlet','Dynamic supply pressure (kPa)'),field(settings,'velocity','Maximum velocity (m/s)'),field(settings,'roughness','Absolute roughness (mm)'),field(settings,'peak','Maximum pressure anywhere incl. surge (kPa)'),field(settings,'rating','Allowable pipe pressure at temperature (kPa)'),
  for(var i=0;i<rows.length;i++)Card(key:ObjectKey(rows[i]),child:Padding(padding:const EdgeInsets.all(12),child:Column(children:[
   Text('Segment ${i+1}'),field(rows[i],'name','Segment name',numeric:false),field(rows[i],'parent','Parent segment (0 = supply)'),field(rows[i],'flow','Local simultaneous demand (L/s)'),field(rows[i],'length','Length (m)'),field(rows[i],'rise','Elevation rise (m; negative if falling)'),field(rows[i],'k','Sum of fitting K'),field(rows[i],'pressure','Minimum node residual (kPa)'),
   if(i==rows.length-1&&i>0)TextButton(onPressed:()=>setState((){rows.removeLast();clear();}),child:const Text('Remove last segment')),
  ]))),
  OutlinedButton(onPressed:rows.length>=80?null:()=>setState((){rows.add({'name':'Branch ${rows.length+1}','parent':'1','flow':'','length':'','rise':'0','k':'0','pressure':''});clear();}),child:const Text('Add segment')),
  FilledButton(onPressed:calculate,child:const Text('Size network')),
  if(error!=null)Text(error!,style:TextStyle(color:Theme.of(context).colorScheme.error)),
  if(result!=null)...[
   ResultCard(title:'Selected network',rows:[ResultRow('Supply flow','${(result!['totalFlowLs'] as num).toStringAsFixed(2)} L/s'),ResultRow('Minimum residual','${(result!['minimumResidualKpa'] as num).toStringAsFixed(2)} kPa')],note:'All entered velocity and flowing residual constraints passed. Greedy selection is feasible, not a minimum-cost optimization. Check static pressure, surge, actual fittings, operating temperature and code separately.'),
   for(final r in result!['segments'] as List)ResultCard(title:r['name'] as String,rows:[ResultRow('Pipe','${r['outsideDiameterMm']} mm OD / ${r['boreMm']} mm bore'),ResultRow('Downstream flow','${(r['flowLs'] as num).toStringAsFixed(2)} L/s'),ResultRow('Residual','${(r['residualKpa'] as num).toStringAsFixed(2)} kPa'),ResultRow('Loss','${(r['lossKpa'] as num).toStringAsFixed(2)} kPa')]),
   OutlinedButton(onPressed:()=>showSaveCalculationDialog(context,calcType:'Water supply network',inputData:inputs!,outputData:result!),child:const Text('Save to project')),
  ],
 ]));
}
