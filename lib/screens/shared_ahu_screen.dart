import 'package:flutter/material.dart';
import '../utils/network_services.dart';
import '../widgets/result_card.dart';
import '../widgets/save_dialog.dart';

class SharedAhuScreen extends StatefulWidget{
 const SharedAhuScreen({super.key});
 @override State<SharedAhuScreen> createState()=>_SharedAhuScreenState();
}
class _SharedAhuScreenState extends State<SharedAhuScreen>{
 final settings={'basis':'','population':'','primary':''};
 final zones=<Map<String,String>>[];
 Map<String,dynamic>? result,inputs;
 String? error;
 void clear(){result=null;inputs=null;error=null;}
 double n(Map<String,String> m,String k){final v=double.tryParse(m[k]??'');if(v==null||!v.isFinite)throw ArgumentError('Enter valid $k.');return v;}
 Widget field(Map<String,String> m,String k,String label,{bool numeric=true})=>Padding(padding:const EdgeInsets.only(bottom:8),child:TextFormField(initialValue:m[k],keyboardType:numeric?const TextInputType.numberWithOptions(decimal:true):TextInputType.text,decoration:InputDecoration(labelText:label),onChanged:(v)=>setState((){m[k]=v;clear();})));
 void calculate(){setState(clear);try{
  if(settings['basis']!.trim().isEmpty)throw ArgumentError('Identify the applicable ventilation design basis and edition.');
  final r=sharedAhuVentilation([for(final m in zones)AhuZone(m['name']!,n(m,'people'),n(m,'area'),n(m,'rp'),n(m,'ra'),n(m,'ez'),n(m,'primary'))],systemPeople:n(settings,'population'),systemPrimaryLs:n(settings,'primary'));
  setState((){result=r;inputs={...settings,'zones':zones.map((m)=>Map<String,String>.from(m)).toList()};});
 }on ArgumentError catch(e){setState(()=>error=e.message.toString());}}
 String fmt(dynamic n)=>(n as num).toStringAsFixed(3);
 @override Widget build(BuildContext context)=>Scaffold(appBar:AppBar(title:const Text('Shared air-handler ventilation')),body:ListView(padding:const EdgeInsets.all(16),children:[
  const Text('Single-supply recirculating system, one design condition at a time. Uses the ASHRAE 62.1-2022 Appendix A-style single-supply ventilation-rate procedure. Enter approved occupancy rates and distribution effectiveness; evaluate every relevant heating, cooling and minimum airflow condition. Not suitable for secondary recirculation or unverified local minimum rates.'),
  field(settings,'basis','Approved ventilation basis / edition',numeric:false),field(settings,'population','Simultaneous system population'),field(settings,'primary','Expected system primary airflow (L/s) at design condition'),
  for(var i=0;i<zones.length;i++)Card(key:ObjectKey(zones[i]),child:Padding(padding:const EdgeInsets.all(12),child:Column(children:[
   Text('Zone ${i+1}'),field(zones[i],'name','Zone name',numeric:false),field(zones[i],'people','Design occupants'),field(zones[i],'area','Floor area (m²)'),field(zones[i],'rp','Outdoor air per person (L/s)'),field(zones[i],'ra','Outdoor air per area (L/s/m²)'),field(zones[i],'ez','Air distribution effectiveness'),field(zones[i],'primary','Minimum zone primary airflow (L/s)'),
   TextButton(onPressed:()=>setState((){zones.removeAt(i);clear();}),child:const Text('Remove zone')),
  ]))),
  OutlinedButton(onPressed:zones.length>=100?null:()=>setState((){zones.add({'name':'Zone ${zones.length+1}','people':'','area':'','rp':'','ra':'','ez':'1','primary':''});clear();}),child:const Text('Add zone')),
  FilledButton(onPressed:calculate,child:const Text('Calculate outdoor intake')),
  if(error!=null)Text(error!,style:TextStyle(color:Theme.of(context).colorScheme.error)),
  if(result!=null)...[
   ResultCard(title:'Outdoor intake and critical-zone efficiency',rows:[for(final e in {'populationDiversity':'Population diversity','uncorrectedOutdoorLs':'Uncorrected outdoor air (L/s)','systemEfficiency':'System ventilation efficiency','outdoorSupplyLs':'Required outdoor intake (L/s)','outdoorSupplyM3h':'Required outdoor intake (m³/h)','actualOutdoorFraction':'Actual intake fraction'}.entries)ResultRow(e.value,fmt(result![e.key]))],note:'Calculate exhaust/makeup air, system pressure balance, controls and other design conditions separately. Rates and code applicability remain project inputs.'),
   for(final r in result!['zones'] as List)ResultCard(title:r['name'] as String,rows:[ResultRow('Zone outdoor air (L/s)',fmt(r['outdoorZoneLs'])),ResultRow('Zone outdoor fraction',fmt(r['zoneOutdoorFraction'])),ResultRow('Zone efficiency',fmt(r['zoneEfficiency']))]),
   OutlinedButton(onPressed:()=>showSaveCalculationDialog(context,calcType:'Shared AHU ventilation',inputData:inputs!,outputData:result!),child:const Text('Save to project')),
  ],
 ]));
}
