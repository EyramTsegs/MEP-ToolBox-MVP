import 'dart:math' as math;
import 'load_schedule.dart';
import 'equipment_selection.dart';

class DesignRoute{
 final double length,drop,minArea,otherFactor,soil,depth;
 final int temperature,groups;
 final double? faultKa,breakingKa,letThrough,breakerOverride;
 final String method,material,insulation;
 final bool terminals90;
 const DesignRoute({required this.length,required this.drop,required this.minArea,required this.temperature,required this.groups,required this.method,this.material='Copper',this.insulation='PVC',this.terminals90=false,this.otherFactor=1,this.soil=2.5,this.depth=0.7,this.faultKa,this.breakingKa,this.letThrough,this.breakerOverride});
 Map<String,dynamic> toJson()=>{'lengthM':length,'dropLimit':drop,'minArea':minArea,'temperature':temperature,'groups':groups,'method':method,'material':material,'insulation':insulation,'terminals90':terminals90,'otherFactor':otherFactor,'soil':soil,'depth':depth,'faultKa':faultKa,'breakingKa':breakingKa,'letThrough':letThrough,'breakerOverride':breakerOverride};
 Map<String,dynamic> size(double amps,int voltage,{required bool feeder}){
  // For three-phase four-wire feeders, use the worst phase and a conservative
  // round-trip impedance allowance, not the balanced-load drop prediction.
  final factor=feeder&&voltage==400?6.0:1.5;
  final r=selectCable(current:amps,length:length,voltage:voltage,pf:math.sqrt(0.5),method:method,temperature:temperature,circuits:groups,dropLimit:drop/factor,minArea:minArea,material:material,insulation:insulation,terminals90:terminals90,otherFactor:otherFactor,soilResistivity:soil,burialDepth:depth,faultKa:faultKa,breakerKa:breakingKa,letThrough:letThrough,breakerOverride:breakerOverride);
  return {...r,'lengthM':length,'routeDropScreenPercent':(r['dropPercent'] as num)*factor,'routeDropAllowancePercent':drop,'route':toJson(),'voltage':voltage};
 }
}
class DesignCircuit{
 final String id,name,board,phase;
 final DesignRoute? route;
 const DesignCircuit(this.id,this.name,this.board,this.phase,{this.route});
}
class DesignBoard{
 final String id,name;
 final DesignRoute? route;
 const DesignBoard(this.id,this.name,{this.route});
}
class _Load{
 double connectedKw=0,connectedKva=0,demandKw=0,demandKva=0,backupKw=0,backupKva=0,backupStart=0;
 void add(LoadItem item){
  final pf=double.tryParse(item.powerFactor),start=double.tryParse(item.startingKva);
  if(pf==null||!pf.isFinite||pf<=0||pf>1||start==null||!start.isFinite||start<0)throw ArgumentError('Enter actual input power factor (0–1) and nonnegative additional starting kVA.');
  final c=item.connectedW/1000,d=item.demandW/1000;
  connectedKw+=c;connectedKva+=c/pf;demandKw+=d;demandKva+=d/pf;
  if(item.backup){backupKw+=d;backupKva+=d/pf;backupStart+=start*int.parse(item.quantity);}
 }
 void merge(_Load v){connectedKw+=v.connectedKw;connectedKva+=v.connectedKva;demandKw+=v.demandKw;demandKva+=v.demandKva;backupKw+=v.backupKw;backupKva+=v.backupKva;backupStart+=v.backupStart;}
 Map<String,dynamic> toJson()=>{'connectedKw':connectedKw,'connectedKva':connectedKva,'demandKw':demandKw,'demandKva':demandKva,'backupKw':backupKw,'backupKva':backupKva,'backupStartingExtraKva':backupStart};
}
const _phaseNames=['L1','L2','L3'];
const _ways=[4,6,8,12,16,18,24,36,48];
double _max(List<double> l)=>l.reduce(math.max);
List<int> _indices(String phase)=>phase=='3P'?[0,1,2]:[_phaseNames.indexOf(phase)];

/// One main board feeding parallel sub-DBs, with single-phase or balanced
/// three-phase final circuits. Conservative scalar kVA sum per phase.
Map<String,dynamic> roomElectricalDesign({required List<LoadRoom> rooms,required List<DesignCircuit> circuits,required List<DesignBoard> boards,required int voltage,required double sparePercent,required double maximumPathDrop,DesignRoute? mainRoute,bool sizeRoutes=false}){
 if(![230,400].contains(voltage)||rooms.isEmpty||circuits.isEmpty||boards.isEmpty||rooms.length>100||circuits.length>120||boards.length>30||!sparePercent.isFinite||sparePercent<0||sparePercent>100||!maximumPathDrop.isFinite||maximumPathDrop<=0||maximumPathDrop>100)throw ArgumentError('Enter a valid supply, room/circuit/board schedule, spare ways and voltage-drop limit.');
 final boardMap={for(final b in boards)b.id:b},circuitMap={for(final c in circuits)c.id:c};
 if(boardMap.length!=boards.length||circuitMap.length!=circuits.length||boards.any((b)=>b.name.trim().isEmpty)||boards.map((b)=>b.name.trim().toLowerCase()).toSet().length!=boards.length)throw ArgumentError('DB names and IDs must be unique and nonempty.');
 for(final c in circuits){if(c.name.trim().isEmpty||!boardMap.containsKey(c.board)||!(voltage==230?['Auto','L1']:['Auto','L1','L2','L3','3P']).contains(c.phase))throw ArgumentError('Invalid board or phase for ${c.name}.');}
 final n=voltage==400?3:1,phaseV=voltage==400?400/math.sqrt(3):230.0;
 final loads={for(final c in circuits)c.id:_Load()},roomRows=<Map<String,dynamic>>[],total=_Load();
 final usedRooms=<String>{},usedItems=<int>{},usedSources=<String>{};
 for(final r in rooms){
  final identity=[r.building,r.floor,r.name].map((v)=>v.trim().toLowerCase()).join('|');
  if(r.name.trim().isEmpty||r.items.isEmpty||!usedRooms.add(identity))throw ArgumentError('Name every room uniquely within its building and floor, and add its equipment.');
  final rl=_Load(),items=<Map<String,dynamic>>[];
  for(final item in r.items){
   if(!usedItems.add(item.id)||!loads.containsKey(item.circuit))throw ArgumentError('Assign every appliance to a valid final circuit and avoid repeated item IDs.');
   final expected=circuitMap[item.circuit]!.phase=='3P'?'400V3P':'230V';
   if(item.connection!=expected)throw ArgumentError('Equipment supply does not match its assigned circuit: ${item.name.isEmpty?item.kind:item.name}.');
   if(item.sourceRef.isNotEmpty&&!usedSources.add(item.sourceRef))throw ArgumentError('The same imported equipment zone appears twice.');
   final one=_Load()..add(item);
   loads[item.circuit]!.merge(one);rl.merge(one);total.merge(one);
   items.add({...item.toJson(),'circuitId':item.circuit,'powerFactor':double.parse(item.powerFactor),'additionalStartingKvaEach':double.parse(item.startingKva),'connection':item.connection,if(item.sourceRef.isNotEmpty)'sourceRef':item.sourceRef,...one.toJson()});
  }
  roomRows.add({'room':r.name,'building':r.building,'floor':r.floor,'items':items,...rl.toJson()});
 }
 if(!total.demandKw.isFinite||total.demandKw<=0||!total.connectedKva.isFinite||!total.backupStart.isFinite)throw ArgumentError('Demand is zero or exceeds supported range.');
 if(circuits.any((c)=>loads[c.id]!.connectedKw<=0))throw ArgumentError('Every scheduled final circuit must have at least one connected load.');
 final global=List<double>.filled(n,0),assigned=<String,String>{};
 void assign(DesignCircuit c,String phase){
  assigned[c.id]=phase;final ids=_indices(phase);
  for(final i in ids){global[i]+=loads[c.id]!.demandKva/ids.length;}
 }
 for(final c in circuits.where((c)=>c.phase!='Auto')){assign(c,c.phase);}
 final auto=circuits.where((c)=>c.phase=='Auto').toList()..sort((a,b)=>loads[b.id]!.demandKva.compareTo(loads[a.id]!.demandKva));
 for(final c in auto){var i=0;for(var j=1;j<n;j++){if(global[j]<global[i])i=j;}assign(c,_phaseNames[i]);}
 final circuitRows=<Map<String,dynamic>>[],boardRows=<Map<String,dynamic>>[],backup=List<double>.filled(n,0),backupStart=List<double>.filled(n,0);
 final boardDemand={for(final b in boards)b.id:List<double>.filled(n,0)},boardWays={for(final b in boards)b.id:List<int>.filled(n,0)};
 for(final c in circuits){
  final v=loads[c.id]!,phase=assigned[c.id]!,ids=_indices(phase),cVoltage=phase=='3P'?400:230;
  final designCurrent=v.connectedKva*1000/(phase=='3P'?math.sqrt(3)*400:230);
  for(final i in ids){boardDemand[c.board]![i]+=v.demandKva/ids.length;boardWays[c.board]![i]++;backup[i]+=v.backupKva/ids.length;backupStart[i]+=v.backupStart/ids.length;}
  final row=<String,dynamic>{'id':c.id,'name':c.name,'boardId':c.board,'board':boardMap[c.board]!.name,'phase':phase,'voltage':cVoltage,...v.toJson(),'designCurrentA':designCurrent,'demandCurrentA':v.demandKva*1000/(phase=='3P'?math.sqrt(3)*400:230),'rooms':[for(final r in rooms)if(r.items.any((i)=>i.circuit==c.id))[r.building,r.floor,r.name].where((v)=>v.isNotEmpty).join(' / ')]};
  if(sizeRoutes){if(c.route==null)throw ArgumentError('Enter cable route conditions for ${c.name}.');row['cable']=c.route!.size(designCurrent,cVoltage,feeder:false);}
  circuitRows.add(row);
 }
 for(final b in boards){
  final phaseKva=boardDemand[b.id]!,ways=boardWays[b.id]!;
  if(ways.every((v)=>v==0))throw ArgumentError('Assign final circuits to ${b.name}.');
  final amps=phaseKva.map((v)=>v*1000/phaseV).toList(),maxA=_max(amps);
  final requiredWays=(ways.reduce(math.max)*(1+sparePercent/100)).ceil();
  final trialWays=_ways.where((v)=>v>=requiredWays).firstOrNull;
  final breaker=breakerRatings.where((v)=>v>=maxA).firstOrNull;
  final row=<String,dynamic>{'id':b.id,'name':b.name,'phaseDemandKva':phaseKva,'phaseCurrentA':amps,'maxPhaseA':maxA,'usedWaysPerPhase':ways,'minimumWaysPerPhase':requiredWays,'trialWaysPerPhase':trialWays,'trialIncomerA':breaker,'trialBusbarMinimumA':breaker,'totalDemandKva':phaseKva.fold<double>(0,(a,b)=>a+b)};
  if(sizeRoutes){if(b.route==null)throw ArgumentError('Enter feeder conditions for ${b.name}.');if(maxA<=0)throw ArgumentError('${b.name} has no simultaneous demand. Review demand factors.');final feeder=b.route!.size(maxA,voltage,feeder:true);row['feeder']=feeder;row['trialIncomerA']=feeder['breakerA'];row['trialBusbarMinimumA']=feeder['breakerA'];}
  boardRows.add(row);
 }
 final phaseA=global.map((v)=>v*1000/phaseV).toList(),maxA=_max(phaseA);
 final mainBreaker=breakerRatings.where((v)=>v>=maxA).firstOrNull;
 final main=<String,dynamic>{'name':'Main distribution board','phaseCurrentA':phaseA,'maxPhaseA':maxA,'outgoingFeeders':boards.length,'minimumWaysPerPhase':(boards.length*(1+sparePercent/100)).ceil(),'trialWaysPerPhase':_ways.where((v)=>v>=(boards.length*(1+sparePercent/100)).ceil()).firstOrNull,'trialIncomerA':mainBreaker,'trialBusbarMinimumA':mainBreaker};
 if(sizeRoutes){
  if(mainRoute==null)throw ArgumentError('Enter the incoming main cable conditions.');
  final m=mainRoute.size(maxA,voltage,feeder:true);main['cable']=m;main['trialIncomerA']=m['breakerA'];main['trialBusbarMinimumA']=m['breakerA'];
  for(final c in circuitRows){
   final db=boardRows.firstWhere((b)=>b['id']==c['boardId']);
   final drop=(m['routeDropScreenPercent'] as num)+(db['feeder']['routeDropScreenPercent'] as num)+(c['cable']['routeDropScreenPercent'] as num);
   c['pathDropScreenPercent']=drop;
   c['pathDropPass']=drop<=maximumPathDrop;
  }
 }
 final maxBackup=_max(backup),starting=List.generate(n,(i)=>backup[i]+backupStart[i]);
 return {'designVersion':1,'voltage':voltage,...total.toJson(),'totalLoadKw':total.demandKw,'totalLoadKva':total.demandKva,'currentAmps':maxA,'phaseDemandKva':global,'phaseCurrentA':phaseA,'backupPhaseKva':backup,'backupPhaseStartingKva':starting,'backupPhaseEquivalentKva':n*maxBackup,'backupStartingPhaseEquivalentKva':n*_max(starting),'rooms':roomRows,'circuits':circuitRows,'boards':boardRows,'mainBoard':main,'routesSized':sizeRoutes,'maximumPathDropPercent':maximumPathDrop,'pathDropPass':sizeRoutes&&circuitRows.every((c)=>c['pathDropPass']==true)};
}
