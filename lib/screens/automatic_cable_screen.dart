import 'package:flutter/material.dart';
import 'electrical_design_screen.dart';
import '../models/equipment_record.dart';
import '../utils/catalogue_matches.dart';
import '../widgets/catalogue_candidates.dart';
import '../utils/equipment_selection.dart';
import '../utils/cable_reference.dart';
import '../widgets/result_card.dart';
import '../widgets/save_dialog.dart';

class AutomaticCableScreen extends StatelessWidget{
 final double? initialCurrent,initialPf;
 final int initialVoltage;
 const AutomaticCableScreen({super.key,this.initialCurrent,this.initialPf,this.initialVoltage=230});
 @override
 Widget build(BuildContext context)=>Scaffold(appBar:AppBar(title:const Text('Automatic cable selection')),body:SingleChildScrollView(padding:const EdgeInsets.all(16),child:AutomaticCableForm(initialCurrent:initialCurrent,initialPf:initialPf,initialVoltage:initialVoltage)));
}
class AutomaticCableForm extends StatefulWidget{
 final double? initialCurrent,initialPf;
 final int initialVoltage;
 final bool embedded;
 final Map<String,dynamic> loadInputs,loadOutputs;
 const AutomaticCableForm({super.key,this.initialCurrent,this.initialPf,this.initialVoltage=230,this.embedded=false,this.loadInputs=const {},this.loadOutputs=const {}});
 @override
 State<AutomaticCableForm> createState()=>_AutomaticCableFormState();
}
class _AutomaticCableFormState extends State<AutomaticCableForm>{
 late final Map<String,TextEditingController> fields;
 String method='B1',material='Copper',insulation='PVC',application='General radial';
 int voltage=230,groups=1;
 bool terminals90=false,custom=false;
 Map<String,dynamic>? result,inputs;
 String? error;
 EquipmentRecord? selectedBreaker;
 bool get buried=>method.startsWith('D');
 @override
 void initState(){super.initState();voltage=widget.initialVoltage;fields={
  'current':TextEditingController(text:widget.initialCurrent?.toString()??''),
  'length':TextEditingController(),'pf':TextEditingController(text:widget.initialPf?.toString()??'0.9'),
  'temperature':TextEditingController(text:'30'),'drop':TextEditingController(text:'3'),'min':TextEditingController(text:'1.5'),
  'soil':TextEditingController(text:'2.5'),'depth':TextEditingController(text:'0.7'),
  'other':TextEditingController(text:'1'),'overload':TextEditingController(text:'1.45'),
  'fault':TextEditingController(),'breaking':TextEditingController(),'energy':TextEditingController(),'breaker':TextEditingController(),
  'source':TextEditingController(),'ratings':TextEditingController(),'k':TextEditingController(),
 };}
 @override
 void dispose(){for(final c in fields.values){c.dispose();}super.dispose();}
 void clear(){setState((){result=null;inputs=null;error=null;selectedBreaker=null;});}
 double read(String key)=>double.tryParse(fields[key]!.text.trim())??double.nan;
 double? optional(String key)=>fields[key]!.text.trim().isEmpty?null:read(key);
 Map<double,double> parseRatings(){
  final rows=<double,double>{};
  for(final line in fields['ratings']!.text.trim().split(RegExp(r'[\n;]+'))){
   final parts=line.split(':');
   if(parts.length!=2)throw ArgumentError('Use area:ampacity for every manufacturer rating.');
   final area=double.tryParse(parts[0].trim()),amp=double.tryParse(parts[1].trim());
   if(area==null||amp==null||!area.isFinite||!amp.isFinite||area<=0||amp<=0||rows.containsKey(area))throw ArgumentError('Manufacturer ratings must be positive and unique.');
   rows[area]=amp;
  }
  return rows;
 }
 void calculate(){
  clear();
  try{
   final temp=read('temperature');
   if(!temp.isFinite||temp<10||temp>80)throw ArgumentError('Temperature outside supported range.');
   final r=selectCable(current:read('current'),length:read('length'),voltage:voltage,pf:read('pf'),method:method,temperature:temp.ceil(),circuits:buried?1:groups,dropLimit:read('drop'),minArea:read('min'),material:material,insulation:insulation,terminals90:terminals90,soilResistivity:buried?read('soil'):2.5,burialDepth:buried?read('depth'):0.7,otherFactor:read('other'),overloadRatio:read('overload'),faultKa:optional('fault'),breakerKa:optional('breaking'),letThrough:optional('energy'),breakerOverride:optional('breaker'),manufacturerRatings:custom?parseRatings():null,manufacturerSource:custom?fields['source']!.text:null,manufacturerK:custom?optional('k'):null);
   setState((){result=r;inputs={'material':material,'insulation':insulation,'method':method,'voltage':voltage,'application':application,'terminal90':terminals90,'groupedCircuits':buried?1:groups,for(final k in ['current','length','pf','temperature','drop','min','other','overload','fault','breaking','energy','breaker'])k:fields[k]!.text,if(buried)...{'soil':fields['soil']!.text,'depth':fields['depth']!.text},if(custom)...{'manufacturerSource':fields['source']!.text,'manufacturerRatings':fields['ratings']!.text,'k':fields['k']!.text}};});
  }on ArgumentError catch(e){setState(()=>error=e.message.toString());}
 }
 Widget field(String key,String label,{bool numeric=true,bool readOnly=false,int lines=1})=>Padding(padding:const EdgeInsets.only(bottom:12),child:TextField(controller:fields[key],readOnly:readOnly,maxLines:lines,keyboardType:numeric?const TextInputType.numberWithOptions(decimal:true):TextInputType.text,decoration:InputDecoration(labelText:label),onChanged:(_)=>clear()));
 Widget choice<T>(String label,T value,Map<T,String> options,ValueChanged<T> change)=>Padding(padding:const EdgeInsets.only(bottom:12),child:DropdownButtonFormField<T>(key:ValueKey('$label:$value'),initialValue:value,isExpanded:true,decoration:InputDecoration(labelText:label),items:[for(final e in options.entries)DropdownMenuItem(value:e.key,child:Text(e.value,overflow:TextOverflow.ellipsis))],onChanged:(v){if(v!=null){change(v);clear();}}));
 @override
 Widget build(BuildContext context){
  final r=result;
  return Column(spacing:12,crossAxisAlignment:CrossAxisAlignment.stretch,children:[
   if(!widget.embedded)OutlinedButton(onPressed:()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>const ElectricalDesignScreen())),child:const Text('Size circuits and DB feeders from room schedule')),
   Text(widget.embedded?'Circuit design and automatic cable selection':'Enter circuit conditions; the app selects from the reference catalogue.',style:Theme.of(context).textTheme.titleMedium),
   const Text('Single radial circuit or balanced three-phase feeder, unarmoured cables. No parallel runs, ring circuits, significant neutral harmonics or grouped underground runs.'),
   field('current','Design current (A)',readOnly:widget.embedded),field('length','One-way cable length (m)'),
   if(!widget.embedded)choice('Supply',voltage,{230:'230 V single phase',400:'400 V balanced three phase'},(v)=>voltage=v),
   field('pf','Lagging power factor (0–1)',readOnly:widget.embedded),
   choice('Circuit application',application,{'General radial':'General radial','Lighting':'Lighting','Socket circuit':'Socket circuit','Motor':'Motor','Feeder':'Feeder'},(v){application=v;fields['drop']!.text=v=='Lighting'?'3':'5';fields['min']!.text=v=='Socket circuit'?'2.5':'1.5';}),
   choice('Conductor material',material,{'Copper':'Copper','Aluminium':'Aluminium'},(v){material=v;if(v=='Aluminium')fields['min']!.text='16';}),
   choice('Insulation',insulation,{'PVC':'PVC (70 °C)','XLPE':'XLPE (90 °C)','EPR':'EPR (90 °C)'},(v){insulation=v;terminals90=false;}),
   if(insulation!='PVC')CheckboxListTile(value:terminals90,title:const Text('Terminations and adjacent equipment rated for 90 °C operation'),subtitle:const Text('Otherwise use conservative 70 °C reference basis.'),onChanged:(v){terminals90=v??false;clear();}),
   choice('Installation method',method,cableMethods,(v){method=v;fields['temperature']!.text=buried?'20':'30';}),
   field('temperature',buried?'Maximum ground temperature (°C)':'Maximum ambient air temperature (°C)'),
   if(buried)...[const Text('One circuit only; uniform soil and no thermal drying. Confirm actual burial depth and suitable cable construction.'),field('soil','Soil thermal resistivity (K·m/W)'),field('depth','Burial depth (m)')]
   else choice('Grouped circuits including this one',groups,{for(final n in cableGroups)n:'$n circuits'},(v)=>groups=v),
   field('drop','Allowed circuit voltage drop (%)'),field('min','Minimum conductor area (mm²)'),
   const Text('Drop and minimum area suggestions are editable planning values, not Ghana code approval. Include upstream voltage drop separately. Grouping uses conservative bunched-air factors.'),
   ExpansionTile(title:const Text('Protection and manufacturer options'),children:[
    field('other','Other combined correction factor (0–1)'),field('overload','Conventional tripping current / rated current'),
    field('breaker','Custom breaker rating (A), optional'),
    field('fault','Prospective fault current (kA)'),field('breaking','Device breaking capacity (kA)'),field('energy','Device let-through energy (A²s)'),
    CheckboxListTile(value:custom,title:const Text('Use manufacturer ampacity table'),onChanged:(v){custom=v??false;clear();}),
    if(custom)...[
     const Text('Enter ratings at the same reference conditions selected above, before correction factors.'),
     field('source','Manufacturer / datasheet / reference conditions',numeric:false),
     field('ratings','Area:ampacity, one entry per line',numeric:false,lines:4),
     field('k','Manufacturer thermal k factor, optional'),
    ],
   ]),
   FilledButton(onPressed:calculate,child:const Text('Select cable and breaker')),
   if(error!=null)Text(error!,style:TextStyle(color:Theme.of(context).colorScheme.error)),
   if(r!=null)...[
    ResultCard(title:'Cable and protective device selection',isWarning:true,rows:[
     ResultRow('Cable','${r['areaMm2']} mm² ${r['material']} / ${r['insulation']}'),
     ResultRow('Nominal breaker','${r['breakerA']} A'),ResultRow('Reference basis','${r['ratingBasis']}'),
     ResultRow('Reference ampacity','${r['referenceA']} A'),ResultRow('Corrected ampacity','${(r['correctedA'] as double).toStringAsFixed(2)} A'),
     ResultRow('Temperature factor','${r['temperatureFactor']}'),ResultRow('Grouping factor','${r['groupFactor']}'),if(buried)ResultRow('Soil factor','${r['soilFactor']}'),
     ResultRow('Voltage drop','${(r['dropPercent'] as double).toStringAsFixed(2)}%'),
     ResultRow('Breaking capacity',r['breakingCapacityChecked']==true?'Entered rating passes':'Not checked'),
     ResultRow('Thermal withstand',r['thermalChecked']==true?'Entered energy passes':'Not checked'),
    ],note:'Ampacity, overload coordination and steady-state voltage drop checked. Confirm actual protective-device characteristics, earth-fault loop, disconnection, neutral/PE, inrush and governing code before installation.'),
    if(voltage==230&&optional('fault')!=null)CatalogueCandidates(title:'Published breaker candidates',note:'Exact nominal rating and IEC 60898-1 Icn screen only. Confirm voltage rating, trip curve, device derating, protection/disconnection and let-through before use. The catalogue does not replace the entered breaker checks.',matches:(records)=>breakerMatches(records,nominalA:(r['breakerA'] as num).toDouble(),voltage:voltage,prospectiveKa:optional('fault')),selected:selectedBreaker,onSelected:(v)=>setState(()=>selectedBreaker=v)),
    Text(r['source'].toString()),const SelectableText(cableSourceUrl),const SelectableText(cableTwoSourceUrl),
    OutlinedButton(onPressed:()=>showSaveCalculationDialog(context,calcType:widget.embedded?'electrical':'Automatic cable selection',inputData:{...widget.loadInputs,'cableDesign':inputs!},outputData:{...widget.loadOutputs,...r,if(selectedBreaker!=null)'breakerCandidate':selectedBreaker!.toJson(),'cableSize':'${r['areaMm2']} mm²','breakerSizeAmps':r['breakerA']}),child:const Text('Save to project')),
   ],
  ]);
 }
}
