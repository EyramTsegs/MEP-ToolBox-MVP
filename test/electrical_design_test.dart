import 'package:flutter_test/flutter_test.dart';
import 'package:mep_toolbox/utils/electrical_design.dart';
import 'package:mep_toolbox/utils/load_schedule.dart';
LoadItem item(int id,String c,String w,{String demand='100',String pf='1',bool backup=true,String start='0'})=>LoadItem(id:id,name:'Equipment',circuit:c,watts:w,powerFactor:pf,simultaneous:demand,backup:backup,startingKva:start);
void main(){
 test('three-phase load is balanced and mismatched supply is rejected',(){
  Map<String,dynamic> run(LoadItem x)=>roomElectricalDesign(rooms:[LoadRoom(1,name:'Plant',items:[x])],circuits:const [DesignCircuit('c','Pump','b','3P')],boards:const [DesignBoard('b','DB')],voltage:400,sparePercent:25,maximumPathDrop:5);
  final x=item(2,'c','12000',pf:'0.8');expect(()=>run(x),throwsArgumentError);
  final r=run(x.copy(connection:'400V3P'));
  expect(r['totalLoadKva'],15);expect((r['phaseDemandKva'] as List),[5,5,5]);
  expect((r['boards'] as List).single['usedWaysPerPhase'],[1,1,1]);
  expect((r['boards'] as List).single['minimumWaysPerPhase'],2);
 });
 test('same saved zone cannot be counted twice',(){
  final a=item(2,'c','100').copy(sourceRef:'record:0'),b=item(3,'c','100').copy(sourceRef:'record:0');
  expect(()=>roomElectricalDesign(rooms:[LoadRoom(1,name:'Room',items:[a,b])],circuits:const [DesignCircuit('c','Circuit','b','L1')],boards:const [DesignBoard('b','DB')],voltage:230,sparePercent:25,maximumPathDrop:5),throwsArgumentError);
 });
 test('shared circuits, room totals, phase allocation and backup retain separate scopes',(){
  final r=roomElectricalDesign(rooms:[LoadRoom(1,name:'Kitchen',items:[item(2,'c1','2300',demand:'50',pf:'0.5'),item(3,'c2','2300',backup:false)]),LoadRoom(4,name:'Office',items:[item(5,'c1','2300'),item(6,'c3','4600',start:'2')])],circuits:const [DesignCircuit('c1','Sockets','b1','L1'),DesignCircuit('c2','Kitchen','b1','L2'),DesignCircuit('c3','AC','b2','Auto')],boards:const [DesignBoard('b1','DB1'),DesignBoard('b2','DB2')],voltage:400,sparePercent:25,maximumPathDrop:5);
  expect(r['connectedKw'],11.5);expect(r['totalLoadKw'],10.35);expect(r['backupKw'],closeTo(8.05,1e-8));
  final c=r['circuits'] as List;expect(c[0]['designCurrentA'],closeTo(30,1e-8));expect(c[0]['rooms'],['Kitchen','Office']);expect(c[2]['phase'],'L3');
  expect(r['backupPhaseEquivalentKva'],closeTo(13.8,1e-8));expect(r['backupStartingPhaseEquivalentKva'],closeTo(19.8,1e-8));
 });
 test('connected final circuit protection is not reduced by board demand',(){
  final route=DesignRoute(length:10,drop:2,minArea:1.5,temperature:30,groups:1,method:'B1');
  final r=roomElectricalDesign(rooms:[LoadRoom(1,name:'Room',items:[item(2,'c','4600',demand:'50')])],circuits:[DesignCircuit('c','Sockets','b','L1',route:route)],boards:[DesignBoard('b','DB',route:route)],voltage:230,sparePercent:25,maximumPathDrop:6,mainRoute:route,sizeRoutes:true);
  expect((r['circuits'] as List).single['designCurrentA'],20);
  expect((r['circuits'] as List).single['cable']['breakerA'],20);
  expect((r['boards'] as List).single['maxPhaseA'],10);
  expect(r['routesSized'],true);
 });
 test('invalid circuit assignment fails instead of dropping equipment',(){
  expect(()=>roomElectricalDesign(rooms:[LoadRoom(1,name:'Room',items:[item(2,'missing','100')])],circuits:const [DesignCircuit('c','Circuit','b','L1')],boards:const [DesignBoard('b','DB')],voltage:230,sparePercent:25,maximumPathDrop:5),throwsArgumentError);
 });
}
