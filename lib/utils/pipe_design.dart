
import 'dart:math' as math;

class PipeSize {
 final double od, bore;
 const PipeSize(this.od,this.bore);
}
const pprSizes=<PipeSize>[PipeSize(20,13.2),PipeSize(25,16.6),PipeSize(32,21.2),PipeSize(40,26.6),PipeSize(50,33.4),PipeSize(63,42),PipeSize(75,50),PipeSize(90,60),PipeSize(110,73.4),PipeSize(160,106.8),PipeSize(200,133.6)];
const peSizes=<PipeSize>[PipeSize(20,16),PipeSize(25,20.4),PipeSize(32,26),PipeSize(40,32.6),PipeSize(50,40.8),PipeSize(63,51.4),PipeSize(75,61.4),PipeSize(90,73.6),PipeSize(110,90),PipeSize(125,102.2),PipeSize(140,114.6),PipeSize(160,130.8),PipeSize(180,147.2),PipeSize(200,163.6),PipeSize(225,184),PipeSize(250,204.6),PipeSize(280,229.2),PipeSize(315,257.8),PipeSize(355,290.6)];

Map<String,double> pipeHydraulics({required double flowLs,required double boreMm,required double lengthM,required double roughnessMm,required double fittingsK}){
 if([flowLs,boreMm,lengthM,roughnessMm,fittingsK].any((x)=>!x.isFinite||x<0)||flowLs<=0||boreMm<=0)throw ArgumentError('Enter positive flow and bore, and non-negative route values.');
 final d=boreMm/1000, v=(flowLs/1000)/(math.pi*d*d/4), re=v*d/1.004e-6;
 final laminar=64/re;
 final turbulent=0.25/math.pow(math.log(roughnessMm/1000/(3.7*d)+5.74/math.pow(re,0.9))/math.ln10,2);
 final f=re<2300?laminar:re<4000?math.max(laminar,turbulent):turbulent;
 final head=(f*lengthM/d+fittingsK)*v*v/(2*9.81);
 if(!head.isFinite)throw ArgumentError('Hydraulic result outside supported range.');
 return {'velocityMps':v,'headLossM':head,'lossKpa':head*9.81,'reynolds':re};
}

Map<String,dynamic> selectWaterPipe({required List<PipeSize> sizes,required double flowLs,required double lengthM,required double roughnessMm,required double fittingsK,required double maxVelocity,required double availableLossKpa}){
 if(!maxVelocity.isFinite||maxVelocity<=0||!availableLossKpa.isFinite||availableLossKpa<=0)throw ArgumentError('Enter positive velocity limit and pressure-loss budget.');
 if(sizes.isEmpty||sizes.any((s)=>!s.od.isFinite||!s.bore.isFinite||s.bore<=0||s.od<=s.bore))throw ArgumentError('Enter valid catalogue outside and inside diameters.');
 final sorted=[...sizes]..sort((a,b)=>a.od.compareTo(b.od));
 for(final s in sorted){
  final r=pipeHydraulics(flowLs:flowLs,boreMm:s.bore,lengthM:lengthM,roughnessMm:roughnessMm,fittingsK:fittingsK);
  if(r['velocityMps']!<=maxVelocity&&r['lossKpa']!<=availableLossKpa)return {'outsideDiameterMm':s.od,'boreMm':s.bore,'flowLs':flowLs,'lengthM':lengthM,...r};
 }
 throw ArgumentError('No available catalogue size satisfies the entered velocity and pressure limits.');
}
