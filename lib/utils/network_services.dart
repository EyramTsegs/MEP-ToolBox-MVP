import 'dart:math' as math;
import 'service_design.dart';
import 'field_calculators.dart';

class DrainSegment {
 final String name;
 final int downstream;
 final double flow,length,slope,minimumBore;
 const DrainSegment(this.name,this.downstream,this.flow,this.length,this.slope,this.minimumBore);
}

/// Gravity tree: parent is the downstream segment, which must precede a child.
/// Fixed coincident flows, circular pipe, uniform open-channel Manning flow.
Map<String,dynamic> drainageNetwork(List<DrainSegment> segments,List<double> bores,{required double roughness,required double maxFill,required double minVelocity,required double maxVelocity,required double outletInvert}){
 if(segments.isEmpty||segments.length>80||bores.isEmpty||bores.length>100||!outletInvert.isFinite)throw ArgumentError('Enter a network and catalogue.');
 for(final v in [roughness,maxFill,maxVelocity]){FieldCalculators.check(v,positive:true);}
 FieldCalculators.check(minVelocity);
 if(maxFill>80||minVelocity>maxVelocity)throw ArgumentError('Maximum filling must be at most 80%; check velocity limits.');
 final sizes=bores.toSet().toList()..sort();
 for(final d in sizes){FieldCalculators.check(d,positive:true);}
 final flows=segments.map((s)=>s.flow).toList();
 for(var i=0;i<segments.length;i++){
  final s=segments[i];
  if(s.name.trim().isEmpty||s.downstream < -1||s.downstream>=i||(i==0?s.downstream!=-1:s.downstream==-1))throw ArgumentError('Use a single outlet segment; downstream segment must precede its upstream connection.');
  FieldCalculators.check(s.flow);for(final v in [s.length,s.slope,s.minimumBore]){FieldCalculators.check(v,positive:true);}
 }
 final rows=List<Map<String,dynamic>?>.filled(segments.length,null);
 final minimums=segments.map((s)=>s.minimumBore).toList();
 for(var i=segments.length-1;i>=0;i--){
  final s=segments[i],q=flows[i];
  FieldCalculators.check(q,positive:true);
  Map<String,double> hydraulic(double bore,double fill){
   final d=bore/1000,t=2*math.acos(1-2*fill/100),a=d*d/8*(t-math.sin(t));
   final r=a/(d*t/2),v=math.pow(r,2/3)*math.sqrt(s.slope/100)/roughness;
   return {'flow':1000*a*v,'velocity':v};
  }
  for(final d in sizes){
   if(d<minimums[i])continue;
   final cap=hydraulic(d,maxFill)['flow']!;
   if(cap<q)continue;
   var lo=0.0,hi=maxFill;
   for(var j=0;j<50;j++){final m=(lo+hi)/2;if(hydraulic(d,m)['flow']!<q){lo=m;}else{hi=m;}}
   final v=hydraulic(d,hi)['velocity']!;
   if(!v.isFinite||v<minVelocity||v>maxVelocity)continue;
   rows[i]={'name':s.name,'downstream':s.downstream,'flowLs':q,'boreMm':d,'lengthM':s.length,'slopePercent':s.slope,'fillPercent':hi,'velocityMps':v,'capacityLs':cap};
   break;
  }
  if(rows[i]==null)throw ArgumentError('No catalogue size meets flow, depth and velocity for ${s.name}. Review slope and limits.');
  if(s.downstream>=0){flows[s.downstream]+=q;minimums[s.downstream]=math.max(minimums[s.downstream],rows[i]!['boreMm'] as double);}
 }
 final result=rows.map((r)=>r!).toList();
 for(var i=0;i<segments.length;i++){
  final s=segments[i],r=result[i];
  final low=s.downstream<0?outletInvert:result[s.downstream]['upstreamInvertM'] as double;
  r['downstreamInvertM']=low;r['upstreamInvertM']=low+s.length*s.slope/100;
 }
 return {'outletFlowLs':flows.first,'segments':result};
}

class VentZone {
 final String name,method,system;
 final double people,area,height,perPerson,perArea,effectiveness,ach,known;
 const VentZone({required this.name,required this.method,required this.system,this.people=0,this.area=0,this.height=0,this.perPerson=0,this.perArea=0,this.effectiveness=1,this.ach=0,this.known=0});
}
/// Sums independently supplied outdoor-air zones and exhaust zones separately.
/// Not a recirculating multi-zone ventilation efficiency calculation.
Map<String,dynamic> zoneVentilation(List<VentZone> zones){
 if(zones.isEmpty||zones.length>100)throw ArgumentError('Add 1–100 ventilation zones.');
 final rows=<Map<String,dynamic>>[];
 var supply=0.0,exhaust=0.0;
 for(final z in zones){
  if(z.name.trim().isEmpty||!['Outdoor supply','Exhaust'].contains(z.system))throw ArgumentError('Name each zone and select its system.');
  double q;
  switch(z.method){
   case 'People and area':
    if(z.system!='Outdoor supply')throw ArgumentError('People and area applies to outdoor supply; use ACH or known flow for exhaust.');
    q=ventilationDemand(z.people,z.area,z.perPerson,z.perArea,z.effectiveness)['litres']!;break;
   case 'Air changes':
    q=FieldCalculators.ventilation(z.area,z.height,z.ach)['litres']!;break;
   case 'Known flow':
    q=z.known;break;
   default:throw ArgumentError('Unknown ventilation method.');
  }
  FieldCalculators.check(q,positive:true);
  if(z.system=='Outdoor supply'){supply+=q;}else{exhaust+=q;}
  rows.add({'name':z.name,'method':z.method,'system':z.system,'flowLs':q,'flowM3h':q*3.6});
 }
 if(!supply.isFinite||!exhaust.isFinite)throw ArgumentError('Total airflow outside supported range.');
 return {'outdoorSupplyLs':supply,'exhaustLs':exhaust,'netSupplyLs':supply-exhaust,'outdoorSupplyM3h':supply*3.6,'exhaustM3h':exhaust*3.6,'zones':rows};
}

class AhuZone {
 final String name;
 final double people,area,rp,ra,ez,primaryLs;
 const AhuZone(this.name,this.people,this.area,this.rp,this.ra,this.ez,this.primaryLs);
}
/// Single-supply recirculating system, VRP Appendix A-style arithmetic.
/// One ventilation design condition at a time. Rates are project inputs.
Map<String,dynamic> sharedAhuVentilation(List<AhuZone> zones,{required double systemPeople,required double systemPrimaryLs}){
 if(zones.length<2||zones.length>100)throw ArgumentError('Enter 2–100 zones for a shared air handler.');
 FieldCalculators.check(systemPeople);FieldCalculators.check(systemPrimaryLs,positive:true);
 if(systemPeople!=systemPeople.roundToDouble())throw ArgumentError('System population must be a whole number.');
 double population=0,peopleFlow=0,areaFlow=0;
 final rows=<Map<String,dynamic>>[];
 for(final z in zones){
  if(z.name.trim().isEmpty)throw ArgumentError('Name every zone.');
  final o=ventilationDemand(z.people,z.area,z.rp,z.ra,z.ez);
  FieldCalculators.check(z.primaryLs,positive:true);
  final voz=o['litres']!,zpz=voz/z.primaryLs;
  if(zpz>1)throw ArgumentError('${z.name}: required outdoor air exceeds minimum zone primary flow.');
  population+=z.people;peopleFlow+=z.people*z.rp;areaFlow+=z.area*z.ra;
  rows.add({'name':z.name,'breathingZoneLs':o['breathingZone'],'outdoorZoneLs':voz,'primaryLs':z.primaryLs,'zoneOutdoorFraction':zpz});
 }
 if(systemPeople>population)throw ArgumentError('Simultaneous system population cannot exceed total design zone population.');
 final diversity=population==0?1.0:systemPeople/population;
 final vou=diversity*peopleFlow+areaFlow,xs=vou/systemPrimaryLs;
 if(!xs.isFinite||xs<=0||xs>1)throw ArgumentError('Uncorrected outdoor airflow is outside the entered system primary airflow.');
 var ev=double.infinity;
 for(final r in rows){final v=1+xs-(r['zoneOutdoorFraction'] as double);r['zoneEfficiency']=v;ev=math.min(ev,v);}
 if(ev<=0||!ev.isFinite)throw ArgumentError('Invalid critical-zone ventilation efficiency.');
 final vot=vou/ev;
 if(!vot.isFinite||vot>systemPrimaryLs)throw ArgumentError('Corrected outdoor intake exceeds system primary airflow; revise the air distribution.');
 return {'populationDiversity':diversity,'uncorrectedOutdoorLs':vou,'systemEfficiency':ev,'outdoorSupplyLs':vot,'outdoorSupplyM3h':vot*3.6,'systemPrimaryLs':systemPrimaryLs,'actualOutdoorFraction':vot/systemPrimaryLs,'zones':rows};
}
