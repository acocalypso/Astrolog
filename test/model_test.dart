import 'package:flutter_test/flutter_test.dart';
import 'package:astrolog/model.dart';
void main(){
 test('net integration uses accepted frames',(){
 final e=Entry('1','',{'status':'Abgeschlossen|Completed','exposure':'30','used':'304','captured':'320','date':'2026-11-05','catalog':'M31'},[]);
 expect(e.seconds,9120);expect(Stats([e]).hours,closeTo(2.533333,0.00001));expect(Stats([e]).useRate,0.95);
 });
 test('drafts excluded; video does not inflate exposure',(){
 final a=Entry('1','',{'status':'Entwurf|Draft','exposure':'30','used':'100'},[]);
 final b=Entry('2','',{'status':'Abgeschlossen|Completed','mode':'Video','exposure':'1','used':'100'},[]);
 expect(Stats([a,b]).hours,0);expect(Stats([a,b]).unknown,1);
 });
 test('manual override requires reason and supports comma decimals',(){
 final e=Entry('1','',{'manualMinutes':'2,5','manualReason':'Mosaic panels'},[]);
 expect(e.seconds,150);expect(numVal('NaN'),isNull);expect(numVal('Infinity'),isNull);
 });
 test('serialization',(){
 final e=Entry('1','now',{'target':'M42'},['a.png'],favorite:true);
 final x=Entry.fromJson(e.toJson());expect(x.title,'M42');expect(x.favorite,isTrue);expect(x.files,['a.png']);
 });
}
