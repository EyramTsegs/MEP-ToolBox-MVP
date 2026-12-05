
import 'dart:math' as math;
import 'field_calculators.dart';

Map<String,double> ventilationDemand(double occupants,double floorArea,double perPerson,double perArea,double effectiveness){
 for(final n in [occupants,floorArea,perPerson,perArea]){FieldCalculators.check(n);}
 FieldCalculators.check(effectiveness,positive:true);
 if(occupants!=occupants.roundToDouble())throw ArgumentError('Occupants must be a whole number.');
 final q=(occupants*perPerson+floorArea*perArea)/effectiveness;
 FieldCalculators.check(q,positive:true);
 return FieldCalculators.result({'breathingZone':occupants*perPerson+floorArea*perArea,'litres':q,'flow':q*3.6});
}

Map<String,double> drainageCapacity(double flow,double slopePercent,double roughness,double fillPercent,double minBore,double length){
 for(final n in [flow,slopePercent,roughness,fillPercent,minBore,length]){FieldCalculators.check(n,positive:true);}
 if(fillPercent>=100)throw ArgumentError('Design depth must be below full pipe depth.');
 final theta=2*math.acos(1-2*fillPercent/100);
 for(final bore in <double>[50,63,75,90,100,110,125,150,160,200,225,250,300,315,400,450,500,600]){
  if(bore<minBore)continue;
  final d=bore/1000;
  final area=d*d/8*(theta-math.sin(theta));
  final radius=area/(d*theta/2);
  final velocity=math.pow(radius,2/3)*math.sqrt(slopePercent/100)/roughness;
  final capacity=1000*area*velocity;
  if(capacity>=flow)return FieldCalculators.result({'bore':bore,'capacity':capacity,'velocityAtDesignDepth':velocity,'fall':length*slopePercent*10});
 }
 throw ArgumentError('No trial internal bore meets the entered flow and depth limit.');
}
