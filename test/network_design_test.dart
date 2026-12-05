import 'package:flutter_test/flutter_test.dart';
import 'package:mep_toolbox/utils/network_design.dart';
import 'package:mep_toolbox/utils/pipe_design.dart';
void main(){
 test('shared main carries sum and each branch meets residual and velocity',(){
  final r=sizeWaterNetwork(branches:const [WaterBranch(-1,'Main',0,20,0,2,0),WaterBranch(0,'A',0.4,10,2,2,100),WaterBranch(0,'B',0.6,15,4,2,100)],sizes:pprSizes,inletKpa:300,maxVelocity:1.5,roughnessMm:0.007);
  final rows=r['segments'] as List;
  expect(r['totalFlowLs'],1);
  expect(rows[0]['flowLs'],1);
  expect(rows[1]['flowLs'],0.4);
  expect(rows.every((v)=>v['pass']==true),isTrue);
  expect(rows[0]['boreMm'],greaterThanOrEqualTo(rows[1]['boreMm']));
 });
 test('rejects impossible supply and invalid parent',(){
  expect(()=>sizeWaterNetwork(branches:const [WaterBranch(-1,'A',1,10,10,0,100)],sizes:pprSizes,inletKpa:100,maxVelocity:1.5,roughnessMm:0.007),throwsArgumentError);
  expect(()=>sizeWaterNetwork(branches:const [WaterBranch(0,'A',1,10,0,0,0)],sizes:pprSizes,inletKpa:300,maxVelocity:1.5,roughnessMm:0.007),throwsArgumentError);
 });
}
