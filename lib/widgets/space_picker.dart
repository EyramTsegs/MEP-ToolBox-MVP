import 'package:flutter/material.dart';
import '../utils/space_catalog.dart';

class SpacePicker extends StatefulWidget {
 final void Function(String category,String room) onChanged;
 const SpacePicker({super.key,required this.onChanged});
 @override
 State<SpacePicker> createState()=>_SpacePickerState();
}
class _SpacePickerState extends State<SpacePicker>{
 String category='Residential', room='', custom='';
 void emit()=>widget.onChanged(category,room=='Custom room'?custom:room);
 @override
 Widget build(BuildContext context)=>Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[
  DropdownButton<String>(isExpanded:true,value:category,
   items:[for(final c in spaceCatalog.keys) DropdownMenuItem(value:c,child:Text(c))],
   onChanged:(v){if(v==null)return;setState((){category=v;room='';custom='';});emit();}),
  DropdownButton<String>(isExpanded:true,value:room,
   items:[const DropdownMenuItem(value:'',child:Text('Select room / space (optional)')),
    for(final r in spaceCatalog[category]!) DropdownMenuItem(value:r,child:Text(r)),
    const DropdownMenuItem(value:'Custom room',child:Text('Custom room / space'))],
   onChanged:(v){if(v==null)return;setState((){room=v;custom='';});emit();}),
  if(room=='Custom room') TextField(decoration:const InputDecoration(labelText:'Custom room name'),onChanged:(v){custom=v;emit();}),
  const SizedBox(height:12),
 ]);
}
