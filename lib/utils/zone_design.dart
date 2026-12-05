import 'dart:math' as math;
import 'calculators.dart';

Map<String,dynamic> lightingZone({required double area,required double lux,required double lumens,required double watts,required double uf,required double mf,double? length,double? width}){
 final r=Calculators.lightingDesign(roomType:'',areaSqm:area,luxLevel:lux,lumensPerFitting:lumens,wattsPerFitting:watts,utilisationFactor:uf,maintenanceFactor:mf);
 var count=r['fittingsRequired'] as int;
 if(length!=null&&width!=null){
  Calculators.validate(length,'length',positive:true);Calculators.validate(width,'width',positive:true);
  if((length*width-area).abs()>0.01*area)throw ArgumentError('Room dimensions do not match the floor area.');
  final rows=math.max(1,math.sqrt(count*width/length).round());
  final cols=(count/rows).ceil();
  count=rows*cols;
  r.addAll({'rows':rows,'columns':cols,'lengthSpacingM':length/cols,'widthSpacingM':width/rows});
 }
 return {...r,'fittingsRequired':count,'estimatedWattage':count*watts,'achievedLux':count*lumens*uf*mf/area,'areaSqm':area};
}
/// Explicit component heat balance at selected coincident design conditions.
/// This is a steady-state screening calculation, not a full hourly cooling-load model.
Map<String,double> coolingHeatBalance({required double opaqueArea,required double opaqueU,required double roofArea,required double roofU,required double glassArea,required double glassU,required double deltaT,required double solarIrradiance,required double shgc,required int occupants,required double sensiblePersonW,required double latentPersonW,required double lightingW,required double equipmentW,required double freshAirLs,required double humidityDifferenceGkg}){
 for(final n in [opaqueArea,opaqueU,roofArea,roofU,glassArea,glassU,deltaT,solarIrradiance,shgc,occupants.toDouble(),sensiblePersonW,latentPersonW,lightingW,equipmentW,freshAirLs,humidityDifferenceGkg]){Calculators.validate(n,'heat balance input');}
 if(shgc>1)throw ArgumentError('SHGC must be between 0 and 1.');
 if((opaqueArea>0&&opaqueU==0)||(roofArea>0&&roofU==0)||(glassArea>0&&glassU==0))throw ArgumentError('Enter the actual U-value for each exposed surface.');
 final conduction=(opaqueArea*opaqueU+roofArea*roofU+glassArea*glassU)*deltaT;
 final solar=glassArea*solarIrradiance*shgc;
 final outdoorSensible=1.2*1.006*freshAirLs*deltaT;
 final outdoorLatent=1.2*2501*freshAirLs*humidityDifferenceGkg/1000;
 final sensible=conduction+solar+occupants*sensiblePersonW+lightingW+equipmentW+outdoorSensible;
 final latent=occupants*latentPersonW+outdoorLatent;
 Calculators.validate(sensible+latent,'total heat gain',positive:true);
 return {'conductionW':conduction,'solarW':solar,'outdoorSensibleW':outdoorSensible,'outdoorLatentW':outdoorLatent,'sensibleW':sensible,'latentW':latent,'coolingKw':(sensible+latent)/1000};
}
const coolingCatalogue=<int>[9000,12000,18000,24000,30000,36000,48000,60000];
Map<String,dynamic> coolingSelection({required double loadKw,required double reservePercent,required double siteFactor,int? customBtu,double? ratedInputKw,double? cop}){
 Calculators.validate(loadKw,'cooling load',positive:true);Calculators.validate(reservePercent,'reserve');
 Calculators.validate(siteFactor,'site capacity factor',positive:true);
 if(siteFactor>1)throw ArgumentError('Site capacity factor cannot exceed 1.');
 final required=loadKw*(1+reservePercent/100)*3412.141633/siteFactor;
 if(!required.isFinite||required>60000000)throw ArgumentError('Cooling requirement outside supported range.');
 if(customBtu!=null&&customBtu<=0)throw ArgumentError('Enter a positive supplier unit cooling capacity.');
 final count=(required/(customBtu??coolingCatalogue.last)).ceil();
 final unit=customBtu??coolingCatalogue.firstWhere((b)=>b*count>=required);
 if(ratedInputKw!=null)Calculators.validate(ratedInputKw,'unit electrical input',positive:true);
 if(cop!=null)Calculators.validate(cop,'rated COP',positive:true);
 final totalBtu=unit*count;
 final electrical=ratedInputKw!=null?count*ratedInputKw:cop!=null?totalBtu/3412.141633/cop:null;
 return {'coolingLoadKw':loadKw,'coolingLoadBtu':loadKw*3412.141633,'requiredNominalBtu':required,'recommendedSizeBtu':unit,'unitCount':count,'totalCapacityBtu':totalBtu,'siteDeliveredBtu':totalBtu*siteFactor,if(electrical!=null)'electricalInputKw':electrical,'electricalInputBasis':ratedInputKw!=null?'Entered rated input per unit':cop!=null?'Nominal cooling / entered rated COP':'Not entered'};
}
