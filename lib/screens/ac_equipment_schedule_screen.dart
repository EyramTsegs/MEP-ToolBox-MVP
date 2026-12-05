import 'package:flutter/material.dart';
import '../widgets/save_dialog.dart';

class AcEquipmentScheduleScreen extends StatefulWidget {
 const AcEquipmentScheduleScreen({super.key});
 @override
 State<AcEquipmentScheduleScreen> createState()=>_AcEquipmentScheduleScreenState();
}
class _AcRow {
 final fields=[for(final v in ['','1','','','230','0.9','R32','','','','']) TextEditingController(text:v)];
 void dispose(){for(final c in fields)c.dispose();}
}
class _AcEquipmentScheduleScreenState extends State<AcEquipmentScheduleScreen>{
 final rows=[_AcRow()], retired=<_AcRow>[];
 bool refrigerant=false;
 String? error;
 List<Map<String,dynamic>>? result;
 @override
 void dispose(){for(final r in [...rows,...retired])r.dispose();super.dispose();}
 void clear(){result=null;error=null;}
 double number(_AcRow r,int i,{bool positive=false}){
 final n=double.tryParse(r.fields[i].text);
 if(n==null||!n.isFinite||n<0||(positive&&n==0))throw ArgumentError('Enter valid non-negative values; quantities, ratings and voltage must be positive.');
 return n;
 }
 void calculate(){
 setState(clear);
 try{
 final out=<Map<String,dynamic>>[];
 for(final r in rows){
 final name=r.fields[0].text.trim(),q=number(r,1,positive:true);
 if(name.isEmpty||q!=q.roundToDouble())throw ArgumentError('Name each system and enter a whole quantity.');
 if(refrigerant){
 final gas=r.fields[6].text.trim();
 if(gas.isEmpty)throw ArgumentError('Enter refrigerant type.');
 final factory=number(r,7,positive:true),covered=number(r,8),actual=number(r,9),rate=number(r,10);
 final extra=(actual>covered?actual-covered:0)*rate/1000*q;
 out.add({'room':name,'quantity':q.toInt(),'refrigerant':gas.toUpperCase(),'factoryKg':factory*q,'additionalKg':extra,'totalKg':factory*q+extra});
 }else{
 final btu=number(r,2,positive:true),kw=number(r,3,positive:true),v=number(r,4,positive:true),pf=number(r,5,positive:true);
 if(pf>1)throw ArgumentError('Power factor cannot exceed 1.');
 out.add({'room':name,'quantity':q.toInt(),'capacityBtu':btu*q,'electricalInputKw':kw*q,'singlePhaseCurrentA':kw*1000*q/v/pf,'voltage':v});
 }}
 setState(()=>result=out);
 }on ArgumentError catch(e){setState(()=>error=e.message.toString());}
 }
 Widget field(_AcRow r,int i,String label)=>TextField(controller:r.fields[i],decoration:InputDecoration(labelText:label),keyboardType:i==0||i==6?TextInputType.text:const TextInputType.numberWithOptions(decimal:true),onChanged:(_)=>setState(clear));
 @override
 Widget build(BuildContext context){
 final out=result;
 final gasTotals=<String,double>{},extraTotals=<String,double>{};
 if(out!=null&&refrigerant){for(final r in out){final g=r['refrigerant'] as String;gasTotals[g]=(gasTotals[g]??0)+(r['totalKg'] as double);extraTotals[g]=(extraTotals[g]??0)+(r['additionalKg'] as double);}}
 return Scaffold(appBar:AppBar(title:const Text('Building AC schedule')),body:ListView(padding:const EdgeInsets.all(16),children:[
 SwitchListTile(title:const Text('Refrigerant charge schedule'),value:refrigerant,onChanged:(v)=>setState((){refrigerant=v;clear();})),
 Text(refrigerant?'Use manufacturer charge instructions and actual pipe lengths. Additional charge assumes a linear rate beyond the covered length; verify permitted lengths and any exceptions.':'Enter selected single-phase AC units and actual electrical nameplate input. Cooling capacity is not electrical input.'),
 const SizedBox(height:24),
 Text('Building overview: ${rows.length} system groups',style:Theme.of(context).textTheme.titleMedium),
 const SizedBox(height:12),
 OutlinedButton(onPressed:()=>setState((){rows.add(_AcRow());clear();}),child:const Text('Add room / AC system')),
 for(final r in rows)Card(key:ObjectKey(r),child:ExpansionTile(maintainState:true,initiallyExpanded:r==rows.first,title:Text('${(rows.indexOf(r)+1).toString().padLeft(2,'0')} · ${r.fields[0].text.isEmpty?'AC system':r.fields[0].text}'),children:[Padding(padding:const EdgeInsets.all(16),child:Column(spacing:12,children:[
 field(r,0,'Room / system name'),field(r,1,'Quantity of identical systems'),
 if(refrigerant)...[field(r,6,'Refrigerant type'),field(r,7,'Factory charge per system (kg)'),field(r,8,'Factory-covered pipe length (m)'),field(r,9,'Actual pipe length (m)'),field(r,10,'Manufacturer additional charge (g/m)')]
 else ...[field(r,2,'Cooling capacity per unit (BTU/h)'),field(r,3,'Electrical input per unit (kW)'),field(r,4,'Single-phase voltage (V)'),field(r,5,'Power factor')],
 if(rows.length>1)TextButton(onPressed:()=>setState((){rows.remove(r);retired.add(r);clear();}),child:const Text('Remove system')),
 ]))])),
 const SizedBox(height:24),
 FilledButton(onPressed:calculate,child:const Text('Calculate building total')),
 if(error!=null)Text(error!,style:TextStyle(color:Theme.of(context).colorScheme.error)),
 if(out!=null)...[
 for(final r in out)ListTile(title:Text(r['room'].toString()),subtitle:Text(refrigerant?'${r['refrigerant']}: ${r['totalKg']} kg total; ${r['additionalKg']} kg additional':'${r['electricalInputKw']} kW; ${r['singlePhaseCurrentA']} A at ${r['voltage']} V')),
 if(refrigerant)for(final g in gasTotals.keys)Text('$g: ${gasTotals[g]!.toStringAsFixed(3)} kg total; ${extraTotals[g]!.toStringAsFixed(3)} kg additional')
 else ...[Text('Total cooling capacity: ${out.fold<double>(0,(s,r)=>s+(r['capacityBtu'] as double))} BTU/h'),Text('Total electrical input: ${out.fold<double>(0,(s,r)=>s+(r['electricalInputKw'] as double)).toStringAsFixed(3)} kW'),const Text('Individual circuit currents are not a balanced three-phase feeder current.')],
 OutlinedButton(onPressed:()=>showSaveCalculationDialog(context,calcType:refrigerant?'ac_refrigerant':'ac',inputData:{'systems':out},outputData:{'systems':out,if(refrigerant)...{'totalKgByType':gasTotals,'additionalKgByType':extraTotals}else ...{'electricalInputKw':out.fold<double>(0,(s,r)=>s+(r['electricalInputKw'] as double)),'unitCount':out.fold<int>(0,(s,r)=>s+(r['quantity'] as int))}}),child:const Text('Save schedule to project')),
 ]
 ]));
 }
}
