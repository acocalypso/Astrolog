import 'dart:convert';
import 'dart:io';
import 'dart:math';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:sqflite/sqflite.dart';
import 'model.dart';
String newId()=> DateTime.now().microsecondsSinceEpoch.toString()+'_'+Random.secure().nextInt(1<<31).toString();
bool isPhoto(String name)=>RegExp(r'\.(jpe?g|png)$',caseSensitive:false).hasMatch(name);
class Store {
 late final Database db;
 late final Directory media;
 Future<void> open() async {
 final root=await getApplicationSupportDirectory();
 media=Directory(p.join(root.path,'media'));await media.create(recursive:true);
 db=await openDatabase(p.join(root.path,'astrolog.db'),version:1,onCreate:(db,v)=>db.execute('CREATE TABLE entries (id TEXT PRIMARY KEY, updated TEXT NOT NULL, data TEXT NOT NULL)'));
 }
 Future<List<Entry>> all() async => (await db.query('entries',orderBy:'updated DESC')).map((r)=>Entry.fromJson(jsonDecode(r['data'] as String) as Map<String,dynamic>)).toList();
 File file(String name)=>File(p.join(media.path,p.basename(name)));
 Future<String> importFile(String source,String filename) async {
 final ext=p.extension(filename).toLowerCase();
 if(!['.jpg','.jpeg','.png','.fits','.fit','.fts'].contains(ext))throw const FormatException('Unsupported format');
 final f=File(source);final len=await f.length();if(len==0||len>200*1024*1024)throw const FormatException('File must be 1 byte–200 MiB');
 final reader=await f.open();late List<int> h;try{h=await reader.read(16);}finally{await reader.close();}
 final jpg=h.length>=3&&h[0]==255&&h[1]==216&&h[2]==255;
 final png=h.length>=8&&h.sublist(0,8).join(',')=='137,80,78,71,13,10,26,10';
 final fits=h.length>=9&&String.fromCharCodes(h.take(9))=='SIMPLE  =';
 if(!((['.jpg','.jpeg'].contains(ext)&&jpg)||(ext=='.png'&&png)||(['.fits','.fit','.fts'].contains(ext)&&fits)))throw const FormatException('Invalid file signature');
 final name=newId()+ext;await f.copy(file(name).path);return name;
 }
 Future<void> save(Entry e) async {await db.insert('entries',{'id':e.id,'updated':e.updated,'data':jsonEncode(e.toJson())},conflictAlgorithm:ConflictAlgorithm.replace);}
 Future<void> remove(Entry e) async {await db.delete('entries',where:'id = ?',whereArgs:[e.id]);await cleanup(e.files);}
 Future<void> cleanup(Iterable<String> names) async {final referenced=(await all()).expand((e)=>e.files).toSet();for(final name in names.toSet()){if(!referenced.contains(name)){final f=file(name);if(await f.exists())await f.delete();}}}
}
