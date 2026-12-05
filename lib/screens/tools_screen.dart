import 'package:flutter/material.dart';
import 'tool_catalog.dart';

class ToolsScreen extends StatefulWidget {
 final String? initialCategory;
 const ToolsScreen({super.key,this.initialCategory});
 @override
 State<ToolsScreen> createState()=>_ToolsScreenState();
}
class _ToolsScreenState extends State<ToolsScreen>{
 String _category='All',_query='';
 @override
 void initState(){super.initState();_category=widget.initialCategory??'All';}
 @override
 Widget build(BuildContext context){
  final matches=toolCatalog.where((t)=>(_category=='All'||t.category==_category)&&
    ('${t.title} ${t.subtitle} ${t.category}').toLowerCase().contains(_query.toLowerCase())).toList();
  return Scaffold(appBar:AppBar(title:const Text('Engineering tools')),
    body:SafeArea(child:Column(children:[
      Padding(padding:const EdgeInsets.fromLTRB(16,16,16,12),child:TextField(
        decoration:const InputDecoration(labelText:'Search tools',prefixIcon:Icon(Icons.search)),
        onChanged:(v)=>setState(()=>_query=v.trim()))),
      SingleChildScrollView(scrollDirection:Axis.horizontal,padding:const EdgeInsets.symmetric(horizontal:16),
        child:Row(children:[for(final c in ['All',...categories.keys])Padding(
          padding:const EdgeInsets.only(right:8),child:ChoiceChip(label:Text(c),selected:_category==c,
          onSelected:(_)=>setState(()=>_category=c)))])),
      Expanded(child:matches.isEmpty?const Center(child:Text('No matching tools.')):
        ListView.separated(padding:const EdgeInsets.all(16),itemCount:matches.length,
          separatorBuilder:(_,__)=>const SizedBox(height:12),itemBuilder:(context,i){
            final t=matches[i];return Card(child:ListTile(
              leading:CircleAvatar(child:Icon(t.icon)),title:Text(t.title),
              subtitle:Text('${t.category} · ${t.subtitle}'),trailing:const Icon(Icons.chevron_right),
              onTap:()=>Navigator.push(context,MaterialPageRoute(builder:t.builder))));
          })),
    ])));
 }
}
