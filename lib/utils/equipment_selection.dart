import 'dart:math' as math;
import 'cable_reference.dart';

const cableSource='IEC 60364-5-52:2009 B.52.2–5, B.52.14–17 via public technical guides. Ghana GS 1009:2024 not yet verified.';
const cableSourceUrl='https://www.electrical-installation.org/enwiki/General_method_for_cable_sizing';
const cableTwoSourceUrl='https://www.asutpp.com/continuous-current-carrying-capacity.html';
const cableDropSourceUrl='https://www.electrical-installation.org/enwiki/Calculation_of_voltage_drop_in_steady_load_conditions';
const cableGroupSourceUrl='https://www.electrical-installation.org/enwiki/Recommended_simplified_approach_for_cable_sizing';
const cableSizes=<double>[1.5,2.5,4,6,10,16,25,35,50,70,95,120,150,185,240,300];
const cableTemps=<int,double>{10:1.22,15:1.17,20:1.12,25:1.06,30:1,35:0.94,40:0.87,45:0.79,50:0.71,55:0.61,60:0.50};
const cableGroups=<int>[1,2,3,4,5,6,7,8,9,12,16,20];
const breakerRatings=<double>[6,10,16,20,25,32,40,50,63,80,100,125,160,200,250,315,400,500,630];
void _number(double n,String name,{bool positive=false}){
 if(!n.isFinite||n<0||(positive&&n==0))throw ArgumentError('Enter a valid $name.');
}
Map<String,dynamic> selectCable({required double current,required double length,
 required int voltage,required double pf,required String method,
 required int temperature,required int circuits,required double dropLimit,
 required double minArea, String material='Copper',String insulation='PVC',
 bool terminals90=false,double soilResistivity=2.5,double burialDepth=0.7,
 double? faultKa,double? breakerKa,double? letThrough,double? breakerOverride,
 Map<double,double>? manufacturerRatings,String? manufacturerSource,double? manufacturerK,
 double otherFactor=1,double overloadRatio=1.45}){
 for(final e in {'current':current,'length':length,'power factor':pf,'voltage drop limit':dropLimit,'minimum area':minArea,'other correction factor':otherFactor,'overload ratio':overloadRatio}.entries){_number(e.value,e.key,positive:true);}
 if(pf>1||dropLimit>100||otherFactor>1||overloadRatio<1||![230,400].contains(voltage))throw ArgumentError('Unsupported circuit parameters.');
 final buried=method.startsWith('D');
 if(buried&&(circuits!=1||!burialDepth.isFinite||burialDepth<=0||burialDepth>0.8))throw ArgumentError('Buried reference is limited to one circuit and depth up to 0.8 m; grouped or deeper runs require a validated manufacturer rating.');
 final effectiveInsulation=insulation=='PVC'||terminals90?insulation:'PVC';
 final tf=temperatureFactors(effectiveInsulation,method);
 final temperatureKey=tf.keys.where((t)=>t>=temperature).firstOrNull;
 if(temperatureKey==null||temperature<10)throw ArgumentError('Temperature outside supported reference range.');
 if(!airGrouping.containsKey(circuits))throw ArgumentError('Select a supported circuit grouping count.');
 for(final n in [faultKa,breakerKa,letThrough,breakerOverride,manufacturerK]){if(n!=null)_number(n,'fault/protection input',positive:true);}
 if((faultKa==null)!=(breakerKa==null))throw ArgumentError('Enter both prospective fault current and breaker breaking capacity, or leave both blank.');
 final breaker=breakerOverride??breakerRatings.where((n)=>n>=current).firstOrNull;
 if(breaker==null||breaker<current)throw ArgumentError('No supported breaker rating, or entered breaker is below the design current.');
 if(faultKa!=null&&breakerKa!<faultKa)throw ArgumentError('Entered breaking capacity is below prospective fault current.');
 final kt=tf[temperatureKey]!,kg=buried?1.0:airGrouping[circuits]!;
 final ks=soilCorrection(method,soilResistivity);
 final ratings=manufacturerRatings??cableRatings(material,effectiveInsulation,voltage==230?2:3,method);
 if(manufacturerRatings!=null&&(manufacturerSource==null||manufacturerSource.trim().isEmpty))throw ArgumentError('Identify the manufacturer rating source and its reference installation conditions.');
 final sizes=ratings.keys.toList()..sort();
 if(sizes.isEmpty)throw ArgumentError('No cable ratings available for these conditions.');
 final copper=material=='Copper';
 final k=manufacturerK??(effectiveInsulation=='PVC'?(copper?115.0:76.0):(copper?143.0:94.0));
 // Conservative operating-temperature resistivity; 0.08 ohm/km reactance approximation.
 final rho=(copper?23.7:38.0)*(effectiveInsulation=='PVC'?1:1.065);
 for(final area in sizes){
  final ref=ratings[area]!;
  _number(area,'conductor area',positive:true);_number(ref,'reference ampacity',positive:true);
  final iz=ref*kt*kg*ks*otherFactor;
  if(area<minArea||iz<breaker||overloadRatio*breaker>1.45*iz)continue;
  final drop=(voltage==230?2:math.sqrt(3))*current*length/1000*(rho/area*pf+0.08*math.sqrt(1-pf*pf));
  final percent=drop/voltage*100;
  if(!percent.isFinite||percent>dropLimit)continue;
  if(letThrough!=null&&letThrough>math.pow(k*area,2))continue;
  return {'areaMm2':area,'breakerA':breaker,'material':material,'insulation':insulation,'ratingBasis':effectiveInsulation,'referenceA':ref,'correctedA':iz,'temperatureFactor':kt,'groupFactor':kg,'soilFactor':ks,'otherFactor':otherFactor,'dropV':drop,'dropPercent':percent,'breakingCapacityChecked':faultKa!=null,'thermalChecked':letThrough!=null,'source':manufacturerRatings==null?cableSource:manufacturerSource,'sourceUrl':cableSourceUrl,'twoLoadedSource':cableTwoSourceUrl,'groupSource':cableGroupSourceUrl,'dropSource':cableDropSourceUrl};
 }
 throw ArgumentError('No conductor in this reference catalogue meets all entered checks. Review installation, protection, load and route, or use a verified manufacturer rating.');
}

const generatorRatings=<double>[5,7.5,10,12.5,15,20,25,30,40,50,60,75,100,125,150,200,250,300,400,500,625,750,1000,1250,1500,2000];
Map<String,dynamic> sizeGenerator({required double runningKw,required double loadPf,required double ratedPf,required double loadingPercent,required double reservePercent,required double siteFactor,required double extraStartingKva}){
 for(final e in {'running load':runningKw,'load power factor':loadPf,'generator rated power factor':ratedPf,'permitted loading':loadingPercent,'site derating factor':siteFactor}.entries){_number(e.value,e.key,positive:true);}
 _number(reservePercent,'reserve');_number(extraStartingKva,'additional starting kVA');
 if(loadPf>1||ratedPf>1||loadingPercent>100||siteFactor>1)throw ArgumentError('Power factors and site factor must not exceed 1; loading must not exceed 100%.');
 final kw=runningKw*(1+reservePercent/100);
 final kva=kw/loadPf;
 final requiredKva=math.max(kva,kw/ratedPf)/(loadingPercent/100*siteFactor);
 // Starting headroom is a conservative apparent-power screen, not an alternator transient model.
 final startingKva=(kva+extraStartingKva)/siteFactor;
 final candidate=math.max(requiredKva,startingKva);
 if(!candidate.isFinite)throw ArgumentError('Generator requirement is outside the supported range.');
 final nominal=generatorRatings.where((v)=>v>=candidate).firstOrNull;
 return {'runningKw':runningKw,'designKw':kw,'designKva':kva,'minimumContinuousKva':requiredKva,'startingScreenKva':startingKva,'minimumNominalKva':candidate,'trialKva':nominal,'trialKw':nominal==null?null:nominal*ratedPf};
}
