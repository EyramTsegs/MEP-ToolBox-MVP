import 'dart:convert';
import 'package:archive/archive.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mep_toolbox/services/xlsx_export.dart';
void main(){
 test('XLSX includes OOXML parts and typed numeric cells',(){
   final bytes=XlsxExport.build([['Description','Amount'],['Cable 2.5 mm²',12.5],['=1+1',4]],headerRow:1);
   final zip=ZipDecoder().decodeBytes(bytes);
   expect(zip.files.map((f)=>f.name),containsAll(['[Content_Types].xml','_rels/.rels','xl/workbook.xml','xl/worksheets/sheet1.xml','xl/styles.xml']));
   final sheet=utf8.decode(zip.files.firstWhere((f)=>f.name=='xl/worksheets/sheet1.xml').content as List<int>);
   expect(sheet,contains('Cable 2.5 mm²'));
   expect(sheet,contains('<v>12.5</v>'));
   expect(sheet,contains('=1+1'));
   expect(sheet, isNot(contains('<f>')));
 });
 test('escapes XML markup in descriptions',(){
   final bytes=XlsxExport.build([['A & <B>']]);
   final zip=ZipDecoder().decodeBytes(bytes);
   final sheet=utf8.decode(zip.files.firstWhere((f)=>f.name=='xl/worksheets/sheet1.xml').content as List<int>);
   expect(sheet,contains('A &amp; &lt;B&gt;'));
 });
}
