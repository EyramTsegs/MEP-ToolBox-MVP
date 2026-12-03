import 'package:flutter/material.dart';
import '../services/storage_service.dart';

class CompanyScreen extends StatefulWidget{
 const CompanyScreen({super.key});
 @override
 State<CompanyScreen> createState()=>_CompanyScreenState();
}
class _CompanyScreenState extends State<CompanyScreen>{
 final _fields={for(final key in ['company','preparedBy','phone','email'])key:TextEditingController()};
 bool _busy=true;
 String _status='';
 @override
 void initState(){super.initState();_load();}
 Future<void> _load()async{
  try{final data=await StorageService.instance.getCompany();if(!mounted)return;
   for(final e in _fields.entries){e.value.text=data[e.key]??'';}
  }catch(e){if(mounted)_status='Unable to load profile.';}
  finally{if(mounted)setState(()=>_busy=false);}
 }
 Future<void> _save()async{
  setState(()=>_busy=true);
  try{await StorageService.instance.saveCompany({for(final e in _fields.entries)e.key:e.value.text.trim()});
   if(mounted)_status='Profile saved on this device.';
  }catch(e){if(mounted)_status='Unable to save profile.';}
  finally{if(mounted)setState(()=>_busy=false);}
 }
 @override
 void dispose(){for(final c in _fields.values){c.dispose();}super.dispose();}
 @override
 Widget build(BuildContext context)=>Scaffold(appBar:AppBar(title:const Text('Company profile')),
  body:ListView(padding:const EdgeInsets.all(16),children:[
   const Text('Used as defaults for new BOQ estimates and calculation reports. Existing estimates retain their saved details.'),
   const SizedBox(height:12),
   for(final e in _fields.entries)Padding(padding:const EdgeInsets.only(bottom:12),child:TextField(
    enabled:!_busy,controller:e.value,decoration:InputDecoration(labelText:const {'company':'Company name','preparedBy':'Engineer / prepared by','phone':'Phone','email':'Email'}[e.key]))),
   FilledButton(onPressed:_busy?null:_save,child:const Text('Save profile')),
   if(_status.isNotEmpty)Text(_status),
  ]));
}
