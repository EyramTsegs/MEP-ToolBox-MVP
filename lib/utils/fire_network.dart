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
/// emitters. Mixed flow/head Newton solver checks continuity and energy independently.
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
  final r=10.67*p.equivalentLength/(math.pow(p.c,1.852)*math.pow(p.boreMm/1000,4.87)*math.pow(60000,1.852));
  if(!r.isFinite||r<=0)throw ArgumentError('Pipe resistance outside supported range.');
  resistance.add(r);
 }
 final parent=List<int>.filled(count,-1),parentEdge=List<int>.filled(count,-1),queue=<int>[0];
 parent[0]=0;
 for(var i=0;i<queue.length;i++){final j=queue[i];for(final e in adj[j]){final p=links[e],k=p.from==j?p.to:p.from;if(parent[k]<0){parent[k]=j;parentEdge[k]=e;queue.add(k);}}}
 if(queue.length!=count)throw ArgumentError('Every node must connect to the inlet.');
 double loss(double flow,int edge)=>resistance[edge]*flow.sign*math.pow(flow.abs(),1.852);
 double emit(int i,double h)=>nodes[i-1].k*math.sqrt(math.max(0,(h-nodes[i-1].elevation)*0.0981));
 Map<String,dynamic> solve(double inletBar){
  final inlet=supplyElevation+inletBar/0.0981;
  var h=List<double>.filled(count,inlet),f=List<double>.filled(links.length,0);
  final initialDemand=<double>[0,for(var i=1;i<count;i++)emit(i,inlet)];
  // Initialize from a connected spanning tree; leave extra loop flows zero.
  for(var a=queue.length-1;a>0;a--){
   final i=queue[a],e=parentEdge[i],p=parent[i];
   f[e]=links[e].from==p?initialDemand[i]:-initialDemand[i];
   initialDemand[p]+=initialDemand[i];
  }
  final flowScale=math.max(1.0,initialDemand.reduce(math.max)),headScale=math.max(1.0,(inlet-supplyElevation).abs());
  ({List<double> c,List<double> e,double merit,double maxC,double maxE}) residual(List<double> heads,List<double> flows){
   final c=[for(var i=1;i<count;i++)-emit(i,heads[i])],e=<double>[];
   for(var i=0;i<links.length;i++){
    final p=links[i],q=flows[i];
    if(p.from>0)c[p.from-1]-=q;if(p.to>0)c[p.to-1]+=q;
    e.add(heads[p.from]-heads[p.to]-loss(q,i));
   }
   final merit=c.fold<double>(0,(a,b)=>a+math.pow(b/flowScale,2))+e.fold<double>(0,(a,b)=>a+math.pow(b/headScale,2));
   return (c:c,e:e,merit:merit,maxC:c.map((x)=>x.abs()).reduce(math.max),maxE:e.map((x)=>x.abs()).reduce(math.max));
  }
  var res=residual(h,f);
  bool converged()=>res.maxC<0.0001&&res.maxE<0.0000001&&res.merit.isFinite;
  final n=count-1;
  for(var iter=0;iter<200&&!converged();iter++){
   final a=List.generate(n,(_)=>List<double>.filled(n,0)),rhs=[...res.c];
   final gradient=[for(var i=0;i<f.length;i++)1.852*resistance[i]*math.pow(math.max(0.001,f[i].abs()),0.852)];
   // The small derivative floor regularizes zero-flow links only during
   // iteration. Accepted solutions must satisfy the unmodified equations.
   for(var i=1;i<count;i++){
    final bar=(h[i]-nodes[i-1].elevation)*0.0981;
    if(bar>0)a[i-1][i-1]+=nodes[i-1].k*0.0981/(2*math.sqrt(math.max(bar,1e-8)));
   }
   for(var i=0;i<links.length;i++){
    final p=links[i],w=1/gradient[i];
    if(p.from>0){a[p.from-1][p.from-1]+=w;rhs[p.from-1]-=res.e[i]*w;}
    if(p.to>0){a[p.to-1][p.to-1]+=w;rhs[p.to-1]+=res.e[i]*w;}
    if(p.from>0&&p.to>0){a[p.from-1][p.to-1]-=w;a[p.to-1][p.from-1]-=w;}
   }
   // Partial-pivot elimination on the reduced nodal system.
   for(var i=0;i<n;i++){
    var pivot=i;
    for(var j=i+1;j<n;j++){if(a[j][i].abs()>a[pivot][i].abs())pivot=j;}
    if(!a[pivot][i].isFinite||a[pivot][i].abs()<1e-20)throw ArgumentError('Hydraulic matrix is singular or outside supported range.');
    final row=a[i];a[i]=a[pivot];a[pivot]=row;final value=rhs[i];rhs[i]=rhs[pivot];rhs[pivot]=value;
    for(var j=i+1;j<n;j++){final t=a[j][i]/a[i][i];for(var k=i;k<n;k++){a[j][k]-=t*a[i][k];}rhs[j]-=t*rhs[i];}
   }
   final dh=List<double>.filled(count,0);
   for(var i=n-1;i>=0;i--){var v=rhs[i];for(var j=i+1;j<n;j++){v-=a[i][j]*dh[j+1];}dh[i+1]=v/a[i][i];}
   final df=[for(var i=0;i<links.length;i++)(res.e[i]+dh[links[i].from]-dh[links[i].to])/gradient[i]];
   var accepted=false;
   for(var t=1.0;t>=1/1048576;t/=2){
    final nextH=[for(var i=0;i<count;i++)h[i]+t*dh[i]],nextF=[for(var i=0;i<f.length;i++)f[i]+t*df[i]];
    final next=residual(nextH,nextF);
    if(next.merit.isFinite&&next.merit<res.merit){h=nextH;f=nextF;res=next;accepted=true;break;}
   }
   if(!accepted)break;
  }
  if(!converged())throw ArgumentError('Hydraulic solver did not converge to both continuity and energy tolerances. No result is accepted.');
  final err=res.maxC;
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
   final p=links[i],flow=f[i];
   if(p.from==0)supply+=flow;if(p.to==0)supply-=flow;
   final v=flow.abs()/60000/(math.pi*math.pow(p.boreMm/1000,2)/4);
   if(!v.isFinite||v>maxVelocity)velocityPass=false;
   pipes.add({'from':p.from,'to':p.to,'flowLpm':flow,'velocityMps':v,'boreMm':p.boreMm,'equivalentLengthM':p.equivalentLength});
  }
  if((supply-total).abs()>count*0.0001+0.001)throw ArgumentError('Network mass balance failed.');
  return {'nodes':rows,'pipes':pipes,'sprinklerFlowLpm':total,'inletBar':inletBar,'pressurePass':pass,'velocityPass':velocityPass,'maxContinuityResidualLpm':err,'maxEnergyResidualM':res.maxE};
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
