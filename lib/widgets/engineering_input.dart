import 'package:flutter/material.dart';

/// Factors convert displayed values to the calculator's canonical unit.
Map<String,double> engineeringUnits(String unit) {
  switch(unit) {
    case 'm': return {'m':1,'ft':0.3048,'mm':0.001,'cm':0.01};
    case 'mm': return {'mm':1,'in':25.4,'cm':10,'m':1000};
    case 'mm²': return {'mm²':1,'cm²':100,'in²':645.16};
    case 'kVA': return {'kVA':1,'VA':0.001,'MVA':1000};
    case 'h': return {'h':1,'min':1/60};
    case 'm²': return {'m²':1,'ft²':0.09290304};
    case 'L': return {'L':1,'m³':1000,'US gal':3.785411784,'imp gal':4.54609};
    case 'L/s': return {'L/s':1,'L/min':1/60,'m³/h':1/3.6,'US gpm':3.785411784/60};
    case 'L/min': return {'L/min':1,'L/s':60,'m³/h':1000/60};
    case 'm³/h': return {'m³/h':1,'L/s':3.6,'CFM':1.69901079552};
    case 'kPa': return {'kPa':1,'Pa':0.001,'bar':100,'psi':6.894757293};
    case 'Pa': return {'Pa':1,'kPa':1000,'bar':100000,'psi':6894.757293};
    case 'm/s': return {'m/s':1,'ft/s':0.3048};
    case 'kW': return {'kW':1,'W':0.001,'MW':1000};
    case 'W': return {'W':1,'kW':1000};
    case 'lux': return {'lux':1,'fc':10.7639104167};
    case 'BTU/h': return {'BTU/h':1,'kW':3412.141633,'TR':12000};
    case 'days': return {'days':1,'h':1/24};
    case 'min': return {'min':1,'h':60};
    case 'L/day': return {'L/day':1,'m³/day':1000};
    case 'K': return {'K':1,'°C difference':1,'°F difference':5/9};
    default: return {unit:1};
  }
}

List<double> engineeringPresets(String label,String unit) {
  if(label=='Target illuminance') return [50,75,100,150,200,300,500,750,1000];
  if(label=='Trial conductor area') return [1.5,2.5,4,6,10,16,25,35,50,70,95,120,150,185,240];
  if(label=='Ceiling height') return [2.4,2.7,3,3.3,3.6];
  if(label=='Lumens per fitting') return [400,800,1200,1500,2000,3000,4000];
  if(label=='Watts per fitting') return [5,7,9,12,15,18,24,36,48,60];
  if(label=='Water heater electrical input') return [1.5,2,3,4.5,6];
  if(label=='Nominal capacity per tank (0 = auto)') return [500,750,1000,1500,2000,2500,3000,5000,10000];
  if(label=='Actual trial internal diameter (0 = auto)') return [100,125,150,160,200,250,315,400,500,630,800,1000];
  if(label=='Demand per person') return [50,70,75,100,120,135,150,200];
  if(label=='Voltage' || label=='Nominal battery voltage') return label=='Voltage'?[12,24,48,110,230,400]:[12,24,48,96];
  if(label=='Input watts per fitting') return [5,7,9,12,15,18,24,36,48,60];
  if(label=='Luminaire output') return [400,800,1200,1500,2000,3000,4000];
  if(label=='Hours per day' || label=='Operating hours/day' || label=='Hours/day') return [4,6,8,12,24];
  if(label=='Target average illuminance') return [50,100,150,200,300,500,750];
  if(label=='Purchase pack length') return [3,4,5,6,50,100];
  if(label=='Trial breaker rating In') return [6,10,16,20,25,32,40,50,63,80,100];
  if(label=='Cooling capacity') return [9000,12000,18000,24000,30000,36000,48000];
  if(label=='Room height') return [2.4,2.7,3,3.3,3.6];
  if(label=='Storage duration') return [0.5,1,2,3];
  if(unit=='0–1' && const ['Power factor','Load power factor','Existing PF','Target PF','UPS rated power factor'].contains(label)) return [0.8,0.85,0.9,0.95,1];
  // Utilisation, maintenance and safety-related correction factors must be
  // based on the actual design or manufacturer data; no generic PF presets.
  return [];
}

class EngineeringInput extends StatelessWidget {
  final String label, unit, selectedUnit;
  final TextEditingController controller;
  final ValueChanged<String> onUnit, onChanged;
  final String? Function(String?)? validator;
  const EngineeringInput({super.key,required this.label,required this.unit,
    required this.selectedUnit,required this.controller,required this.onUnit,
    required this.onChanged,this.validator});
  @override
  Widget build(BuildContext context) {
    final units=engineeringUnits(unit);
    final factor=units[selectedUnit]!;
    final presets=engineeringPresets(label,unit);
    return Column(spacing:8,crossAxisAlignment:CrossAxisAlignment.stretch,children:[
      if(label=='Cooling capacity' && unit=='BTU/h') PopupMenuButton<int>(
        tooltip:'Select nominal commercial AC HP class',
        onSelected:(b){controller.text=(b/factor).toStringAsPrecision(12);onChanged(controller.text);},
        itemBuilder:(_)=>[for(final e in const {9000:'1',12000:'1.5',18000:'2',24000:'2.5',30000:'3',36000:'4',48000:'5'}.entries) PopupMenuItem(value:e.key,child:Text('${e.value} HP nominal — ${e.key} BTU/h'))],
        child:const ListTile(title:Text('Choose nominal AC HP class'),trailing:Icon(Icons.arrow_drop_down))),
      if(units.length>1) DropdownButton<String>(
        value:selectedUnit,isExpanded:true,
        items:[for(final u in units.keys) DropdownMenuItem(value:u,child:Text(u))],
        onChanged:(v){if(v!=null)onUnit(v);}),
      TextFormField(controller:controller,
        keyboardType:const TextInputType.numberWithOptions(decimal:true),
        decoration:InputDecoration(labelText:label,suffixText:selectedUnit,
          suffixIcon:presets.isEmpty?null:PopupMenuButton<double>(
            tooltip:'Illustrative reference values',
            onSelected:(v){controller.text=(v/factor).toStringAsPrecision(12);onChanged(controller.text);},
            itemBuilder:(_)=>[for(final v in presets) PopupMenuItem(value:v,
              child:Text(label=='Cooling capacity' ? '${(v/factor).toStringAsFixed(2)} $selectedUnit (${{9000:1,12000:1.5,18000:2,24000:2.5,30000:3,36000:4,48000:5}[v.toInt()]} HP nominal)' : '${(v/factor).toStringAsFixed(2)} $selectedUnit'))])),
        onChanged:onChanged,validator:validator),
      if(presets.isNotEmpty) Text(label=='Cooling capacity'?'Illustrative nominal HP classes; verify manufacturer cooling capacity.':'Illustrative presets; verify project requirements.',style:const TextStyle(fontSize:11)),
    ]);
  }
}

/// Keeps the existing screen controller in canonical units.
class CanonicalEngineeringInput extends StatefulWidget {
 final String label,unit;
 final TextEditingController controller;
 final VoidCallback onChanged;
 final ValueChanged<String>? onUnit;
 const CanonicalEngineeringInput({super.key,required this.label,required this.unit,
  required this.controller,required this.onChanged,this.onUnit});
 @override
 State<CanonicalEngineeringInput> createState()=>_CanonicalEngineeringInputState();
}
class _CanonicalEngineeringInputState extends State<CanonicalEngineeringInput>{
 late String unit;
 late TextEditingController display;
 @override
 void initState(){super.initState();unit=widget.unit;display=TextEditingController(text:widget.controller.text);}
 @override
 void dispose(){display.dispose();super.dispose();}
 @override
 Widget build(BuildContext context)=>EngineeringInput(label:widget.label,unit:widget.unit,selectedUnit:unit,
  controller:display,onChanged:(v){
   final n=double.tryParse(v.trim());
   widget.controller.text=unit==widget.unit||n==null?v:(n*engineeringUnits(widget.unit)[unit]!).toStringAsPrecision(14);
   widget.onChanged();
  },onUnit:(next){
   final n=double.tryParse(widget.controller.text.trim());
   if(n!=null&&n.isFinite)display.text=(n/engineeringUnits(widget.unit)[next]!).toStringAsPrecision(14);
   setState(()=>unit=next);widget.onUnit?.call(next);
  });
}
