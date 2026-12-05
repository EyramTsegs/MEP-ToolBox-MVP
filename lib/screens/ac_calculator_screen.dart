import 'package:flutter/material.dart';
import 'ac_equipment_schedule_screen.dart';
import '../utils/calculators.dart';
import '../models/equipment_record.dart';
import '../utils/catalogue_matches.dart';
import 'equipment_library_screen.dart';
import '../utils/zone_design.dart';
import '../utils/space_catalog.dart';
import '../widgets/result_card.dart';
import '../widgets/engineering_input.dart';
import '../widgets/save_dialog.dart';

class AcCalculatorScreen extends StatefulWidget{
 const AcCalculatorScreen({super.key});
 @override
 State<AcCalculatorScreen> createState()=>_AcCalculatorScreenState();
}
class _CoolingZone{
 final int id;
 String mode='Heat balance',equipment='low';
 bool sun=false;
 EquipmentRecord? model;
 int modelRevision=0;
 final fields={for(final e in {'name':'','load':'','area':'','height':'2.7','people':'0','wallA':'0','wallU':'','roofA':'0','roofU':'','glassA':'0','glassU':'','deltaT':'','irradiance':'0','shgc':'0','personS':'75','personL':'55','lights':'0','equip':'0','fresh':'0','humidity':'0','reserve':'0','site':'1','unit':'0','input':'','cop':''}.entries)e.key:TextEditingController(text:e.value)};
 _CoolingZone(this.id);
 double n(String k)=>double.tryParse(fields[k]!.text.trim())??double.nan;
 double zeroIfUnused(String area,String key)=>n(area)==0?0:n(key);
 double? optional(String k)=>fields[k]!.text.trim().isEmpty?null:n(k);
 String get name=>fields['name']!.text.trim();
 Map<String,dynamic> calculate(){
  final people=n('people');
  if(mode!='Known load'&&(!people.isFinite||people<0||people!=people.roundToDouble()))throw ArgumentError('Occupants must be a non-negative whole number.');
  Map<String,dynamic> detail={};
  double kw;
  if(mode=='Known load'){kw=n('load')/3412.141633;}
  else if(mode=='Quick estimate'){
   detail=Calculators.acLoad(roomType:'',areaSqm:n('area'),ceilingHeight:n('height'),occupants:people.toInt(),sunExposure:sun,equipmentLoad:equipment);
   kw=detail['coolingLoadKw'] as double;
  }else{
   detail=coolingHeatBalance(opaqueArea:n('wallA'),opaqueU:zeroIfUnused('wallA','wallU'),roofArea:n('roofA'),roofU:zeroIfUnused('roofA','roofU'),glassArea:n('glassA'),glassU:zeroIfUnused('glassA','glassU'),deltaT:n('deltaT'),solarIrradiance:zeroIfUnused('glassA','irradiance'),shgc:zeroIfUnused('glassA','shgc'),occupants:people.toInt(),sensiblePersonW:n('personS'),latentPersonW:n('personL'),lightingW:n('lights'),equipmentW:n('equip'),freshAirLs:n('fresh'),humidityDifferenceGkg:zeroIfUnused('fresh','humidity'));
   kw=detail['coolingKw'] as double;
  }
  final unit=n('unit');
  if(!unit.isFinite||unit<0||unit!=unit.roundToDouble())throw ArgumentError('Supplier unit capacity must be a non-negative whole BTU/h; use 0 for automatic.');
  return {'room':name,'method':mode,if(model!=null&&unit==(equipmentNumber(model!,'coolingKw')!*3412.141633).floor())'manufacturerCandidate':model!.toJson(),...detail,...coolingSelection(loadKw:kw,reservePercent:n('reserve'),siteFactor:n('site'),customBtu:unit==0?null:unit.toInt(),ratedInputKw:optional('input'),cop:optional('cop'))};
 }
 void dispose(){for(final c in fields.values){c.dispose();}}
}
class _AcCalculatorScreenState extends State<AcCalculatorScreen>{
 final zones=[_CoolingZone(1)],retired=<_CoolingZone>[];
 int nextId=2;
 List<Map<String,dynamic>>? results;
 String? error;
 @override
 void dispose(){for(final z in [...zones,...retired]){z.dispose();}super.dispose();}
 void clear(){results=null;error=null;}
 Future<void> chooseModel(_CoolingZone z)async{try{final m=await chooseEquipment(context,'Air conditioner');if(m==null||!mounted||!zones.contains(z))return;final kw=equipmentNumber(m,'coolingKw');if(kw==null)throw ArgumentError('Record lacks valid nominal cooling kW.');setState((){z.model=m;z.modelRevision++;z.fields['unit']!.text=(kw*3412.141633).floor().toString();z.fields['input']!.clear();z.fields['cop']!.clear();clear();});}catch(e){if(mounted)setState(()=>error='Unable to load valid manufacturer cooling capacity.');}}
 Widget field(_CoolingZone z,String key,String label,String unit)=>CanonicalEngineeringInput(key:ValueKey('${z.id}:$key:${z.modelRevision}'),controller:z.fields[key]!,label:label,unit:unit,onChanged:()=>setState((){if(const ['unit'].contains(key))z.model=null;clear();}));
 void calculate(){
  setState(clear);
  try{
   if(zones.length>1&&zones.any((z)=>z.name.isEmpty))throw ArgumentError('Name every cooling zone.');
   final r=zones.map((z)=>z.calculate()).toList();
   FocusScope.of(context).unfocus();
   setState(()=>results=r);
  }on ArgumentError catch(e){setState(()=>error=e.message.toString());}
 }
 String fmt(dynamic n)=>(n as num).toStringAsFixed(2);
 @override
 Widget build(BuildContext context){
  final r=results;
  final units=r?.fold<int>(0,(s,z)=>s+(z['unitCount'] as int))??0;
  final cooling=r?.fold<double>(0,(s,z)=>s+(z['coolingLoadBtu'] as num).toDouble())??0;
  final completeInput=r!=null&&r.every((z)=>z['electricalInputKw'] is num);
  final electrical=completeInput?r.fold<double>(0,(s,z)=>s+(z['electricalInputKw'] as num).toDouble()):null;
  return Scaffold(appBar:AppBar(title:const Text('Air Conditioning Calculator')),body:SingleChildScrollView(padding:const EdgeInsets.all(16),child:Column(spacing:12,crossAxisAlignment:CrossAxisAlignment.stretch,children:[
   OutlinedButton.icon(onPressed:()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>const AcEquipmentScheduleScreen())),icon:const Icon(Icons.list_alt),label:const Text('Building AC electrical / refrigerant schedule')),
   const Text('Calculate each cooled room independently. Use actual electrical input or rated COP for project load integration. Cooling capacity is not electrical power.'),
   for(final z in zones)Card(key:ValueKey(z.id),child:Padding(padding:const EdgeInsets.all(16),child:Column(spacing:12,crossAxisAlignment:CrossAxisAlignment.stretch,children:[
    TextField(controller:z.fields['name'],decoration:const InputDecoration(labelText:'Cooling zone / room name'),onChanged:(_)=>setState(clear)),
    DropdownButtonFormField<String>(initialValue:z.mode,isExpanded:true,decoration:const InputDecoration(labelText:'Cooling calculation method'),items:[for(final m in ['Heat balance','Known load','Quick estimate'])DropdownMenuItem(value:m,child:Text(m))],onChanged:(v){if(v!=null)setState((){z.mode=v;clear();});}),
    if(z.mode=='Known load')field(z,'load','Cooling capacity','BTU/h'),
    if(z.mode=='Quick estimate')...[
     const Text('Approximate area rule of thumb, not a detailed cooling load.'),
     field(z,'area','Floor area','m²'),field(z,'height','Ceiling height','m'),field(z,'people','Occupants','No.'),
     SwitchListTile(value:z.sun,title:const Text('Strong solar exposure'),onChanged:(v)=>setState((){z.sun=v;clear();})),
     DropdownButtonFormField<String>(initialValue:z.equipment,decoration:const InputDecoration(labelText:'Approximate equipment load'),items:[for(final e in ['low','medium','high'])DropdownMenuItem(value:e,child:Text(e))],onChanged:(v){if(v!=null)setState((){z.equipment=v;clear();});}),
    ],
    if(z.mode=='Heat balance')...[
     const Text('Enter coincident peak design conditions and effective temperature differences. Use actual construction U-values and glazing data. Set unused surface areas to zero.'),
     field(z,'wallA','Exposed opaque wall area','m²'),if(z.n('wallA')>0)field(z,'wallU','Wall U-value','W/m²K'),
     field(z,'roofA','Exposed roof area','m²'),if(z.n('roofA')>0)field(z,'roofU','Roof U-value','W/m²K'),
     field(z,'glassA','Exposed glass area','m²'),if(z.n('glassA')>0)field(z,'glassU','Glazing U-value','W/m²K'),
     field(z,'deltaT','Effective temperature difference','K'),if(z.n('glassA')>0)...[field(z,'irradiance','Incident solar irradiance','W/m²'),field(z,'shgc','Solar heat gain coefficient','0–1')],
     field(z,'people','Occupants','No.'),field(z,'personS','Sensible heat per occupant','W'),field(z,'personL','Latent heat per occupant','W'),
     const Text('Occupant heat defaults are illustrative sedentary planning values; change for actual activity.'),
     field(z,'lights','Coincident lighting heat gain','W'),field(z,'equip','Coincident equipment heat gain','W'),
     field(z,'fresh','Outdoor air plus infiltration','L/s'),if(z.n('fresh')>0)field(z,'humidity','Outdoor minus indoor humidity ratio','g/kg'),
    ],
    field(z,'reserve','Design allowance','%'),field(z,'site','Available cooling capacity factor','0–1'),
    OutlinedButton(onPressed:()=>chooseModel(z),child:const Text('Choose manufacturer AC model')),
    if(z.model!=null)Text('${z.model!.title} — ${z.model!.conditions}'),
    field(z,'unit','Supplier unit capacity (0 = automatic)','BTU/h'),
    field(z,'input','Rated electrical input per selected unit (optional)','kW'),
    field(z,'cop','Rated cooling COP if input unknown (optional)',''),
    if(zones.length>1)TextButton(onPressed:()=>setState((){zones.remove(z);retired.add(z);clear();}),child:const Text('Remove cooling zone')),
   ]))),
   OutlinedButton(onPressed:()=>setState((){zones.add(_CoolingZone(nextId++));clear();}),child:const Text('Add cooled room / zone')),
   FilledButton(onPressed:calculate,child:const Text('Calculate')),
   if(error!=null)Text(error!,style:TextStyle(color:Theme.of(context).colorScheme.error)),
   if(r!=null)...[
    for(final z in r)ResultCard(title:z['room'].toString().isEmpty?'Cooling result':z['room'].toString(),rows:[
     ResultRow('Design cooling load','${fmt(z['coolingLoadKw'])} kW / ${fmt(z['coolingLoadBtu'])} BTU/h'),
     if(z.containsKey('sensibleW'))...[ResultRow('Sensible heat','${fmt(z['sensibleW'])} W'),ResultRow('Latent heat','${fmt(z['latentW'])} W')],
     if(z['manufacturerCandidate'] is Map)ResultRow('Manufacturer candidate','${(z['manufacturerCandidate'] as Map)['manufacturer']} ${(z['manufacturerCandidate'] as Map)['model']}'),
     ResultRow('Selected unit','${z['recommendedSizeBtu']} BTU/h'),ResultRow('Nominal HP class',nominalCoolingHp(z['recommendedSizeBtu'] as int)??'Supplier class'),
     ResultRow('Quantity','${z['unitCount']}'),ResultRow('Total nominal capacity','${z['totalCapacityBtu']} BTU/h'),
     ResultRow('Electrical input',z['electricalInputKw']==null?'Not established':'${fmt(z['electricalInputKw'])} kW'),
    ],note:'Steady-state component estimate / entered load / rule-of-thumb as selected. Verify hourly peaks, latent capacity, ventilation, manufacturer performance and actual electrical input.'),
    ResultCard(title:'Cooling schedule total',rows:[ResultRow('Cooling demand','${fmt(cooling)} BTU/h'),ResultRow('Units','$units'),ResultRow('Total electrical input',electrical==null?'Incomplete input data':'${fmt(electrical)} kW')]),
    OutlinedButton(onPressed:()=>showSaveCalculationDialog(context,calcType:'ac',inputData:{'zones':[for(final z in zones){'room':z.name,'method':z.mode,for(final e in z.fields.entries)e.key:e.value.text}]},outputData:{'zones':r,'coolingLoadBtu':cooling,'coolingLoadKw':cooling/3412.141633,'unitCount':units,if(r.length==1)...r.first,if(electrical!=null)'electricalInputKw':electrical}),child:const Text('Save cooling schedule to project')),
   ],
  ])));
 }
}
