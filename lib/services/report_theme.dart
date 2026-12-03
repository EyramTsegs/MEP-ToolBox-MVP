import 'package:flutter/services.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

class ReportTheme {
 static Future<pw.ThemeData> load() async {
   final normal=pw.Font.ttf(await rootBundle.load('assets/fonts/NotoSans-Regular.ttf'));
   final bold=pw.Font.ttf(await rootBundle.load('assets/fonts/NotoSans-Bold.ttf'));
   return pw.ThemeData.withFont(base:normal,bold:bold);
 }
 static String text(String s)=>s.replaceAll(RegExp(r'[\x00-\x08\x0B\x0C\x0E-\x1F]'),'');
 static pw.Widget header(String company,String title) => pw.Container(
   width:double.infinity,padding:const pw.EdgeInsets.all(12),
   decoration:const pw.BoxDecoration(color:PdfColors.blue900),
   child:pw.Column(crossAxisAlignment:pw.CrossAxisAlignment.start,children:[
     pw.Text(text(company),style:pw.TextStyle(color:PdfColors.white,fontSize:19,fontWeight:pw.FontWeight.bold)),
     pw.SizedBox(height:4),pw.Text(title,style:const pw.TextStyle(color:PdfColors.white,fontSize:11)),
   ]));
}
