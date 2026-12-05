import 'package:flutter/material.dart';
import '../utils/zone_design.dart';
import '../models/equipment_record.dart';
import '../utils/catalogue_matches.dart';
import 'equipment_library_screen.dart';
import '../utils/space_catalog.dart';
import '../widgets/space_picker.dart';
import '../widgets/result_card.dart';
import '../widgets/engineering_input.dart';
import '../widgets/save_dialog.dart';

class LightingDesignScreen extends StatefulWidget{
 const LightingDesignScreen({super.key});
 @override
 State<LightingDesignScreen> createState()=>_LightingDesignScreenState();
}
class _LightingZone{
 final int id;
 String room='',category='Residential';
 bool dimensions=true;
 EquipmentRecord? model;
 int modelRevision=0;
 final fields={for(final e in {'name':'','area':'','length':'','width':'','lux':'','lumens':'3000','watts':'18','uf':'0.7','mf':'0.8'}.entries)e.key:TextEditingController(text:e.value)};
 _LightingZone(this.id);
 double n(String k)=>double.tryParse(fields[k]!.text.trim())??double.nan;
 String get name=>fields['name']!.text.trim().isNotEmpty?fields['name']!.text.trim():room;
 Map<String,dynamic> calculate(){
  final length=dimensions?n('length'):null,width=dimensions?n('width'):null;
  final area=dimensions?length!*width!:n('area');
  return {'room':name,if(model!=null&&n('lumens')==equipmentNumber(model!,'lumens')&&n('watts')==equipmentNumber(model!,'watts'))'manufacturerCandidate':model!.toJson(),'buildingCategory':category,'roomType':room,'targetLux':n('lux'),'lumensPerFitting':n('lumens'),'wattsPerFitting':n('watts'),'utilisationFactor':n('uf'),'maintenanceFactor':n('mf'),...lightingZone(area:area,lux:n('lux'),lumens:n('lumens'),watts:n('watts'),uf:n('uf'),mf:n('mf'),length:length,width:width)};
 }
 void dispose(){for(final c in fields.values){c.dispose();}}
}
class _LightingDesignScreenState extends State<LightingDesignScreen>{
 final zones=[_LightingZone(1)],retired=<_LightingZone>[];
 int nextId=2;
 List<Map<String,dynamic>>? results;
 String? error;
 @override
 void dispose(){for(final z in [...zones,...retired]){z.dispose();}super.dispose();}
 void clear(){results=null;error=null;}
 Future<void> chooseModel(_LightingZone z)async{try{final m=await chooseEquipment(context,'Luminaire');if(m==null||!mounted||!zones.contains(z))return;final lumens=equipmentNumber(m,'lumens'),watts=equipmentNumber(m,'watts');if(lumens==null||watts==null)throw ArgumentError('Record lacks valid flux or power.');setState((){z.model=m;z.modelRevision++;z.fields['lumens']!.text=lumens.toString();z.fields['watts']!.text=watts.toString();clear();});}catch(e){if(mounted)setState(()=>error='Unable to load valid manufacturer luminaire data.');}}
 Widget field(_LightingZone z,String key,String label,String unit)=>CanonicalEngineeringInput(key:ValueKey('${z.id}:$key:${z.modelRevision}'),controller:z.fields[key]!,label:label,unit:unit,onChanged:()=>setState((){if(const ['lumens','watts'].contains(key))z.model=null;clear();}));
 void calculate(){
  setState(clear);
  try{
   final out=<Map<String,dynamic>>[];
   for(final z in zones){
    if(zones.length>1&&z.name.isEmpty)throw ArgumentError('Name every room in a multi-room calculation.');
    out.add(z.calculate());
   }
   FocusScope.of(context).unfocus();
   setState(()=>results=out);
  }on ArgumentError catch(e){setState(()=>error=e.message.toString());}
 }
 String fmt(dynamic n)=>(n as num).toStringAsFixed(2);
 @override
 Widget build(BuildContext context){
  final r=results;
  final count=r?.fold<int>(0,(s,z)=>s+(z['fittingsRequired'] as int))??0;
  final watts=r?.fold<double>(0,(s,z)=>s+(z['estimatedWattage'] as num).toDouble())??0;
  return Scaffold(appBar:AppBar(title:const Text('Lighting Design Tool')),body:SingleChildScrollView(padding:const EdgeInsets.all(16),child:Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[
   const Text('Design one or more rooms independently. Room type selects an editable planning illuminance, not a certified code minimum.'),
   OutlinedButton.icon(onPressed:()=>setState((){zones.add(_LightingZone(nextId++));clear();}),icon:const Icon(Icons.add),label:const Text('Add another room')),
   Text('${zones.length} room(s) in building schedule'),
   for(final z in zones)Card(key:ValueKey(z.id),child:Padding(padding:const EdgeInsets.all(12),child:Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[
    Text('Lighting zone ${zones.indexOf(z)+1}',style:Theme.of(context).textTheme.titleMedium),
    SpacePicker(onChanged:(category,room)=>setState((){z.category=category;z.room=room;z.fields['lux']!.text=illustrativeLux[room]?.toString()??'';clear();})),
    TextField(controller:z.fields['name'],decoration:const InputDecoration(labelText:'Room name / number (optional)'),onChanged:(_)=>setState(clear)),
    SwitchListTile(value:z.dimensions,title:const Text('Enter length and width for approximate grid'),onChanged:(v)=>setState((){z.dimensions=v;clear();})),
    if(z.dimensions)...[field(z,'length','Room length','m'),field(z,'width','Room width','m')]else field(z,'area','Floor area','m²'),
    TextField(controller:z.fields['lux'],keyboardType:const TextInputType.numberWithOptions(decimal:true),decoration:const InputDecoration(labelText:'Target maintained illuminance (lux)'),onChanged:(_)=>setState(clear)),
    OutlinedButton(onPressed:()=>chooseModel(z),child:const Text('Choose manufacturer luminaire')),
    if(z.model!=null)Text('${z.model!.title} — ${z.model!.conditions}'),
    field(z,'lumens','Lumens per fitting','lm'),field(z,'watts','Watts per fitting','W'),
    field(z,'uf','Utilisation factor','0–1'),field(z,'mf','Maintenance factor','0–1'),
    const Text('Use actual luminaire photometry and maintenance assumptions; defaults are planning estimates.'),
    OutlinedButton(onPressed:()=>setState((){final copy=_LightingZone(nextId++);copy.room=z.room;copy.category=z.category;copy.dimensions=z.dimensions;copy.model=z.model;for(final e in z.fields.entries){copy.fields[e.key]!.text=e.value.text;}copy.fields['name']!.text='${z.name} (copy)';zones.add(copy);clear();}),child:const Text('Duplicate room')),
    if(zones.length>1)TextButton(onPressed:()=>setState((){zones.remove(z);retired.add(z);clear();}),child:const Text('Remove lighting zone')),
   ]))),
   OutlinedButton(onPressed:()=>setState((){zones.add(_LightingZone(nextId++));clear();}),child:const Text('Add lighting room / zone')),
   FilledButton(onPressed:calculate,child:const Text('Calculate')),
   if(error!=null)Text(error!,style:TextStyle(color:Theme.of(context).colorScheme.error)),
   if(r!=null)...[
    for(final z in r)ResultCard(title:z['room'].toString().isEmpty?'Lighting result':z['room'].toString(),rows:[
     if(z['manufacturerCandidate'] is Map)ResultRow('Manufacturer candidate','${(z['manufacturerCandidate'] as Map)['manufacturer']} ${(z['manufacturerCandidate'] as Map)['model']}'),
     ResultRow('Fittings','${z['fittingsRequired']}'),ResultRow('Connected wattage','${fmt(z['estimatedWattage'])} W'),ResultRow('Estimated maintained illuminance','${fmt(z['achievedLux'])} lux'),
     if(z.containsKey('rows'))...[
      ResultRow('Approximate grid','${z['rows']} × ${z['columns']}'),
      ResultRow('Grid spacing','${fmt(z['lengthSpacingM'])} × ${fmt(z['widthSpacingM'])} m'),
     ]else ResultRow('Indicative spacing','${fmt(z['spacingMeters'])} m'),
    ],note:'Average lumen method only; check uniformity, glare, task plane, actual photometry and emergency lighting separately.'),
    ResultCard(title:'Lighting schedule total',rows:[ResultRow('Total floor area','${fmt(zones.fold<double>(0,(s,z)=>s+(z.dimensions?z.n('length')*z.n('width'):z.n('area'))))} m²'),ResultRow('Total fittings','$count'),ResultRow('Total electrical input','${fmt(watts)} W')]),
    OutlinedButton(onPressed:()=>showSaveCalculationDialog(context,calcType:'lighting',inputData:{'roomType':zones.length==1?zones.first.room:'','buildingCategory':zones.length==1?zones.first.category:'','zones':[for(final z in zones){'name':z.name,'dimensions':z.dimensions,for(final e in z.fields.entries)e.key:e.value.text}]},outputData:{'zones':r,'fittingsRequired':count,'estimatedWattage':watts,if(r.length==1)...r.first}),child:const Text('Save lighting schedule to project')),
   ],
  ])));
 }
}
