class FirePumpPoint{
 final double flowM3h,headM;
 const FirePumpPoint(this.flowM3h,this.headM);
}
class FirePumpModel{
 final String name,source,listing;
 final double ratedFlow,ratedHead,driverKw,peakPowerKw;
 final List<FirePumpPoint> curve;
 const FirePumpModel(this.name,this.source,this.listing,this.ratedFlow,this.ratedHead,this.driverKw,this.peakPowerKw,this.curve);
}
/// Compares fixed-speed centrifugal candidate curves to entered approved limits.
/// A passing result is a numerical screen, not listing or fire code approval.
Map<String,dynamic> checkFirePump(FirePumpModel p,{required double designFlow,required double requiredHead,required double overloadPercent,required double overloadHeadPercent,required double maxChurnPercent,required double maxSuctionHead,required double maxDischargeHead}){
 if([p.ratedFlow,p.ratedHead,p.driverKw,p.peakPowerKw,designFlow,requiredHead,overloadPercent,overloadHeadPercent,maxChurnPercent,maxDischargeHead].any((n)=>!n.isFinite||n<=0)||!maxSuctionHead.isFinite||overloadPercent<100||overloadHeadPercent>100||maxChurnPercent<100||p.name.trim().isEmpty||p.source.trim().isEmpty||p.listing.trim().isEmpty||p.curve.length<3||p.curve.length>100)throw ArgumentError('Enter sourced pump data and valid approved design limits.');
 final points=[...p.curve]..sort((a,b)=>a.flowM3h.compareTo(b.flowM3h));
 for(var i=0;i<points.length;i++){
  final a=points[i];
  if(!a.flowM3h.isFinite||!a.headM.isFinite||a.flowM3h<0||a.headM<=0||(i>0&&(a.flowM3h<=points[i-1].flowM3h||a.headM>points[i-1].headM)))throw ArgumentError('Curve requires distinct increasing flows and non-increasing positive head.');
 }
 if(points.first.flowM3h!=0)throw ArgumentError('Include the manufacturer shutoff point at zero flow.');
 double? at(double q){
  if(q==0)return points.first.headM;
  for(var i=1;i<points.length;i++){final a=points[i-1],b=points[i];if(q>=a.flowM3h&&q<=b.flowM3h)return a.headM+(b.headM-a.headM)*(q-a.flowM3h)/(b.flowM3h-a.flowM3h);}
  return null;
 }
 final duty=at(designFlow),rated=at(p.ratedFlow),overloadFlow=p.ratedFlow*overloadPercent/100,overload=at(overloadFlow),churn=points.first.headM;
 final reasons=<String>[];
 if(designFlow>overloadFlow)reasons.add('Design flow exceeds entered overload limit');
 if(duty==null||duty<requiredHead)reasons.add('Design duty head insufficient or outside curve');
 if(rated==null||rated<p.ratedHead)reasons.add('Rated head not met or outside curve');
 if(overload==null||overload<p.ratedHead*overloadHeadPercent/100)reasons.add('Overload head not met or outside curve');
 if(churn>p.ratedHead*maxChurnPercent/100)reasons.add('Excessive shutoff head ratio');
 if(churn+maxSuctionHead>maxDischargeHead)reasons.add('Discharge pressure limit exceeded at shutoff');
 if(p.driverKw<p.peakPowerKw)reasons.add('Driver rating below manufacturer peak shaft power');
 return {'model':p.name,'source':p.source,'listingReference':p.listing,'pass':reasons.isEmpty,'reason':reasons.isEmpty?'All entered numerical limits passed':reasons.join('; '),'dutyHeadM':duty,'ratedCurveHeadM':rated,'overloadFlowM3h':overloadFlow,'overloadHeadM':overload,'churnHeadM':churn,'maxDischargeHeadM':churn+maxSuctionHead,'ratedFlowM3h':p.ratedFlow,'ratedHeadM':p.ratedHead,'driverKw':p.driverKw,'manufacturerPeakKw':p.peakPowerKw};
}
