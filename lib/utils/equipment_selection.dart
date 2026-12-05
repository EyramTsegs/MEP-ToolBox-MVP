import 'dart:math' as math;

const cableSource='IEC 60364-5-52:2009 B.52.2/B.52.4 (PVC copper), B.52.14; Schneider Electrical Installation Guide G12/G20/G22 and steady-state voltage drop. Ghana code applicability not verified.';
const cableSourceUrl='https://www.electrical-installation.org/enwiki/General_method_for_cable_sizing';
const cableTwoSourceUrl='https://www.ti-soft.com/en/support/help/electricaldesign/standards/iec-60364-5-52/current-carrying-capacity/table_b_52_2';
const cableDropSourceUrl='https://www.electrical-installation.org/enwiki/Calculation_of_voltage_drop_in_steady_load_conditions';
const cableGroupSourceUrl='https://www.electrical-installation.org/enwiki/Recommended_simplified_approach_for_cable_sizing';

// Limited copper PVC table: 30 C air, 70 C conductor, one circuit.
// No interpolation of missing installation configurations.
const cableSizes=<double>[1.5,2.5,4,6,10,16,25,35,50,70,95,120];
const _two=<String,List<double>>{
 'B1':[17.5,24,32,41,57,76,101,125,151,192,232,269],
 'B2':[16.5,23,30,38,52,69,90,111,133,168,201,232],
 'C':[19.5,27,36,46,63,85,112,138,168,213,258,299],
};
const _three=<String,List<double>>{
 'B1':[15.5,21,28,36,50,68,89,110,134,171,207,239],
 'B2':[15,20,27,34,46,62,80,99,118,149,179,206],
 'C':[17.5,24,32,41,57,76,96,119,144,184,223,259],
};
const cableTemps=<int,double>{10:1.22,15:1.17,20:1.12,25:1.06,30:1,35:0.94,40:0.87,45:0.79,50:0.71,55:0.61,60:0.50};
const cableGroups=<int>[1,2,3,4,6,9];
const _enclosed=<double>[1,0.8,0.7,0.7,0.55,0.5];
const _wall=<double>[1,0.85,0.8,0.75,0.7,0.7];
const _breakers=<double>[6,10,16,20,25,32,40,50,63];
void _number(double n,String name,{bool positive=false}){
 if(!n.isFinite||n<0||(positive&&n==0))throw ArgumentError('Enter a valid $name.');
}
Map<String,dynamic> selectCable({required double current,required double length,
 required int voltage,required double pf,required String method,
 required int temperature,required int circuits,required double dropLimit,
 required double minArea, double? faultKa,double? breakerKa,double? letThrough}){
 for(final e in {'current':current,'length':length,'power factor':pf,'voltage drop limit':dropLimit,'minimum area':minArea}.entries){_number(e.value,e.key,positive:true);}
 if(pf>1||dropLimit>100||![230,400].contains(voltage)||!_two.containsKey(method)||!cableTemps.containsKey(temperature)||!cableGroups.contains(circuits))throw ArgumentError('Unsupported cable configuration.');
 for(final n in [faultKa,breakerKa,letThrough]){if(n!=null)_number(n,'fault/protection input',positive:true);}
 if((faultKa==null)!=(breakerKa==null))throw ArgumentError('Enter both prospective fault current and breaker breaking capacity, or leave both blank.');
 final breaker=_breakers.where((n)=>n>=current).firstOrNull;
 if(breaker==null)throw ArgumentError('Load exceeds the supported 63 A breaker range; use the dedicated feeder/protection design.');
 if(faultKa!=null&&breakerKa!<faultKa)throw ArgumentError('Entered breaker breaking capacity is below prospective fault current.');
 final kt=cableTemps[temperature]!,kg=(method=='C'?_wall:_enclosed)[cableGroups.indexOf(circuits)];
 final ratings=(voltage==230?_two:_three)[method]!;
 for(var i=0;i<cableSizes.length;i++){
  final area=cableSizes[i],iz=ratings[i]*kt*kg;
  if(area<minArea||iz<breaker)continue;
  // Conservative resistance assumption; steady-state lagging PF.
  final drop=(voltage==230?2:math.sqrt(3))*current*length/1000*(23.7/area*pf+0.08*math.sqrt(1-pf*pf));
  final percent=drop/voltage*100;
  if(!percent.isFinite||percent>dropLimit)continue;
  if(letThrough!=null&&letThrough>math.pow(115*area,2))continue;
  return {'areaMm2':area,'breakerA':breaker,'referenceA':ratings[i],'correctedA':iz,'temperatureFactor':kt,'groupFactor':kg,'dropV':drop,'dropPercent':percent,'breakingCapacityChecked':faultKa!=null,'thermalChecked':letThrough!=null,'source':cableSource,'sourceUrl':cableSourceUrl,'twoLoadedSource':cableTwoSourceUrl,'groupSource':cableGroupSourceUrl,'dropSource':cableDropSourceUrl};
 }
 throw ArgumentError('No cable in the supported range meets every entered check. Review the load, route, minimum area and installation conditions.');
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
