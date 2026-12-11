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
    Container(padding:const EdgeInsets.all(16),decoration:BoxDecoration(
      color:Theme.of(context).colorScheme.surfaceContainerHighest,
      borderRadius:BorderRadius.circular(12)),child:const Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
       Text('MEP ToolBox',style:TextStyle(color:AppColors.darkGrey,fontSize:26,fontWeight:FontWeight.bold)),
       SizedBox(height:8),Text('Offline engineering calculations and project estimates',style:TextStyle(color:AppColors.midGrey)),
       SizedBox(height:12),Text('No account required',style:TextStyle(color:AppColors.darkGrey)),
      ])),
    const SizedBox(height:16),
    Card(child:ListTile(leading:const Icon(Icons.folder_open),title:const Text('Saved projects'),
      subtitle:const Text('Open calculations and project records'),trailing:const Icon(Icons.chevron_right),
      onTap:()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>const ProjectsScreen())))),
    const SizedBox(height:24),Text('Engineering disciplines',style:Theme.of(context).textTheme.titleLarge),
    const SizedBox(height:12),
    LayoutBuilder(builder:(context, constraints){
      final columns=constraints.maxWidth>=720?4:constraints.maxWidth>=300?2:1;
      final width=(constraints.maxWidth-(columns-1)*12)/columns;
      return Wrap(spacing:12,runSpacing:12,children:[
        for(final c in categories.entries)
          SizedBox(width:width,child:Card(margin:EdgeInsets.zero,clipBehavior:Clip.antiAlias,
            child:InkWell(onTap:()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>ToolsScreen(initialCategory:c.key))),
              child:Padding(padding:const EdgeInsets.all(16),child:Column(
                crossAxisAlignment:CrossAxisAlignment.start,spacing:8,children:[
                  CircleAvatar(backgroundColor:AppColors.tileIconBg,foregroundColor:AppColors.primaryBlue,child:Icon(c.value)),
                  Text(c.key,style:Theme.of(context).textTheme.titleMedium),
                  Text('${toolCatalog.where((t)=>t.category==c.key).length} tools'),
                ]))))),
      ]);
    }),
    const SizedBox(height:24),const Text('Preliminary estimates only. Verify final engineering designs and applicable requirements.'),
   ])));
 }
}
