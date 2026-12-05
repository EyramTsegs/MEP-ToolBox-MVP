import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mep_toolbox/widgets/form_dialog.dart';

void main(){
 for(final action in ['Save','Cancel']){
  testWidgets('focused project form survives dialog dismissal ($action)',(tester) async {
   bool finished=false;
   String? result;
   await tester.pumpWidget(MaterialApp(home:Scaffold(body:Builder(builder:(context)=>
    TextButton(child:const Text('Open project'),onPressed:() async {
     final controller=TextEditingController();
     try{
      result=await showFormDialog<String>(context:context,builder:(ctx)=>AlertDialog(
       title:const Text('Project form'),
       content:TextField(controller:controller),
       actions:[
        TextButton(onPressed:()=>Navigator.pop(ctx),child:const Text('Cancel')),
        TextButton(onPressed:()=>Navigator.pop(ctx,controller.text),child:const Text('Save')),
       ]));
     }finally{controller.dispose();finished=true;}
    })))));
   await tester.tap(find.text('Open project'));
   await tester.pumpAndSettle();
   await tester.enterText(find.byType(TextField),'Test project');
   await tester.tap(find.text(action));
   await tester.pump();
   expect(finished,isFalse);
   await tester.pumpAndSettle();
   expect(finished,isTrue);
   expect(result,action=='Save'?'Test project':null);
   expect(tester.takeException(),isNull);
  });
 }
}
