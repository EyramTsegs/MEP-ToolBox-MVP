import 'dart:math' as math;
import 'pipe_design.dart';

class WaterBranch {
 final int parent; // -1 is the supply; otherwise index of an earlier branch.
 final String name;
 final double demandLs,lengthM,riseM,fittingsK,residualKpa;
 const WaterBranch(this.parent,this.name,this.demandLs,this.lengthM,this.riseM,this.fittingsK,this.residualKpa);
}

/// Fixed simultaneous demand, rooted tree, one material series, no loops.
/// Start with largest bores, then reduce each segment while all nodes pass.
Map<String,dynamic> sizeWaterNetwork({required List<WaterBranch> branches,required List<PipeSize> sizes,required double inletKpa,required double maxVelocity,required double roughnessMm}){
 if(branches.isEmpty||branches.length>80||sizes.isEmpty||!inletKpa.isFinite||inletKpa<=0||!maxVelocity.isFinite||maxVelocity<=0||!roughnessMm.isFinite||roughnessMm<0)throw ArgumentError('Enter a valid supply, catalogue and 1–80 branches.');
 final catalog=[...sizes]..sort((a,b)=>a.bore.compareTo(b.bore));
 if(catalog.any((s)=>!s.od.isFinite||!s.bore.isFinite||s.bore<=0||s.od<=s.bore))throw ArgumentError('Invalid pipe catalogue.');
 final flows=branches.map((b)=>b.demandLs).toList();
 for(var i=0;i<branches.length;i++){
  final b=branches[i];
  if(b.parent < -1||b.parent>=i||b.name.trim().isEmpty||[b.demandLs,b.lengthM,b.fittingsK,b.residualKpa].any((n)=>!n.isFinite||n<0)||!b.riseM.isFinite||b.lengthM<=0)throw ArgumentError('Invalid branch ${i+1}: parent must precede child.');
 }
 for(var i=branches.length-1;i>=0;i--){final p=branches[i].parent;if(p>=0)flows[p]+=flows[i];}
 if(flows.any((q)=>!q.isFinite||q<=0))throw ArgumentError('Every branch must serve positive downstream demand.');
 final choices=List<int>.filled(branches.length,catalog.length-1);
 List<Map<String,dynamic>> evaluate(){
  final rows=<Map<String,dynamic>>[];
  for(var i=0;i<branches.length;i++){
   final b=branches[i],s=catalog[choices[i]];
   final h=pipeHydraulics(flowLs:flows[i],boreMm:s.bore,lengthM:b.lengthM,roughnessMm:roughnessMm,fittingsK:b.fittingsK);
   final upstream=b.parent<0?inletKpa:rows[b.parent]['residualKpa'] as double;
   final p=upstream-9.81*b.riseM-h['lossKpa']!;
   rows.add({'name':b.name,'parent':b.parent,'flowLs':flows[i],'lengthM':b.lengthM,'outsideDiameterMm':s.od,'boreMm':s.bore,...h,'residualKpa':p,'requiredKpa':b.residualKpa,'pass':p.isFinite&&p>=b.residualKpa&&h['velocityMps']!<=maxVelocity});
  }
  return rows;
 }
 bool passes(List<Map<String,dynamic>> r)=>r.every((v)=>v['pass']==true);
 if(!passes(evaluate()))throw ArgumentError('Even the largest catalogue pipes fail at least one pressure or velocity check. Review supply, elevation, flow or catalogue.');
 for(var i=0;i<branches.length;i++){
  while(choices[i]>0){choices[i]--;if(!passes(evaluate())){choices[i]++;break;}}
 }
 final rows=evaluate();
 final total=[for(var i=0;i<branches.length;i++)if(branches[i].parent<0)flows[i]].fold<double>(0,(a,b)=>a+b);
 return {'totalFlowLs':total,'minimumResidualKpa':rows.map((r)=>r['residualKpa'] as double).reduce(math.min),'segments':rows};
}
