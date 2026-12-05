import 'dart:io';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import '../models/backup.dart';
import '../services/storage_service.dart';

class BackupScreen extends StatefulWidget{
 const BackupScreen({super.key});
 @override
 State<BackupScreen> createState()=>_BackupScreenState();
}
class _BackupScreenState extends State<BackupScreen>{
 bool _busy=false;
 String _status='';
 Future<void> _export() async{
  setState((){_busy=true;_status='';});
  try{
   final data=await StorageService.instance.exportBackup();
   final dir=await getTemporaryDirectory();
   final file=File('${dir.path}/MEP_Backup_${DateTime.now().millisecondsSinceEpoch}.json');
   await file.writeAsString(data,flush:true);
   await Share.shareXFiles([XFile(file.path)],text:'MEP ToolBox local backup');
   if(mounted)setState(()=>_status='Backup prepared. Keep a copy in a location you control.');
  }catch(e){if(mounted)setState(()=>_status='Backup export failed.');}
  finally{if(mounted)setState(()=>_busy=false);}
 }
 Future<void> _restore() async{
  setState((){_busy=true;_status='';});
  try{
   final result=await FilePicker.platform.pickFiles(type:FileType.custom,allowedExtensions:['json'],withData:false);
   if(result==null)return;
   final picked=result.files.single;
   if(picked.size>10000000||picked.path==null)throw const FormatException('Unsupported file.');
   final file=File(picked.path!);
   if(await file.length()>10000000)throw const FormatException('Backup too large.');
   final data=BackupData.parse(utf8.decode(await file.readAsBytes()));
   if(!mounted)return;
   final yes=await showDialog<bool>(context:context,builder:(ctx)=>AlertDialog(
    title:const Text('Import backup as copies?'),
    content:Text('${data.projects.length} projects, ${data.calculations.length} calculations, ${data.estimates.length} estimates ${data.prices.length} saved rates and ${data.equipment.length} equipment records. Existing records are kept. Importing again creates more copies.'),
    actions:[TextButton(onPressed:()=>Navigator.pop(ctx,false),child:const Text('Cancel')),
    FilledButton(onPressed:()=>Navigator.pop(ctx,true),child:const Text('Restore'))]));
   if(yes!=true)return;
   await StorageService.instance.restoreBackup(data);
   if(mounted)setState(()=>_status='Backup restored as independent copies. Open Projects to review.');
  }catch(e){if(mounted)setState(()=>_status='Restore failed. Check the backup file; existing data was not overwritten.');}
  finally{if(mounted)setState(()=>_busy=false);}
 }
 @override
 Widget build(BuildContext context)=>Scaffold(appBar:AppBar(title:const Text('Backup & restore')),
  body:ListView(padding:const EdgeInsets.all(16),children:[
   const Text('Backups include projects, calculations, estimates, price library and equipment library. They are plain JSON, not encrypted. Store them privately; company profile preferences are not included.'),
   const SizedBox(height:16),
   FilledButton.icon(onPressed:_busy?null:_export,icon:const Icon(Icons.upload_file),label:const Text('Share backup file')),
   const SizedBox(height:12),
   OutlinedButton.icon(onPressed:_busy?null:_restore,icon:const Icon(Icons.restore),label:const Text('Restore from JSON file')),
   if(_busy)const Padding(padding:EdgeInsets.all(16),child:LinearProgressIndicator()),
   if(_status.isNotEmpty)Padding(padding:const EdgeInsets.all(12),child:Text(_status)),
  ]));
}
