import 'dart:math' as math;
import 'field_calculators.dart';

/// Arithmetic and physical screening tools. Inputs such as design flow,
/// allowable load, friction factors, and safety requirements must be verified.
class AdvancedCalculators {
  static void _check(List<double> values) {
    for (final v in values) { FieldCalculators.check(v); }
  }
  static void _positive(double v) => FieldCalculators.check(v, positive: true);
  static double _fraction(double percent) {
    _positive(percent);
    if (percent > 100) throw ArgumentError('Percentage must be greater than zero and at most 100.');
    return percent / 100;
  }
  static double _pf(double pf) {
    _positive(pf);
    if (pf > 1) throw ArgumentError('Power factor must be at most 1.');
    return pf;
  }
  static Map<String,double> capacity(double kw, double pf, double utilization) {
    _positive(kw);
    final kva = kw / _pf(pf);
    final fraction = _fraction(utilization);
    return FieldCalculators.result({'load':kva,'kwRating':kw/fraction,'kvaRating':kva/fraction});
  }
  static Map<String,double> powerFactor(double kw,double existing,double target) {
    _positive(kw); _pf(existing); _pf(target);
    if(target < existing) throw ArgumentError('Target must not be below existing power factor.');
    return FieldCalculators.result({'kvar':kw*(math.tan(math.acos(existing))-math.tan(math.acos(target))),
      'before':kw/existing,'after':kw/target});
  }
  static Map<String,double> battery(double kw,double hours,double volts,double efficiency,double usable,double reserve) {
    _positive(kw);_positive(hours);_positive(volts);_check([reserve]);
    final energy=kw*hours;
    final nominal=energy*(1+reserve/100)/(_fraction(efficiency)*_fraction(usable));
    return FieldCalculators.result({'loadEnergy':energy,'nominalEnergy':nominal,'capacityAh':nominal*1000/volts});
  }
  static Map<String,double> phaseBalance(double a,double b,double c) {
    _check([a,b,c]);
    final avg=(a+b+c)/3;
    _positive(avg);
    final deviation=[(a-avg).abs(),(b-avg).abs(),(c-avg).abs()].reduce(math.max);
    return FieldCalculators.result({'total':a+b+c,'average':avg,'maxDeviation':100*deviation/avg});
  }
  static Map<String,double> cableCapacity(double reference,double temperature,double grouping,double other,double designCurrent) {
    _positive(reference);_positive(designCurrent);
    final derated=reference*_fraction(temperature)*_fraction(grouping)*_fraction(other);
    return FieldCalculators.result({'derated':derated,'margin':derated-designCurrent,'loading':100*designCurrent/derated});
  }
  static Map<String,double> breakerCheck(double ib,double rating,double capacity) {
    _positive(ib);_positive(rating);_positive(capacity);
    return FieldCalculators.result({'loadMargin':rating-ib,'cableMargin':capacity-rating,
      'screenPass':ib<=rating&&rating<=capacity?1.0:0.0});
  }
  static Map<String,double> pipeLoss(double flow,double bore,double length,double friction,double minor) {
    _positive(flow);_positive(bore);_check([length,friction,minor]);
    final diameter=bore/1000;
    final area=math.pi*diameter*diameter/4;
    final v=flow/1000/area;
    final head=(friction*length/diameter+minor)*v*v/(2*9.80665);
    return FieldCalculators.result({'velocity':v,'head':head,'pressure':9.80665*head});
  }
  static Map<String,double> pumpHead(double lift,double friction,double outletKpa,double inletKpa) {
    _check([lift,friction,outletKpa,inletKpa]);
    final head=lift+friction+(outletKpa-inletKpa)/9.80665;
    return FieldCalculators.result({'head':head,'pressure':head*9.80665});
  }
  static Map<String,double> heater(double litres,double rise,double hours,double efficiency) {
    _positive(litres);_positive(rise);_positive(hours);
    final useful=litres*4.186*rise/3600;
    final input=useful/_fraction(efficiency);
    return FieldCalculators.result({'thermal':useful,'input':input,'power':input/hours});
  }
  static Map<String,double> chilledWater(double kw,double deltaT) {
    _positive(kw);_positive(deltaT);
    final flow=kw/(4.186*deltaT);
    return FieldCalculators.result({'litres':flow,'volume':flow*3.6});
  }
  static Map<String,double> ductLoss(double flow,double area,double hydraulicDiameter,double length,double friction,double minor,double density) {
    _positive(flow);_positive(area);_positive(hydraulicDiameter);_positive(density);_check([length,friction,minor]);
    final v=flow/3600/area;
    final loss=(friction*length/(hydraulicDiameter/1000)+minor)*density*v*v/2;
    return FieldCalculators.result({'velocity':v,'pressure':loss});
  }
  static Map<String,double> fanPower(double flow,double pressure,double efficiency) {
    _positive(flow);_positive(pressure);
    final air=flow/3600*pressure/1000;
    return FieldCalculators.result({'airPower':air,'inputPower':air/_fraction(efficiency)});
  }
  static Map<String,double> lightingEnergy(double count,double watts,double hours,double days,double tariff) {
    _positive(count);_positive(watts);
    if(count!=count.roundToDouble())throw ArgumentError('Fitting count must be a whole number.');
    final kw=count*watts/1000;
    return FieldCalculators.result({'load':kw,...FieldCalculators.energy(kw,hours,days,tariff)});
  }
  static Map<String,double> outdoorLighting(double area,double lux,double lumens,double utilization,double maintenance) {
    _positive(area);_positive(lux);_positive(lumens);
    final count=area*lux/(lumens*_fraction(utilization)*_fraction(maintenance));
    return FieldCalculators.result({'count':count.ceilToDouble(),'initialLumens':count.ceilToDouble()*lumens});
  }
  static Map<String,double> materialQuantity(double length,double count,double waste,double pack) {
    _positive(length);_positive(count);_positive(pack);_check([waste]);
    if(count!=count.roundToDouble())throw ArgumentError('Number of runs must be a whole number.');
    final net=length*count;
    final gross=net*(1+waste/100);
    final packs=(gross/pack).ceilToDouble();
    return FieldCalculators.result({'net':net,'gross':gross,'packs':packs,'purchase':packs*pack});
  }
  static Map<String,double> drainageSlope(double length,double fall) {
    _positive(length);_check([fall]);
    return FieldCalculators.result({'percent':fall/1000/length*100,'mmPerM':fall/length});
  }
  static Map<String,double> acEnergy(double coolingKw,double cop,double hours,double days,double tariff) {
    _positive(coolingKw);_positive(cop);
    final kw=coolingKw/cop;
    return FieldCalculators.result({'input':kw,...FieldCalculators.energy(kw,hours,days,tariff)});
  }
  static Map<String,double> fireDemand(double density,double area,double additional) {
    _positive(density);_positive(area);_check([additional]);
    final sprinkler=density*area;
    return FieldCalculators.result({'sprinkler':sprinkler,'total':sprinkler+additional});
  }
  static Map<String,double> fireStorage(double flow,double minutes,double unusable) {
    _positive(flow);_positive(minutes);_check([unusable]);
    if(unusable>=100)throw ArgumentError('Unusable fraction must be less than 100%.');
    final usable=flow*minutes/1000;
    return FieldCalculators.result({'usable':usable,'gross':usable/(1-unusable/100)});
  }
  static Map<String,double> firePump(double flowLmin,double head,double efficiency) {
    return FieldCalculators.pump(flowLmin/60,head,efficiency);
  }
  static Map<String,double> extinguisherInventory(double requiredCount,double installedCount) {
    _positive(requiredCount);_check([installedCount]);
    if(requiredCount!=requiredCount.roundToDouble()||installedCount!=installedCount.roundToDouble())throw ArgumentError('Counts must be whole numbers.');
    return FieldCalculators.result({'shortfall':math.max(0.0,requiredCount-installedCount),
      'surplus':math.max(0.0,installedCount-requiredCount)});
  }
  static Map<String,double> pressureConversion(double kpa) {
    _check([kpa]);
    return FieldCalculators.result({'bar':kpa/100,'psi':kpa/6.894757293,'waterHead':kpa/9.80665});
  }
}
