import 'dart:math' as math;

class FireNode {
 final String name;
 final double elevation,k,minimumLpm,minimumBar;
 const FireNode(this.name,this.elevation,this.k,this.minimumLpm,this.minimumBar);
}
class FireLink {
 final int from,to;
 final double equivalentLength,boreMm,c;
 const FireLink(this.from,this.to,this.equivalentLength,this.boreMm,this.c);
}

/// Steady water network, fixed inlet head, Hazen-Williams SI, K sqrt(bar)
/// emitters. Nodal continuity solved by monotone coordinate bisection.
/// No control valves, pumps, pressure-dependent supply or transient events.
Map<String,dynamic> fireNetwork({required List<FireNode> nodes,required List<FireLink> links,required double supplyElevation,required double maxSupplyBar,required double maxVelocity,required double additionalLpm,required double durationMin,required double usablePercent}){
 if(nodes.isEmpty||nodes.length>40||links.isEmpty||links.length>80||!supplyElevation.isFinite||[maxSupplyBar,maxVelocity,durationMin,usablePercent].any((n)=>!n.isFinite||n<=0)||maxSupplyBar>100||usablePercent>100||!additionalLpm.isFinite||additionalLpm<0)throw ArgumentError('Enter valid supply, storage and a network of 1–40 nodes and up to 80 pipes.');
 for(final n in nodes){
  if(n.name.trim().isEmpty||!n.elevation.isFinite||[n.k,n.minimumLpm,n.minimumBar].any((v)=>!v.isFinite||v<0)||(n.k==0&&(n.minimumLpm>0))||(n.k>0&&(n.minimumLpm<=0||n.minimumBar<=0)))throw ArgumentError('Invalid node: ${n.name}. Junction K and flow must be zero; sprinklers need positive minimum flow and pressure.');
 }
 if(!nodes.any((n)=>n.k>0))throw ArgumentError('Add at least one operating sprinkler.');
 final count=nodes.length+1;
 final adj=List.generate(count,(_)=><int>[]);
 final resistance=<double>[];
 for(var i=0;i<links.length;i++){
  final p=links[i];
  if(p.from<0||p.from>=count||p.to<0||p.to>=count||p.from==p.to||[p.equivalentLength,p.boreMm,p.c].any((v)=>!v.isFinite||v<=0))throw ArgumentError('Invalid pipe ${i+1}.');
  adj[p.from].add(i);adj[p.to].add(i);
  final r=10.67*p.equivalentLength/(math.pow(p.c,1.852)*math.pow(p.boreMm/1000,4.87));
  if(!r.isFinite||r<=0)throw ArgumentError('Pipe resistance outside supported range.');
  resistance.add(r);
 }
 final reached=<int>{0},queue=<int>[0];
 for(var i=0;i<queue.length;i++){final j=queue[i];for(final e in adj[j]){final p=links[e],k=p.from==j?p.to:p.from;if(reached.add(k))queue.add(k);}}
 if(reached.length!=count)throw ArgumentError('Every node must connect to the inlet.');
 double q(double diff,int edge)=>diff==0?0:diff.sign*math.pow(diff.abs()/resistance[edge],1/1.852)*60000;
 double emit(int i,double h)=>nodes[i-1].k*math.sqrt(math.max(0,(h-nodes[i-1].elevation)*0.0981));
 Map<String,dynamic> solve(double inletBar){
  final inlet=supplyElevation+inletBar/0.0981;
  final floor=math.min(inlet,nodes.map((n)=>n.elevation).reduce(math.min));
  final h=List<double>.filled(count,inlet);
  double residual(int i,double trial){
   var net=-emit(i,trial);
   for(final e in adj[i]){final p=links[e],other=p.from==i?p.to:p.from;net+=q(h[other]-trial,e);}
   return net;
  }
  var err=double.infinity;
  for(var iter=0;iter<3000;iter++){
   for(var i=1;i<count;i++){
    var lo=floor,hi=inlet;
    for(var b=0;b<40;b++){final mid=(lo+hi)/2;if(residual(i,mid)>0){lo=mid;}else{hi=mid;}}
    h[i]=(lo+hi)/2;
   }
   err=0;
   for(var i=1;i<count;i++){err=math.max(err,residual(i,h[i]).abs());}
   if(err<0.0001)break;
  }
  if(!err.isFinite||err>=0.0001)throw ArgumentError('Hydraulic solver did not converge. Simplify the network or review pipe data; no result is accepted.');
  final rows=<Map<String,dynamic>>[];
  var total=0.0,pass=true;
  for(var i=1;i<count;i++){
   final n=nodes[i-1],bar=(h[i]-n.elevation)*0.0981,flow=emit(i,h[i]);
   total+=flow;
   if(bar<0||bar+1e-6<n.minimumBar||flow+0.0001<n.minimumLpm)pass=false;
   rows.add({'name':n.name,'pressureBar':bar,'flowLpm':flow,'minimumBar':n.minimumBar,'minimumLpm':n.minimumLpm});
  }
  final pipes=<Map<String,dynamic>>[];
  var supply=0.0,velocityPass=true;
  for(var i=0;i<links.length;i++){
   final p=links[i],flow=q(h[p.from]-h[p.to],i);
   if(p.from==0)supply+=flow;if(p.to==0)supply-=flow;
   final v=flow.abs()/60000/(math.pi*math.pow(p.boreMm/1000,2)/4);
   if(!v.isFinite||v>maxVelocity)velocityPass=false;
   pipes.add({'from':p.from,'to':p.to,'flowLpm':flow,'velocityMps':v,'boreMm':p.boreMm,'equivalentLengthM':p.equivalentLength});
  }
  if((supply-total).abs()>count*0.0001+0.001)throw ArgumentError('Network mass balance failed.');
  return {'nodes':rows,'pipes':pipes,'sprinklerFlowLpm':total,'inletBar':inletBar,'pressurePass':pass,'velocityPass':velocityPass,'maxContinuityResidualLpm':err};
 }
 var lo=0.0,hi=maxSupplyBar;
 var solution=solve(hi);
 if(solution['pressurePass']!=true)throw ArgumentError('Maximum inlet pressure does not meet every node requirement.');
 for(var i=0;i<25;i++){final mid=(lo+hi)/2;final s=solve(mid);if(s['pressurePass']==true){hi=mid;solution=s;}else{lo=mid;}}
 if(solution['velocityPass']!=true)throw ArgumentError('At required inlet pressure a pipe exceeds the velocity limit. Increase bore and recalculate.');
 final total=(solution['sprinklerFlowLpm'] as double)+additionalLpm;
 final storage=total*durationMin/1000/(usablePercent/100);
 if(!storage.isFinite)throw ArgumentError('Storage result outside supported range.');
 return {...solution,'totalLpm':total,'grossStorageM3':storage,'supplyHeadM':(solution['inletBar'] as double)/0.0981};
}
