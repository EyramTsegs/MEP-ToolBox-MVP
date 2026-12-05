import 'package:flutter/material.dart';
import '../models/models.dart';
import '../services/storage_service.dart';
import '../utils/project_loads.dart';

class ProjectLoadPicker extends StatefulWidget{
 final ValueChanged<List<CalculationRecord>> onChanged;
 final bool detailedOnly;
 const ProjectLoadPicker({super.key,required this.onChanged,this.detailedOnly=false});
 @override
 State<ProjectLoadPicker> createState()=>_ProjectLoadPickerState();
}
class _ProjectLoadPickerState extends State<ProjectLoadPicker>{
 List<Project> projects=[];
 List<CalculationRecord> records=[];
 String? projectId,error;
 final selected=<String>{};
 bool busy=true;
 @override
 void initState(){super.initState();load();}
 Future<void> load()async{
  try{final p=await StorageService.instance.getProjects();if(mounted)setState(()=>projects=p);}
  catch(_){if(mounted)setState(()=>error='Unable to read project list.');}
  finally{if(mounted)setState(()=>busy=false);}
 }
 Future<void> open(String id)async{
  setState((){projectId=id;records=[];selected.clear();busy=true;error=null;});widget.onChanged([]);
  try{final r=await StorageService.instance.getCalculationsForProject(id);if(mounted&&projectId==id)setState(()=>records=r.where((c)=>widget.detailedOnly?c.type=='Room electrical design':c.type!='Room electrical design'&&projectElectricalKw(c)!=null).toList());}
  catch(_){if(mounted)setState(()=>error='Unable to read project calculations.');}
  finally{if(mounted&&projectId==id)setState(()=>busy=false);}
 }
 @override
 Widget build(BuildContext context)=>Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[
  Text(widget.detailedOnly?'Select one current complete room electrical design. Its backup equipment and phase assignments determine generator duty.':'Select non-overlapping records containing electrical input power. A room electrical total may already include its lights, AC and equipment; do not count them twice. Cooling capacity is not electrical consumption.'),
  DropdownButtonFormField<String>(initialValue:projectId,isExpanded:true,decoration:const InputDecoration(labelText:'Project'),items:[for(final p in projects)DropdownMenuItem(value:p.id,child:Text(p.name))],onChanged:busy?null:(v){if(v!=null)open(v);}),
  if(busy)const LinearProgressIndicator(),
  if(error!=null)Text(error!),
  if(!busy&&projectId!=null&&records.isEmpty)const Text('No saved calculations with usable electrical input power.'),
  for(final r in records)CheckboxListTile(value:selected.contains(r.id),title:Text(r.label.isEmpty?r.type:r.label),subtitle:Text([r.room,widget.detailedOnly?r.createdAt.toLocal().toString():'${projectElectricalKw(r)!.toStringAsFixed(3)} kW'].where((s)=>s.isNotEmpty).join(' • ')),onChanged:(v){setState((){if(v==true){if(widget.detailedOnly)selected.clear();selected.add(r.id);}else{selected.remove(r.id);}});widget.onChanged(records.where((x)=>selected.contains(x.id)).toList());}),
 ]);
}
