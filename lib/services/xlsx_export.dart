import 'dart:convert';
import 'dart:typed_data';
import 'package:archive/archive.dart';

/// Minimal native OOXML workbook. User text is stored as inline strings, never
/// interpreted as a formula. Numeric amounts are exported as numeric snapshots.
class XlsxExport {
 static String _xml(String value) => value
   .replaceAll(RegExp(r'[\x00-\x08\x0B\x0C\x0E-\x1F\uFFFE\uFFFF]'),'')
   .replaceAll('&','&amp;').replaceAll('<','&lt;').replaceAll('>','&gt;')
   .replaceAll('"','&quot;').replaceAll("'",'&apos;');
 static String _column(int i) {
   var n=i+1, result='';
   while(n>0){n--;result=String.fromCharCode(65+n%26)+result;n~/=26;}
   return result;
 }
 static Uint8List build(List<List<dynamic>> rows,{int headerRow=5}) {
   if(rows.length>1048576 || rows.any((r)=>r.length>16384))throw ArgumentError('Workbook exceeds Excel limits.');
   final sheet=StringBuffer('<?xml version="1.0" encoding="UTF-8" standalone="yes"?><worksheet xmlns="http://schemas.openxmlformats.org/spreadsheetml/2006/main"><cols><col min="1" max="1" width="48" customWidth="1"/><col min="2" max="6" width="17" customWidth="1"/><col min="7" max="7" width="50" customWidth="1"/></cols><sheetData>');
   for(var i=0;i<rows.length;i++){
     sheet.write('<row r="${i+1}">');
     for(var j=0;j<rows[i].length;j++){
       final value=rows[i][j];
       if(value==null)continue;
       final ref='${_column(j)}${i+1}';
       if(value is num && value.isFinite){
         sheet.write('<c r="$ref" s="2"><v>$value</v></c>');
       }else{
         final text=_xml(value.toString());
         sheet.write('<c r="$ref" s="${i+1==headerRow?1:0}" t="inlineStr"><is><t xml:space="preserve">$text</t></is></c>');
       }
     }
     sheet.write('</row>');
   }
   sheet.write('</sheetData></worksheet>');
   final parts=<String,String>{
     '[Content_Types].xml':'<?xml version="1.0" encoding="UTF-8"?><Types xmlns="http://schemas.openxmlformats.org/package/2006/content-types"><Default Extension="rels" ContentType="application/vnd.openxmlformats-package.relationships+xml"/><Default Extension="xml" ContentType="application/xml"/><Override PartName="/xl/workbook.xml" ContentType="application/vnd.openxmlformats-officedocument.spreadsheetml.sheet.main+xml"/><Override PartName="/xl/worksheets/sheet1.xml" ContentType="application/vnd.openxmlformats-officedocument.spreadsheetml.worksheet+xml"/><Override PartName="/xl/styles.xml" ContentType="application/vnd.openxmlformats-officedocument.spreadsheetml.styles+xml"/></Types>',
     '_rels/.rels':'<?xml version="1.0" encoding="UTF-8"?><Relationships xmlns="http://schemas.openxmlformats.org/package/2006/relationships"><Relationship Id="rId1" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/officeDocument" Target="xl/workbook.xml"/></Relationships>',
     'xl/workbook.xml':'<?xml version="1.0" encoding="UTF-8"?><workbook xmlns="http://schemas.openxmlformats.org/spreadsheetml/2006/main" xmlns:r="http://schemas.openxmlformats.org/officeDocument/2006/relationships"><sheets><sheet name="BOQ" sheetId="1" r:id="rId1"/></sheets></workbook>',
     'xl/_rels/workbook.xml.rels':'<?xml version="1.0" encoding="UTF-8"?><Relationships xmlns="http://schemas.openxmlformats.org/package/2006/relationships"><Relationship Id="rId1" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/worksheet" Target="worksheets/sheet1.xml"/><Relationship Id="rId2" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/styles" Target="styles.xml"/></Relationships>',
     'xl/styles.xml':'<?xml version="1.0" encoding="UTF-8"?><styleSheet xmlns="http://schemas.openxmlformats.org/spreadsheetml/2006/main"><fonts count="2"><font><sz val="11"/><name val="Calibri"/></font><font><b/><color rgb="FFFFFFFF"/><sz val="11"/><name val="Calibri"/></font></fonts><fills count="3"><fill><patternFill patternType="none"/></fill><fill><patternFill patternType="gray125"/></fill><fill><patternFill patternType="solid"><fgColor rgb="FF153C66"/><bgColor indexed="64"/></patternFill></fill></fills><borders count="1"><border><left/><right/><top/><bottom/><diagonal/></border></borders><cellStyleXfs count="1"><xf numFmtId="0" fontId="0" fillId="0" borderId="0"/></cellStyleXfs><cellXfs count="3"><xf numFmtId="0" fontId="0" fillId="0" borderId="0" xfId="0"/><xf numFmtId="0" fontId="1" fillId="2" borderId="0" xfId="0" applyFont="1" applyFill="1"/><xf numFmtId="4" fontId="0" fillId="0" borderId="0" xfId="0" applyNumberFormat="1"/></cellXfs><cellStyles count="1"><cellStyle name="Normal" xfId="0" builtinId="0"/></cellStyles></styleSheet>',
     'xl/worksheets/sheet1.xml':sheet.toString(),
   };
   final archive=Archive();
   for(final p in parts.entries){
     final bytes=utf8.encode(p.value);
     archive.addFile(ArchiveFile(p.key,bytes.length,bytes));
   }
   final encoded=ZipEncoder().encode(archive);
   if(encoded==null)throw StateError('Could not encode workbook.');
   return Uint8List.fromList(encoded);
 }
}
