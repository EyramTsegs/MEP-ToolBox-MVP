
import 'package:flutter/material.dart';
import '../utils/pipe_design.dart';
import '../widgets/result_card.dart';
import '../widgets/save_dialog.dart';

class PlumbingSizingScreen extends StatefulWidget {
 const PlumbingSizingScreen({super.key});
 @override State<PlumbingSizingScreen> createState()=>_PlumbingSizingScreenState();
}
class _Fixture {
 final int id;
 String type='Basin', name='', count='1', flow='', simultaneous='100';
 _Fixture(this.id);
}
class _PlumbingSizingScreenState extends State<PlumbingSizingScreen> {
 bool known=false;
 String series='PP-R SDR6';
 final fixtures=<_Fixture>[_Fixture(0)];
 int next=1;
 final values=<String,String>{'flow':'','length':'','pressure':'','residual':'','rise':'0','k':'0','roughness':'0.007','velocity':'1.5','peak':'','rating':'','od':'','bore':''};
 Map<String,dynamic>? result;
 Map<String,dynamic>? inputs;
 String? error;
 void clear(){result=null;inputs=null;error=null;}
 double parse(String s,String label,{bool positive=false}){
  final n=double.tryParse(s.trim());
  if(n==null||!n.isFinite||n<0||(positive&&n==0))throw ArgumentError('Enter a valid $label.');
  return n;
 }
 double n(String key,{bool positive=false})=>parse(values[key]!,key,positive:positive);
 Widget field(String key,String label)=>Padding(padding:const EdgeInsets.only(bottom:12),child:TextFormField(key:ValueKey(key),initialValue:values[key],keyboardType:const TextInputType.numberWithOptions(decimal:true),decoration:InputDecoration(labelText:label),onChanged:(v)=>setState((){values[key]=v;clear();})));
 void calculate(){
  try{
   var q=0.0,qty=0;
   final groups=<Map<String,dynamic>>[];
   if(known){q=n('flow',positive:true);}else{
    if(fixtures.isEmpty)throw ArgumentError('Add at least one fixture group.');
    for(final f in fixtures){
     final count=int.tryParse(f.count);
     if(count==null||count<=0)throw ArgumentError('Enter a positive whole fixture quantity.');
     final flow=parse(f.flow,'fixture rated flow',positive:true),use=parse(f.simultaneous,'simultaneous use');
     if(use>100)throw ArgumentError('Simultaneous use cannot exceed 100%.');
     if(f.type=='Custom'&&f.name.trim().isEmpty)throw ArgumentError('Name the custom fixture.');
     qty+=count;q+=count*flow*use/100;
     groups.add({'fixture':f.type=='Custom'?f.name:f.type,'quantity':count,'flowLs':flow,'simultaneousPercent':use});
    }
   }
   final available=n('pressure',positive:true)-n('residual',positive:true)-9.81*n('rise');
   if(n('rating',positive:true)<n('peak',positive:true))throw ArgumentError('Selected pipe operating pressure rating is below peak pressure including surge.');
   final sizes=series=='PP-R SDR6'?pprSizes:series=='PE100 SDR11'?peSizes:[PipeSize(n('od',positive:true),n('bore',positive:true))];
   final r=selectWaterPipe(sizes:sizes,flowLs:q,lengthM:n('length',positive:true),roughnessMm:n('roughness'),fittingsK:n('k'),maxVelocity:n('velocity',positive:true),availableLossKpa:available);
   setState((){error=null;result={...r,'fixtureCount':qty,'materialSeries':series,'residualKpa':n('pressure')-n('rise')*9.81-(r['lossKpa'] as num),'pipeDiameter':'${r['outsideDiameterMm']} mm OD / ${r['boreMm']} mm bore'};inputs={'quantity':qty,'fixtureGroups':groups,'mode':known?'known flow':'fixture schedule','material':series,...values};});
  } on ArgumentError catch(e){setState((){clear();error=e.message.toString();});}
 }
 @override Widget build(BuildContext context)=>Scaffold(appBar:AppBar(title:const Text('Water supply pipe sizing')),body:ListView(padding:const EdgeInsets.all(16),children:[
  const Text('Size one supply route at a time. For a shared main, include all downstream coincident demand; for branches, use pressure remaining after upstream losses. Water approximately 20°C; no automatic fixture-unit diversity or water hammer model.'),
  SwitchListTile(title:const Text('Enter known design flow instead'),value:known,onChanged:(v)=>setState((){known=v;clear();})),
  if(known)field('flow','Design flow (L/s)')else ...[
   for(final f in fixtures)Card(key:ValueKey(f.id),child:Padding(padding:const EdgeInsets.all(16),child:Column(children:[
    DropdownButtonFormField<String>(initialValue:f.type,isExpanded:true,decoration:const InputDecoration(labelText:'Fixture type'),items:['Basin','WC cistern','Shower','Sink','Bath','Bidet','Urinal','Washing machine','Dishwasher','Utility sink','Hose bib','Custom'].map((x)=>DropdownMenuItem(value:x,child:Text(x,overflow:TextOverflow.ellipsis))).toList(),onChanged:(v)=>setState((){f.type=v!;clear();})),
    if(f.type=='Custom')TextFormField(initialValue:f.name,decoration:const InputDecoration(labelText:'Fixture name'),onChanged:(v)=>setState((){f.name=v;clear();})),
    TextFormField(initialValue:f.count,keyboardType:TextInputType.number,decoration:const InputDecoration(labelText:'Quantity'),onChanged:(v)=>setState((){f.count=v;clear();})),
    TextFormField(initialValue:f.flow,keyboardType:const TextInputType.numberWithOptions(decimal:true),decoration:const InputDecoration(labelText:'Rated flow per fixture (L/s)'),onChanged:(v)=>setState((){f.flow=v;clear();})),
    TextFormField(initialValue:f.simultaneous,keyboardType:const TextInputType.numberWithOptions(decimal:true),decoration:const InputDecoration(labelText:'Coincident demand (%)'),onChanged:(v)=>setState((){f.simultaneous=v;clear();})),
    TextButton(onPressed:()=>setState((){fixtures.remove(f);clear();}),child:const Text('Remove group')),
   ]))),
   OutlinedButton(onPressed:()=>setState((){fixtures.add(_Fixture(next++));clear();}),child:const Text('Add fixture group')),
  ],
  DropdownButtonFormField<String>(initialValue:series,isExpanded:true,decoration:const InputDecoration(labelText:'Pipe dimensional series'),items:['PP-R SDR6','PE100 SDR11','Custom catalogue size'].map((x)=>DropdownMenuItem(value:x,child:Text(x,overflow:TextOverflow.ellipsis))).toList(),onChanged:(v)=>setState((){series=v!;clear();})),
  if(series=='Custom catalogue size')...[field('od','Manufacturer outside diameter (mm)'),field('bore','Manufacturer internal bore (mm)')],
  if(series!='Custom catalogue size')Text(series=='PP-R SDR6'?'Nominal dimensions: MPI PP-R SDR6 catalogue (mpi.ae).':'Nominal dimensions: TT Plast PE100 SDR11 catalogue (ttplast.com). Confirm local stock and tolerances.'),
  field('length','Actual route length (m)'),field('pressure','Available dynamic inlet pressure (kPa)'),field('residual','Required outlet residual pressure (kPa)'),field('rise','Elevation rise (m)'),
  field('k','Sum of fitting loss coefficients K'),field('roughness','Absolute roughness (mm)'),field('velocity','Maximum design velocity (m/s)'),
  const Text('Editable roughness and velocity are initial planning assumptions. Enter actual fitting coefficients and project limits.'),
  field('peak','Maximum operating pressure incl. surge (kPa)'),field('rating','Manufacturer allowable pressure at operating temperature (kPa)'),
  FilledButton(onPressed:calculate,child:const Text('Select pipe size')),
  if(error!=null)Text(error!,style:TextStyle(color:Theme.of(context).colorScheme.error)),
  if(result!=null)...[
   ResultCard(title:'Selected pipe',rows:[
    ResultRow('Dimensional series',series),
    ResultRow('Selected outside diameter','${result!['outsideDiameterMm']} mm'),
    ResultRow('Internal bore','${result!['boreMm']} mm'),
    for(final e in {'flowLs':'Design flow (L/s)','velocityMps':'Velocity (m/s)','lossKpa':'Pressure loss (kPa)','residualKpa':'Residual outlet pressure (kPa)'}.entries)ResultRow(e.value,(result![e.key] as num).toStringAsFixed(2)),
   ],note:'Smallest catalogue size meeting the entered limits. Verify actual pressure class, fittings, temperature, installation and local requirements.'),
   OutlinedButton(onPressed:()=>showSaveCalculationDialog(context,calcType:'plumbing',inputData:inputs!,outputData:result!),child:const Text('Save to project')),
  ],
 ]));
}
