import 'dart:math' as math;
import 'equipment_selection.dart';

/// Use actual selected backup demand, not the building's total load.
/// Phase-equivalent kVA is based on the maximum phase; it is not a
/// manufacturer transient or permitted unbalance verification.
Map<String,dynamic> sizeGeneratorFromDetailedDesign(Map<String,dynamic> design,{required double ratedPf,required double loadingPercent,required double reservePercent,required double siteFactor,required double extraStartingEquivalentKva}){
 double read(String key){final v=design[key];if(v is! num||!v.isFinite||v<0)throw ArgumentError('Invalid saved design field: $key.');return v.toDouble();}
 if(design['designVersion']!=1||![230,400].contains(design['voltage']))throw ArgumentError('Select a valid detailed design.');
 final kw=read('backupKw'),kva=read('backupKva'),phase=read('backupPhaseEquivalentKva'),start=read('backupStartingPhaseEquivalentKva');
 if(kw<=0||kva<kw||phase+1e-8<kva||start+1e-8<phase)throw ArgumentError('No valid backup demand or phase totals. Review selected backup equipment.');
 final r=sizeGenerator(runningKw:kw,loadPf:kw/kva,ratedPf:ratedPf,loadingPercent:loadingPercent,reservePercent:reservePercent,siteFactor:siteFactor,extraStartingKva:extraStartingEquivalentKva);
 final continuous=math.max(r['minimumContinuousKva'] as double,phase*(1+reservePercent/100)/(loadingPercent/100*siteFactor));
 final starting=math.max(r['startingScreenKva'] as double,(start+phase*reservePercent/100+extraStartingEquivalentKva)/siteFactor);
 final required=math.max(continuous,starting);
 if(!required.isFinite)throw ArgumentError('Generator requirement outside supported range.');
 final nominal=generatorRatings.where((v)=>v>=required).firstOrNull;
 final circuitPhases=<String,String>{};if(design['circuits'] is List){for(final c in design['circuits'] as List){if(c is Map&&c['id'] is String&&c['phase'] is String)circuitPhases[c['id'] as String]=c['phase'] as String;}}
 final rooms=<Map<String,dynamic>>[];
 if(design['rooms'] is List){for(final room in design['rooms'] as List){if(room is! Map||room['items'] is! List)continue;final items=[for(final i in room['items'] as List)if(i is Map&&i['backup']==true){...Map<String,dynamic>.from(i),'phase':circuitPhases[i['circuitId']]??'Unspecified'}];if(items.isNotEmpty)rooms.add({'room':room['room'],'building':room['building'],'floor':room['floor'],'backupKw':room['backupKw'],'backupKva':room['backupKva'],'backupStartingExtraKva':room['backupStartingExtraKva'],'items':items});}}
 return {...r,'minimumContinuousKva':continuous,'startingScreenKva':starting,'minimumNominalKva':required,'trialKva':nominal,'trialKw':nominal==null?null:nominal*ratedPf,'backupPhaseEquivalentKva':phase,'backupStartingPhaseEquivalentKva':start,'backupPhaseKva':design['backupPhaseKva'],'backupPhaseStartingKva':design['backupPhaseStartingKva'],'loadPf':kw/kva,'backupRooms':rooms};
}
