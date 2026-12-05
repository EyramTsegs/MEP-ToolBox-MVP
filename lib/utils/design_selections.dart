import 'dart:math' as math;
import 'field_calculators.dart';
import 'advanced_calculators.dart';

/// Catalogue options are illustrative nominal sizes, not certified products.
class DesignSelections {
 static double _fraction(double p){
  FieldCalculators.check(p,positive:true);
  if(p>100)throw ArgumentError('Percentage must not exceed 100%.');
  return p/100;
 }
 static double _next(double required,List<double> sizes){
  FieldCalculators.check(required,positive:true);
  for(final s in sizes){if(s>=required)return s;}
  throw ArgumentError('Required capacity exceeds the example catalogue; enter an actual supplier size in the equipment schedule.');
 }
 static Map<String,double> tank(double people,double demand,double days,double reserve,double usablePercent,double tankSize){
  final r=FieldCalculators.storage(people,demand,days,reserve);
  final gross=r['litres']!/_fraction(usablePercent);
  FieldCalculators.check(tankSize);
  const sizes=<double>[500,750,1000,1500,2000,2500,3000,5000,10000];
  final selected=tankSize==0?(gross>sizes.last?sizes.last:_next(gross,sizes)):tankSize;
  final count=(gross/selected).ceilToDouble();
  return FieldCalculators.result({...r,'gross':gross,'tankSize':selected,'tankCount':count,'selectedTotal':count*selected});
 }
 static Map<String,double> transformer(double kw,double pf,double utilization,double reserve,double derating){
  FieldCalculators.check(reserve);
  final r=AdvancedCalculators.capacity(kw*(1+reserve/100),pf,utilization);
  final required=r['kvaRating']!/_fraction(derating);
  return FieldCalculators.result({...r,'kvaRating':required,'trial':_next(required,[25,50,63,100,160,200,250,315,400,500,630,800,1000,1250,1600,2000,2500,3150])});
 }
 static Map<String,double> ups(double kw,double hours,double volts,double efficiency,double usable,double reserve,double loadPf,double ratedPf,double loading){
  final r=AdvancedCalculators.battery(kw,hours,volts,efficiency,usable,reserve);
  final design=kw*(1+reserve/100);
  final load=AdvancedCalculators.capacity(design,loadPf,loading);
  final real=AdvancedCalculators.capacity(design,ratedPf,loading);
  final required=math.max(load['kvaRating']!,real['kvaRating']!);
  final trial=_next(required,[0.5,1,1.5,2,3,5,6,8,10,15,20,30,40,60,80,100,120,160,200,300,400,500]);
  return FieldCalculators.result({...r,'upsKva':required,'trialKva':trial,'trialKw':trial*ratedPf});
 }
 static Map<String,double> pump(double flow,double head,double pumpEfficiency,double motorEfficiency,double reserve){
  FieldCalculators.check(reserve);
  final r=FieldCalculators.pump(flow,head,pumpEfficiency);
  final shaft=r['input']!, electrical=shaft/_fraction(motorEfficiency);
  final rated=_next(shaft*(1+reserve/100),[0.18,0.25,0.37,0.55,0.75,1.1,1.5,2.2,3,4,5.5,7.5,11,15,18.5,22,30,37,45,55,75,90,110,132,160,200,250,315]);
  return FieldCalculators.result({'hydraulic':r['hydraulic']!,'shaft':shaft,'input':electrical,'motorKw':rated,'motorHp':rated/0.745699872,'flowM3h':flow*3.6,'head':head});
 }
 static Map<String,double> duct(double flow,double velocity,double diameter){
  final r=FieldCalculators.duct(flow,velocity);
  FieldCalculators.check(diameter);
  final trial=_next(r['diameter']!,[80,100,125,150,160,180,200,224,250,280,315,355,400,450,500,560,630,710,800,900,1000,1120,1250,1400,1600]);
  final selected=diameter==0?trial:diameter;
  final actualArea=math.pi*math.pow(selected/1000,2)/4;
  final actualVelocity=flow/3600/actualArea;
  return FieldCalculators.result({...r,'trialDiameter':trial,'selectedDiameter':selected,'actualVelocity':actualVelocity,'velocityPass':actualVelocity<=velocity?1.0:0.0});
 }
}
