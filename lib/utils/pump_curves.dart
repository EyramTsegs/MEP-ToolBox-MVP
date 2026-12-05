import 'dart:math' as math;

class PumpPoint {
 final double flowM3h,headM,efficiencyPercent,npshrM;
 const PumpPoint(this.flowM3h,this.headM,this.efficiencyPercent,this.npshrM);
}
class PumpCandidate {
 final String model,source;
 final double motorKw,minFlow,maxFlow;
 final List<PumpPoint> points;
 const PumpCandidate(this.model,this.source,this.motorKw,this.minFlow,this.maxFlow,this.points);
}
/// Checks the operating point against the entered system curve, no extrapolation.
/// Data must be for the actual speed, impeller, liquid and operating conditions.
Map<String,dynamic> evaluatePump(PumpCandidate pump,{required double designFlow,required double staticHead,required double designLoss,required double maxFlow,required double npsha,required double npshMargin}){
 if([designFlow,staticHead,designLoss,maxFlow,npsha,npshMargin,pump.motorKw,pump.minFlow,pump.maxFlow].any((x)=>!x.isFinite||x<0)||designFlow<=0||designLoss<=0||maxFlow<designFlow||npsha<=0||pump.motorKw<=0||pump.minFlow>=pump.maxFlow||pump.model.trim().isEmpty||pump.source.trim().isEmpty||pump.points.length<2||pump.points.length>100)throw ArgumentError('Enter valid system conditions, model, source, operating range and curve.');
 final p=[...pump.points]..sort((a,b)=>a.flowM3h.compareTo(b.flowM3h));
 for(var i=0;i<p.length;i++){
  final a=p[i];
  if([a.flowM3h,a.headM,a.efficiencyPercent,a.npshrM].any((v)=>!v.isFinite||v<0)||a.efficiencyPercent<=0||a.efficiencyPercent>100||(i>0&&(a.flowM3h<=p[i-1].flowM3h||a.headM>p[i-1].headM)))throw ArgumentError('Curve must have distinct increasing flows and non-increasing heads, with valid efficiency and NPSHr.');
 }
 if(pump.minFlow<p.first.flowM3h||pump.maxFlow>p.last.flowM3h)throw ArgumentError('Manufacturer operating range must lie within entered curve points.');
 double system(double q)=>staticHead+designLoss*math.pow(q/designFlow,2);
 PumpPoint at(double q){
  for(var i=1;i<p.length;i++){final a=p[i-1],b=p[i];if(q>=a.flowM3h&&q<=b.flowM3h){final t=(q-a.flowM3h)/(b.flowM3h-a.flowM3h);return PumpPoint(q,a.headM+t*(b.headM-a.headM),a.efficiencyPercent+t*(b.efficiencyPercent-a.efficiencyPercent),a.npshrM+t*(b.npshrM-a.npshrM));}}
  throw ArgumentError('Operating point outside curve.');
 }
 final lo=pump.minFlow,hi=pump.maxFlow;
 if(at(lo).headM<system(lo)||at(hi).headM>system(hi))return {'model':pump.model,'source':pump.source,'pass':false,'reason':'No intersection within manufacturer operating range.'};
 var a=lo,b=hi;
 for(var i=0;i<60;i++){final m=(a+b)/2;if(at(m).headM>=system(m)){a=m;}else{b=m;}}
 final point=at((a+b)/2);
 final shaft=9.80665*(point.flowM3h/3600)*point.headM/(point.efficiencyPercent/100);
 final checks=<String>[];
 if(point.flowM3h+1e-7<designFlow)checks.add('Insufficient flow');
 if(point.flowM3h-1e-7>maxFlow)checks.add('Excessive flow');
 if(shaft>pump.motorKw)checks.add('Insufficient motor shaft rating');
 if(npsha<point.npshrM+npshMargin)checks.add('Insufficient NPSH margin');
 return {'model':pump.model,'source':pump.source,'pass':checks.isEmpty,'reason':checks.isEmpty?'Entered duty checks passed':checks.join('; '),'flowM3h':point.flowM3h,'headM':point.headM,'shaftKw':shaft,'efficiencyPercent':point.efficiencyPercent,'npshrM':point.npshrM,'motorKw':pump.motorKw};
}
