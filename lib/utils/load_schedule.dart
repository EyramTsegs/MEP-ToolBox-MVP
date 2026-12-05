/// Editable planning examples, not equipment nameplate values.
/// Honda Generator Wattage Estimation Guide and Champion Generator Wattage Chart.
const applianceSource='https://www.championpowerequipment.com/generator-wattage-chart/';
const applianceSource2='https://powerequipment.honda.com/generators/generator-wattage-estimation-guide';
const applianceWatts=<String,double>{
 'LED lamp':15,'LED downlight':0,'LED panel':0,'LED strip':0,'Socket outlet allowance':0,'Electric oven':0,'Electric hob':0,'Electric kettle':0,'Extractor fan':0,'Split AC electrical input':0,'Electric shower':0,'EV charger input':0,'Lift / elevator input':0,'Water pump electrical input':0,'Fire pump electrical input':0,'Server / IT equipment':0,'Outdoor lighting':0,'Security system':0,'Ceiling fan':75,'Television':190,'Router / modem':20,
 'Laptop charger':100,'Desktop computer':800,'Monitor':30,'Printer':600,
 'Refrigerator':400,'Freezer':500,'Microwave input':1500,'Electric range (one burner)':2400,
 'Coffee maker':600,'Washing machine':1200,'Dishwasher':2400,'Water heater':4500,
 'Window AC (10,000 BTU/h example)':1500,'Central AC (2 TR example)':2500,
 'Well pump (1 HP example)':2000,'Portable heater':1500,'Custom equipment':0,
};
class LoadItem{
 final int id;
 final String kind,name,quantity,watts,simultaneous,circuit,powerFactor,startingKva,connection,sourceRef;
 final bool backup;
 const LoadItem({required this.id,this.kind='Custom equipment',this.name='',this.quantity='1',this.watts='',this.simultaneous='100',this.backup=true,this.circuit='',this.powerFactor='1',this.startingKva='0',this.connection='230V',this.sourceRef=''});
 LoadItem copy({String? kind,String? name,String? quantity,String? watts,String? simultaneous,bool? backup,String? circuit,String? powerFactor,String? startingKva,String? connection,String? sourceRef})=>LoadItem(id:id,kind:kind??this.kind,name:name??this.name,quantity:quantity??this.quantity,watts:watts??this.watts,simultaneous:simultaneous??this.simultaneous,backup:backup??this.backup,circuit:circuit??this.circuit,powerFactor:powerFactor??this.powerFactor,startingKva:startingKva??this.startingKva,connection:connection??this.connection,sourceRef:sourceRef??this.sourceRef);
 double get connectedW{
  final q=int.tryParse(quantity),w=double.tryParse(watts);
  if(q==null||q<=0||w==null||!w.isFinite||w<=0||(kind=='Custom equipment'&&name.trim().isEmpty))throw ArgumentError('Enter a name, positive whole quantity and equipment input wattage.');
  return q*w;
 }
 double get demandW{
  final p=double.tryParse(simultaneous);
  if(p==null||!p.isFinite||p<0||p>100)throw ArgumentError('Simultaneous demand must be 0–100%.');
  final v=connectedW*p/100;
  if(!v.isFinite)throw ArgumentError('Load out of supported range.');
  return v;
 }
 Map<String,dynamic> toJson(){final connected=connectedW,demand=demandW;return {'equipment':kind=='Custom equipment'?name:kind,'quantity':int.parse(quantity),'inputW':double.parse(watts),'simultaneousPercent':double.parse(simultaneous),'backup':backup,'connectedW':connected,'demandW':demand};}
}
class LoadRoom{
 final int id;
 final String name,building,floor;
 final List<LoadItem> items;
 const LoadRoom(this.id,{this.name='',this.building='',this.floor='',this.items=const []});
 LoadRoom copy({String? name,String? building,String? floor,List<LoadItem>? items})=>LoadRoom(id,name:name??this.name,building:building??this.building,floor:floor??this.floor,items:items??this.items);
 double demandKw({bool backupOnly=false}){
  if(name.trim().isEmpty||items.isEmpty)throw ArgumentError('Name each room or load group and add equipment.');
  return items.where((i)=>!backupOnly||i.backup).fold<double>(0,(s,i)=>s+i.demandW)/1000;
 }
 Map<String,dynamic> toJson()=>{'room':name,'items':items.map((i)=>i.toJson()).toList(),'connectedKw':items.fold<double>(0,(s,i)=>s+i.connectedW)/1000,'demandKw':demandKw(),'backupKw':demandKw(backupOnly:true)};
}
Map<String,dynamic> scheduleTotals(List<LoadRoom> rooms,{bool backupOnly=false}){
 if(rooms.isEmpty)throw ArgumentError('Add at least one room or equipment group.');
 // Validate every row, including loads excluded from backup, before saving.
 final details=rooms.map((r)=>r.toJson()).toList();
 final kw=rooms.fold<double>(0,(s,r)=>s+r.demandKw(backupOnly:backupOnly));
 if(!kw.isFinite||kw<=0)throw ArgumentError('The selected demand must be positive.');
 return {'rooms':details,'totalKw':kw,'connectedKw':details.fold<double>(0,(s,r)=>s+(r['connectedKw'] as double))};
}
