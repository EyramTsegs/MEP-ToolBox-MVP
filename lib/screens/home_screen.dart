import 'package:flutter/material.dart';
import '../theme.dart';
import 'tool_catalog.dart';
import 'tools_screen.dart';
import 'projects_screen.dart';

class HomeScreen extends StatelessWidget {
 const HomeScreen({super.key});
 @override
 Widget build(BuildContext context){
  return Scaffold(appBar:AppBar(title:const Text('Ikanos MEP ToolBox')),
   body:SafeArea(child:ListView(padding:const EdgeInsets.all(16),children:[
    Container(padding:const EdgeInsets.all(20),decoration:BoxDecoration(
      gradient:const LinearGradient(colors:[AppColors.deepBlue,AppColors.primaryBlue]),
      borderRadius:BorderRadius.circular(16)),child:const Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
       Text('MEP ToolBox',style:TextStyle(color:Colors.white,fontSize:26,fontWeight:FontWeight.bold)),
       SizedBox(height:8),Text('Offline engineering calculations and project estimates',style:TextStyle(color:Colors.white70)),
       SizedBox(height:12),Text('No account required',style:TextStyle(color:Colors.white)),
      ])),
    const SizedBox(height:16),
    Card(child:ListTile(leading:const Icon(Icons.folder_open),title:const Text('Saved projects'),
      subtitle:const Text('Open calculations and project records'),trailing:const Icon(Icons.chevron_right),
      onTap:()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>const ProjectsScreen())))),
    const SizedBox(height:20),Text('Engineering disciplines',style:Theme.of(context).textTheme.titleLarge),
    const SizedBox(height:12),
    for(final c in categories.entries)...[
      Card(child:ListTile(leading:CircleAvatar(child:Icon(c.value)),title:Text(c.key),
        subtitle:Text('${toolCatalog.where((t)=>t.category==c.key).length} tools'),
        trailing:const Icon(Icons.chevron_right),
        onTap:()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>ToolsScreen(initialCategory:c.key))))),
      const SizedBox(height:8),
    ],
    const SizedBox(height:8),const Text('Preliminary estimates only. Verify final engineering designs and applicable requirements.'),
   ])));
 }
}
