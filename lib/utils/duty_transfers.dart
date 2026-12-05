import 'dart:convert';
import 'dart:math' as math;
import '../models/models.dart';
import 'project_loads.dart';

class DutyTransfer{
 final String label;
 final Map<String,double> inputs;
 const DutyTransfer(this.label,this.inputs);
}
const dutyImportTools=['Duct area and diameter','Duct pressure loss','Fan input power','Pump power','Pump total head','Pipe flow velocity','Pipe pressure loss','Chilled water flow','Transformer capacity','UPS battery energy','Energy and cost','Fire water storage'];

/// Explicit transfers only; do not infer building diversity, system boundaries
/// or add losses from overlapping calculations.
List<DutyTransfer> dutyTransfers(String target,CalculationRecord r){
 final out=<DutyTransfer>[];
 try{
  final o=jsonDecode(r.outputJson) as Map;
  double? n(Map m,String key){final v=m[key];return v is num&&v.isFinite&&v>=0?v.toDouble():null;}
  void add(String label,Map<String,double?> values){
   final valid=<String,double>{for(final e in values.entries)if(e.value!=null)e.key:e.value!};
   if(valid.isNotEmpty)out.add(DutyTransfer(label,valid));
  }
  double? field(String key,String legacy){final canonical=o['canonicalOutputs'];return canonical is Map?n(canonical,key)??n(o,legacy):n(o,legacy);}
  if(['Duct area and diameter','Duct pressure loss','Fan input power'].contains(target)){
   if(r.type=='Ventilation airflow')add('Entered single-zone airflow',{'q':field('flow','Airflow (m³/h)')??n(o,'Required outdoor air (m³/h)')});
   if(r.type=='Multi-zone ventilation'){
    add('Combined outdoor supply',{'q':n(o,'outdoorSupplyM3h')});
    add('Combined exhaust',{'q':n(o,'exhaustM3h')});
    if(o['zones'] is List){for(final z in o['zones'] as List){if(z is Map)add('${z['name']} — ${z['system']}',{'q':n(z,'flowM3h')});}}
   }
   if(r.type=='Shared AHU ventilation'){
    add('Outdoor intake only',{'q':n(o,'outdoorSupplyM3h')});
    final flow=n(o,'systemPrimaryLs');if(flow!=null)add('System primary air',{'q':flow*3.6});
   }
   if(target=='Duct pressure loss'&&r.type=='Duct area and diameter'){
    final d=field('selectedDiameter','Selected internal diameter (mm)'),v=field('actualVelocity','Selected duct velocity (m/s)');
    if(d!=null&&d>0){final a=math.pi*math.pow(d/1000,2)/4;add('Round duct geometry',{'d':d,'a':a,'q':v==null?null:v*a*3600});}
   }
   if(target=='Fan input power'&&r.type=='Duct pressure loss')add('One duct route loss — not total system pressure',{'p':field('pressure','Pressure loss (Pa)')});
  }
  if(['Pump power','Pipe flow velocity','Pipe pressure loss'].contains(target)){
   if(r.type=='plumbing')add('Selected water route',{'q':n(o,'flowLs'),if(target!='Pump power')'d':n(o,'boreMm'),if(target=='Pipe pressure loss')'l':n(o,'lengthM')});
   if(r.type=='Water supply network'){
    if(target=='Pump power')add('Total network demand',{'q':n(o,'totalFlowLs')});
    else if(o['segments'] is List){for(final s in o['segments'] as List){if(s is Map)add('${s['name']} — selected segment',{'q':n(s,'flowLs'),'d':n(s,'boreMm'),if(target=='Pipe pressure loss')'l':n(s,'lengthM')});}}
   }
   if(r.type=='Chilled water flow')add('Chilled water flow',{'q':field('litres','Water flow (L/s)')});
   if(target=='Pump power'&&r.type=='Pump total head')add('Calculated total head',{'h':field('head','Calculated total head (m)')});
  }
  if(target=='Pump total head'&&r.type=='Pipe pressure loss')add('One route friction loss — add other losses',{'f':field('head','Head loss (m)')});
  if(target=='Chilled water flow'&&r.type=='ac'){
   final direct=n(o,'coolingLoadKw'),btu=n(o,'coolingLoadBtu');
   add('Cooling thermal load (not electrical input)',{'p':direct??(btu==null?null:btu/3412.141633)});
  }
  if(['Transformer capacity','UPS battery energy','Energy and cost'].contains(target))add('Electrical input — confirm selected load scope',{'kw':projectElectricalKw(r)});
  if(target=='Fire water storage'){
   if(r.type=='Fire water demand')add('Saved combined design flow',{'q':field('total','Combined design flow (L/min)')});
   if(['Fire hydraulic network','Sprinkler line hydraulics'].contains(r.type))add('Calculated total hydraulic flow',{'q':n(o,'totalLpm')});
  }
 }catch(_){return [];}
 return out;
}
