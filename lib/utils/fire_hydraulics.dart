import 'dart:math' as math;
import 'pipe_design.dart';

/// Ordered from supply toward the remote end; one flowing head per node.
/// Actual sprinkler flows depend on local pressure, not equal fixed flows.
class SprinklerNode {
 final String name;
 final double kMetric,minimumFlowLpm,minimumBar,lengthM,boreMm,riseM,roughnessMm,fittingsK;
 const SprinklerNode(this.name,this.kMetric,this.minimumFlowLpm,this.minimumBar,this.lengthM,this.boreMm,this.riseM,this.roughnessMm,this.fittingsK);
}
Map<String,dynamic> sprinklerLine({required List<SprinklerNode> heads,required double additionalLpm,required double durationMin,required double usablePercent,required double maxVelocity}){
 if(heads.isEmpty||heads.length>80||[additionalLpm,durationMin,usablePercent,maxVelocity].any((v)=>!v.isFinite||v<0)||durationMin<=0||usablePercent<=0||usablePercent>100||maxVelocity<=0)throw ArgumentError('Enter 1–80 heads, valid duration, usable storage and velocity limit.');
 for(final h in heads){
  if(h.name.trim().isEmpty||[h.kMetric,h.minimumFlowLpm,h.minimumBar,h.lengthM,h.boreMm,h.roughnessMm,h.fittingsK].any((n)=>!n.isFinite||n<0)||!h.riseM.isFinite||h.kMetric<=0||h.minimumFlowLpm<=0||h.minimumBar<=0||h.lengthM<=0||h.boreMm<=0)throw ArgumentError('Invalid head or pipe data: ${h.name}.');
 }
 Map<String,dynamic>? evaluate(double remoteBar){
  var pressure=remoteBar,flow=0.0;
  final rows=<Map<String,dynamic>>[];
  var pass=true;
  for(final h in heads.reversed){
   if(!pressure.isFinite||pressure<=0)return null;
   final discharge=h.kMetric*math.sqrt(pressure);
   flow+=discharge;
   if(discharge+1e-8<h.minimumFlowLpm||pressure+1e-8<h.minimumBar)pass=false;
   final loss=pipeHydraulics(flowLs:flow/60,boreMm:h.boreMm,lengthM:h.lengthM,roughnessMm:h.roughnessMm,fittingsK:h.fittingsK);
   rows.add({'name':h.name,'pressureBar':pressure,'dischargeLpm':discharge,'segmentFlowLpm':flow,'velocityMps':loss['velocityMps'],'lossKpa':loss['lossKpa']});
   pressure+=(loss['lossKpa']!+9.81*h.riseM)/100;
  }
  if(!pressure.isFinite||pressure<=0)return null;
  return {'pass':pass,'supplyBar':pressure,'sprinklerFlowLpm':flow,'heads':rows.reversed.toList()};
 }
 final remote=heads.last;
 var lo=math.max(remote.minimumBar,math.pow(remote.minimumFlowLpm/remote.kMetric,2).toDouble()),hi=lo;
 var trial=evaluate(hi);
 for(var i=0;i<40&&(trial==null||trial['pass']!=true);i++){hi*=2;if(hi>1000)throw ArgumentError('No supported pressure solution; review elevation, heads and route.');trial=evaluate(hi);}
 if(trial==null||trial['pass']!=true)throw ArgumentError('No supported pressure solution.');
 for(var i=0;i<55;i++){final mid=(lo+hi)/2;final r=evaluate(mid);if(r!=null&&r['pass']==true){hi=mid;trial=r;}else{lo=mid;}}
 final result=trial??(throw ArgumentError('No supported pressure solution.'));
 final rows=result['heads'] as List;
 if(rows.any((r)=>(r['velocityMps'] as num)>maxVelocity))throw ArgumentError('A segment exceeds the entered velocity limit at the calculated sprinkler flow. Increase its bore and recalculate.');
 final total=(result['sprinklerFlowLpm'] as double)+additionalLpm;
 final gross=total*durationMin/1000/(usablePercent/100);
 if(!gross.isFinite)throw ArgumentError('Storage result out of range.');
 return {...result,'totalLpm':total,'grossStorageM3':gross,'supplyHeadM':(result['supplyBar'] as double)*100/9.81};
}
