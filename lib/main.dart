import 'dart:convert';
import 'dart:math' as math;
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:file_picker/file_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'model.dart';
import 'store.dart';

void main(){WidgetsFlutterBinding.ensureInitialized();runApp(const AstroApp());}
class AstroApp extends StatefulWidget {
 const AstroApp({super.key});
 @override State<AstroApp> createState()=>_AstroAppState();
}
class _AstroAppState extends State<AstroApp>{
 final store=Store();
 SharedPreferences? prefs;
 bool de=true,dark=true,red=false,ready=false;
 Object? failure;
 @override void initState(){super.initState();init();}
 Future<void> init() async {try{prefs=await SharedPreferences.getInstance();await store.open();if(mounted)setState((){de=prefs!.getBool('de')??true;dark=prefs!.getBool('dark')??true;red=prefs!.getBool('red')??false;ready=true;});}catch(e){if(mounted)setState(()=>failure=e);}}
 void settings(bool d,bool n,bool r){setState((){de=d;dark=n;red=r;});prefs?.setBool('de',d);prefs?.setBool('dark',n);prefs?.setBool('red',r);}
 @override Widget build(BuildContext context)=>MaterialApp(
 title:'AstroLog',debugShowCheckedModeBanner:false,locale:Locale(de?'de':'en'),supportedLocales:const [Locale('de'),Locale('en')],localizationsDelegates:GlobalMaterialLocalizations.delegates,
 theme:ThemeData(useMaterial3:true,colorScheme:ColorScheme.fromSeed(seedColor:red?Colors.red:const Color(0xff217f84),brightness:dark||red?Brightness.dark:Brightness.light),inputDecorationTheme:const InputDecorationTheme(border:OutlineInputBorder())),
 home:ready?Home(store:store,de:de,dark:dark,red:red,onSettings:settings):Scaffold(body:Center(child:failure==null?const CircularProgressIndicator():const Text('Storage initialization failed / Speicher konnte nicht geöffnet werden.'))));
}
class Home extends StatefulWidget {
 final Store store;final bool de,dark,red;final void Function(bool,bool,bool) onSettings;
 const Home({super.key,required this.store,required this.de,required this.dark,required this.red,required this.onSettings});
 @override State<Home> createState()=>_HomeState();
}
class _HomeState extends State<Home>{
 List<Entry> entries=[];int tab=0;String query='',device='',project='';bool favorites=false,loading=true;
 bool get de=>widget.de;Store get store=>widget.store;String t(String s)=>tr(s,de);
 @override void initState(){super.initState();refresh();}
 Future<void> refresh()async{try{final e=await store.all();if(mounted)setState((){entries=e;loading=false;});}catch(_){if(mounted){setState(()=>loading=false);msg('Lesefehler|Read failed');}}}
 void msg(String s){ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text(t(s))));}
 Future<void> edit([Entry? e])async{await Navigator.push(context,MaterialPageRoute(builder:(_)=>Editor(store:store,de:de,entry:e)));if(mounted)await refresh();}
 Future<void> toggle(Entry e)async{try{await store.save(Entry(e.id,e.updated,e.data,e.files,favorite:!e.favorite));await refresh();}catch(_){if(mounted)msg('Speichern fehlgeschlagen|Save failed');}}
 Iterable<Entry> get filtered=>entries.where((e)=>(!favorites||e.favorite)&&(device.isEmpty||e.data['device']==device)&&(project.isEmpty||e.data['project']==project)&&(query.isEmpty||e.data.values.any((s)=>s.toLowerCase().contains(query.toLowerCase()))));
 Widget photo(String name,{double? height,double? width})=>Image.file(store.file(name),height:height,width:width,fit:BoxFit.cover,cacheWidth:800,errorBuilder:(_,__,___)=>const Center(child:Icon(Icons.broken_image)));
 void view(String name){Navigator.push(context,MaterialPageRoute(builder:(_)=>Scaffold(appBar:AppBar(title:Text(t('Astrofoto|Astrophoto'))),body:Center(child:InteractiveViewer(maxScale:8,child:Image.file(store.file(name),errorBuilder:(_,__,___)=>const Icon(Icons.broken_image)))))));}
 Widget entryCard(Entry e){
 final imgs=e.files.where(isPhoto);
 return Card(child:ListTile(
 leading:imgs.isEmpty?const CircleAvatar(child:Icon(Icons.nights_stay_outlined)):ClipRRect(borderRadius:BorderRadius.circular(8),child:photo(imgs.first,height:54,width:62)),
 title:Text(e.title.isEmpty?t('Ohne Titel|Untitled'):e.title,maxLines:2,overflow:TextOverflow.ellipsis),
 subtitle:Text([e.data['date']??'',t(e.data['device']??''),e.seconds==null?'':(e.seconds!/60).toStringAsFixed(1)+' min',t(e.data['status']??'')].where((s)=>s.isNotEmpty).join(' · ')),
 trailing:IconButton(tooltip:t('Favorit|Favorite'),icon:Icon(e.favorite?Icons.star:Icons.star_border),onPressed:()=>toggle(e)),onTap:()=>edit(e)));
 }
 Widget heading(String s)=>Padding(padding:const EdgeInsets.only(top:18,bottom:8),child:Text(t(s),style:Theme.of(context).textTheme.titleLarge));
 Widget metric(String label,String value)=>Card(child:Padding(padding:const EdgeInsets.all(14),child:Column(crossAxisAlignment:CrossAxisAlignment.start,mainAxisAlignment:MainAxisAlignment.center,children:[Text(t(label)),const SizedBox(height:5),Text(value,style:Theme.of(context).textTheme.headlineSmall)])));
 Widget bars(Map<String,double> data,{String suffix=''}){if(data.isEmpty)return Text(t('Noch keine Daten|No data yet'));final max=data.values.fold<double>(0,(a,b)=>math.max(a,b));return Column(children:data.entries.map((e)=>Padding(padding:const EdgeInsets.symmetric(vertical:5),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Row(children:[Expanded(child:Text(t(e.key))),Text(e.value.toStringAsFixed(suffix.isEmpty?0:1)+suffix)]),const SizedBox(height:5),LinearProgressIndicator(value:max==0?0:e.value/max,minHeight:7)]))).toList());}
 Widget dashboard(){final s=Stats(entries);return ListView(padding:const EdgeInsets.all(16),children:[
 Text(t('Dein Himmel. Dein Logbuch.|Your sky. Your journal.'),style:Theme.of(context).textTheme.headlineSmall),
 const SizedBox(height:8),Text(t('Statistiken für abgeschlossene Beobachtungen.|Statistics for completed observations.')),
 const SizedBox(height:10),
 GridView.count(crossAxisCount:2,shrinkWrap:true,physics:const NeverScrollableScrollPhysics(),childAspectRatio:1.5,children:[
 metric('Einträge|Entries',entries.length.toString()),metric('Nettointegration|Net integration',s.hours.toStringAsFixed(1)+' h'),metric('Objekte|Targets',s.objects.toString()),metric('Nächte|Nights',s.nights.toString()),metric('Ø Bildqualität|Mean quality',s.rating?.toStringAsFixed(1)??'–'),metric('Frame-Ausbeute|Frame yield',s.useRate==null?'–':(s.useRate!*100).toStringAsFixed(0)+' %')]),
 if(s.unknown>0)Text(s.unknown.toString()+' '+t('Einträge ohne bekannte Integrationszeit|entries without known integration time')),
 heading('Letzte Einträge|Recent entries'),if(entries.isEmpty)Card(child:Padding(padding:const EdgeInsets.all(18),child:Column(children:[const Icon(Icons.auto_awesome,size:38),Text(t('Deine erste Beobachtung wartet.|Your first observation awaits.')),TextButton(onPressed:()=>edit(),child:Text(t('Eintrag erstellen|Create entry')))]))),
 ...entries.take(5).map(entryCard),heading('Integration pro Monat|Integration by month'),bars(s.monthly,suffix:' h'),heading('Teleskope|Telescopes'),bars(s.by('device')),heading('Filter'),bars(s.by('filter')),heading('Objekttypen|Target types'),bars(s.by('type')),heading('Integration je Projekt|Integration by project'),bars(s.by('project',time:true)),const SizedBox(height:80)]);}
 Widget filter(String label,String value,List<String> options,ValueChanged<String> change)=>DropdownButtonFormField<String>(isExpanded:true,value:options.contains(value)?value:'',decoration:InputDecoration(labelText:t(label)),items:['',...options].map((v)=>DropdownMenuItem(value:v,child:Text(v.isEmpty?t('Alle|All'):t(v),overflow:TextOverflow.ellipsis))).toList(),onChanged:(v)=>change(v??''));
 Widget logbook()=>Column(children:[Padding(padding:const EdgeInsets.all(12),child:Column(children:[
 TextFormField(initialValue:query,decoration:InputDecoration(prefixIcon:const Icon(Icons.search),labelText:t('Einträge suchen|Search entries')),onChanged:(s)=>setState(()=>query=s)),const SizedBox(height:10),
 Row(children:[Expanded(child:filter('Teleskop|Telescope',device,devices,(v)=>setState(()=>device=v))),const SizedBox(width:10),Expanded(child:filter('Projekt|Project',project,entries.map((e)=>e.data['project']??'').where((s)=>s.isNotEmpty).toSet().toList()..sort(),(v)=>setState(()=>project=v)))]),
 FilterChip(label:Text(t('Nur Favoriten|Favorites only')),selected:favorites,onSelected:(v)=>setState(()=>favorites=v))])),
 Expanded(child:filtered.isEmpty?Center(child:Text(t('Keine passenden Einträge|No matching entries'))):ListView(padding:const EdgeInsets.fromLTRB(8,0,8,88),children:filtered.map(entryCard).toList()))]);
 Widget gallery(){final images=entries.expand((e)=>e.files.where(isPhoto).map((f)=>(e,f))).toList();return images.isEmpty?Center(child:Text(t('Importiere dein erstes gestacktes Bild.|Import your first stacked image.'))):GridView.builder(padding:const EdgeInsets.fromLTRB(12,12,12,88),gridDelegate:const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount:2,crossAxisSpacing:10,mainAxisSpacing:10,childAspectRatio:.95),itemCount:images.length,itemBuilder:(_,i){final(e,f)=images[i];return Card(clipBehavior:Clip.antiAlias,child:InkWell(onTap:()=>view(f),child:Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[Expanded(child:photo(f)),Padding(padding:const EdgeInsets.all(8),child:Text(e.title,maxLines:1,overflow:TextOverflow.ellipsis))])));});}
 String csvCell(String s){final safe=RegExp(r'^\s*[=+\-@\t\r]').hasMatch(s)?"'$s":s;return '"'+safe.replaceAll('"','""')+'"';}
 Future<void> export(bool csv)async{try{final keys=fields.map((f)=>f.key).toList();final content=csv?[keys.map(csvCell).join(';'),...entries.map((e)=>keys.map((k)=>csvCell(e.data[k]??'')).join(';'))].join('\r\n'):const JsonEncoder.withIndent('  ').convert({'schema':1,'entries':entries.map((e)=>e.toJson()).toList()});final result=await FilePicker.platform.saveFile(fileName:csv?'astrolog.csv':'astrolog.json',bytes:Uint8List.fromList(utf8.encode(content)));if(mounted&&result!=null)msg('Export gespeichert|Export saved');}catch(_){if(mounted)msg('Export fehlgeschlagen|Export failed');}}
 Widget settings()=>ListView(padding:const EdgeInsets.all(16),children:[
 heading('Darstellung|Appearance'),ListTile(title:Text(t('Sprache|Language')),trailing:SegmentedButton<bool>(segments:const [ButtonSegment(value:true,label:Text('DE')),ButtonSegment(value:false,label:Text('EN'))],selected:{de},onSelectionChanged:(v)=>widget.onSettings(v.first,widget.dark,widget.red))),
 SwitchListTile(title:Text(t('Dunkelmodus|Dark mode')),value:widget.dark,onChanged:(v)=>widget.onSettings(de,v,false)),
 SwitchListTile(title:Text(t('Rotlicht-Farbschema|Red light color scheme')),subtitle:Text(t('Reduziert nicht die Displayhelligkeit.|Does not reduce screen brightness.')),value:widget.red,onChanged:(v)=>widget.onSettings(de,widget.dark,v)),
 heading('Daten & Export|Data & export'),
 ListTile(leading:const Icon(Icons.file_download_outlined),title:const Text('JSON'),subtitle:Text(t('Metadaten, keine Bilddateien|Metadata, no image files')),onTap:()=>export(false)),
 ListTile(leading:const Icon(Icons.table_chart_outlined),title:const Text('CSV'),onTap:()=>export(true)),
 heading('Datenschutz|Privacy'),Text(t('Dieses unabhängige Projekt speichert Beobachtungen und importierte Dateien lokal im App-Speicher. Kein Konto, kein Tracking, kein Server. Betriebssystem-Backups können je nach Geräteeinstellung Daten sichern. Exportiere wichtige Bilder separat vor einer Deinstallation.|This independent project stores observations and imported files in app storage. No account, tracking or server. OS backups may include data depending on device settings. Export important images separately before uninstalling.')),
 const SizedBox(height:20),const Text('AstroLog · 0.1.0'),Text(t('Kein offizielles DWARFLAB-Produkt.|Not an official DWARFLAB product.'))]);
 @override Widget build(BuildContext context)=>Scaffold(appBar:AppBar(title:Text(['AstroLog',t('Logbuch|Logbook'),t('Galerie|Gallery'),t('Einstellungen|Settings')][tab])),
 body:loading?const Center(child:CircularProgressIndicator()):[dashboard,logbook,gallery,settings][tab](),
 floatingActionButton:tab<2?FloatingActionButton.extended(onPressed:()=>edit(),icon:const Icon(Icons.add),label:Text(t('Neuer Eintrag|New entry'))):null,
 bottomNavigationBar:NavigationBar(selectedIndex:tab,onDestinationSelected:(i)=>setState(()=>tab=i),destinations:[NavigationDestination(icon:const Icon(Icons.space_dashboard_outlined),label:'Dashboard'),NavigationDestination(icon:const Icon(Icons.book_outlined),label:t('Logbuch|Logbook')),NavigationDestination(icon:const Icon(Icons.photo_library_outlined),label:t('Galerie|Gallery')),NavigationDestination(icon:const Icon(Icons.settings_outlined),label:t('Einstellungen|Settings'))]));
}
class Editor extends StatefulWidget{
 final Store store;final bool de;final Entry? entry;
 const Editor({super.key,required this.store,required this.de,this.entry});
 @override State<Editor> createState()=>_EditorState();
}
class _EditorState extends State<Editor>{
 final form=GlobalKey<FormState>();late Map<String,String> data;late List<String> files;final imported=<String>[];bool busy=false,allowExit=false;
 late final Map<String,TextEditingController> controllers;String t(String s)=>tr(s,widget.de);
 @override void initState(){super.initState();data=Map.of(widget.entry?.data??{'date':DateTime.now().toIso8601String().substring(0,10),'status':'Entwurf|Draft','device':'DWARF 3','mode':'Stack'});files=List.of(widget.entry?.files??[]);controllers={for(final f in fields.where((f)=>f.choices.isEmpty))f.key:TextEditingController(text:data[f.key]??'')};}
 @override void dispose(){for(final c in controllers.values){c.dispose();}super.dispose();}
 void msg(String s){ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text(t(s))));}
 Future<void> pick()async{setState(()=>busy=true);try{final r=await FilePicker.platform.pickFiles(type:FileType.custom,allowedExtensions:['jpg','jpeg','png','fits','fit','fts'],allowMultiple:true);for(final f in r?.files??<PlatformFile>[]){if(f.path==null){if(mounted)msg('Datei nicht zugänglich|File unavailable');continue;}try{final name=await widget.store.importFile(f.path!,f.name);imported.add(name);files.add(name);}catch(_){if(mounted)msg('Datei abgelehnt (Format oder max. 200 MiB)|File rejected (format or max. 200 MiB)');}}}catch(_){if(mounted)msg('Import fehlgeschlagen|Import failed');}finally{if(mounted)setState(()=>busy=false);}}
 Future<void> exportImage(String f)async{setState(()=>busy=true);try{await FilePicker.platform.saveFile(fileName:f,bytes:await widget.store.file(f).readAsBytes());}catch(_){if(mounted)msg('Export fehlgeschlagen|Export failed');}finally{if(mounted)setState(()=>busy=false);}}
 void finish(){if(!mounted)return;setState(()=>allowExit=true);WidgetsBinding.instance.addPostFrameCallback((_){if(mounted)Navigator.pop(context,true);});}
 Future<void> save()async{
 if(!form.currentState!.validate())return;
 for(final f in fields){final error=validate(f,data[f.key]);if(error!=null){msg(t(f.label)+': '+error);return;}}
 if((data['target']??'').trim().isEmpty&&(data['catalog']??'').trim().isEmpty){msg('Bitte Objekt oder Katalognummer eingeben.|Enter a target or catalogue ID.');return;}
 final c=numVal(data['captured']),u=numVal(data['used']);if(c!=null&&u!=null&&u>c){msg('Verwendete Frames dürfen die aufgenommenen nicht überschreiten.|Used frames cannot exceed captured frames.');return;}
 if(numVal(data['manualMinutes'])!=null&&(data['manualReason']??'').trim().isEmpty){msg('Bitte Grund für manuelle Nettozeit angeben.|Provide a reason for manual integration.');return;}
 setState(()=>busy=true);
 try{final e=Entry(widget.entry?.id??newId(),DateTime.now().toUtc().toIso8601String(),Map.of(data),List.of(files),favorite:widget.entry?.favorite??false);await widget.store.save(e);}
 catch(_){if(mounted){setState(()=>busy=false);msg('Speichern fehlgeschlagen|Save failed');}return;}
 try{await widget.store.cleanup([...(widget.entry?.files??[]),...imported]);}catch(_){if(mounted)msg('Gespeichert; Bereinigung fehlgeschlagen|Saved; cleanup failed');}
 finish();
 }
 Future<bool> confirm(String label)async=>await showDialog<bool>(context:context,builder:(ctx)=>AlertDialog(title:Text(t(label)),actions:[TextButton(onPressed:()=>Navigator.pop(ctx,false),child:Text(t('Abbrechen|Cancel'))),FilledButton(onPressed:()=>Navigator.pop(ctx,true),child:Text(t('Bestätigen|Confirm')))]))??false;
 Future<void> cancel()async{if(busy)return;if(await confirm('Ungespeicherte Änderungen verwerfen?|Discard unsaved changes?')){try{await widget.store.cleanup(imported);}catch(_){if(mounted)msg('Bereinigung fehlgeschlagen|Cleanup failed');}finish();}}
 Future<void> delete()async{if(widget.entry!=null&&await confirm('Eintrag dauerhaft löschen?|Permanently delete entry?')){if(mounted)setState(()=>busy=true);try{await widget.store.remove(widget.entry!);await widget.store.cleanup(imported);finish();}catch(_){if(mounted){setState(()=>busy=false);msg('Löschen fehlgeschlagen|Delete failed');}}}}
 String? validate(Field f,String? v){if(v==null||v.trim().isEmpty)return null;
 if(f.key=='date'){final d=DateTime.tryParse(v);if(!RegExp(r'^\d{4}-\d{2}-\d{2}$').hasMatch(v)||d==null||d.toIso8601String().substring(0,10)!=v)return t('Datum: JJJJ-MM-TT|Date: YYYY-MM-DD');}
 if(['start','end'].contains(f.key)&&!RegExp(r'^([01]\d|2[0-3]):[0-5]\d$').hasMatch(v))return t('Zeit: HH:mm|Time: HH:mm');
 if(f.min!=null||f.max!=null){final n=numVal(v);if(n==null||(f.min!=null&&n<f.min!)||(f.max!=null&&n>f.max!)||(f.integer&&n.truncateToDouble()!=n))return t('Ungültiger Wert|Invalid value');}return null;}
 Widget field(Field f){if(f.multi){final selected=(data[f.key]??'').split('\n').toSet();return Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text(t(f.label)),Wrap(spacing:6,children:f.choices.map((s)=>FilterChip(label:Text(t(s)),selected:selected.contains(s),onSelected:busy?null:(v)=>setState((){if(v){selected.add(s);}else{selected.remove(s);}data[f.key]=selected.where((x)=>x.isNotEmpty).join('\n');}))).toList())]);}
 if(f.choices.isNotEmpty)return DropdownButtonFormField<String>(isExpanded:true,value:f.choices.contains(data[f.key])?data[f.key]:null,decoration:InputDecoration(labelText:t(f.label)),items:[const DropdownMenuItem(value:'',child:Text('–')),...f.choices.map((v)=>DropdownMenuItem(value:v,child:Text(t(v),overflow:TextOverflow.ellipsis)))],onChanged:busy?null:(v)=>setState(()=>data[f.key]=v??''));
 return TextFormField(enabled:!busy,controller:controllers[f.key],decoration:InputDecoration(labelText:t(f.label),suffixIcon:f.key=='date'?IconButton(icon:const Icon(Icons.calendar_today),onPressed:busy?null:()async{final parsed=DateTime.tryParse(data['date']??'');final init=parsed!=null&&parsed.year>=1900&&parsed.year<=2200?parsed:DateTime.now();final d=await showDatePicker(context:context,initialDate:init,firstDate:DateTime(1900),lastDate:DateTime(2200,12,31));if(d!=null&&mounted)setState((){data['date']=d.toIso8601String().substring(0,10);controllers['date']!.text=data['date']!;});}):null),maxLines:f.notes?3:1,keyboardType:f.min!=null?TextInputType.numberWithOptions(decimal:!f.integer,signed:f.min!<0):f.notes?TextInputType.multiline:TextInputType.text,validator:(v)=>validate(f,v),onChanged:(v)=>setState(()=>data[f.key]=v));}
 @override Widget build(BuildContext context){
 final temp=Entry('','',data,files);
 return PopScope(canPop:allowExit,onPopInvokedWithResult:(didPop,result){if(!didPop&&!busy)cancel();},child:Scaffold(
 appBar:AppBar(leading:IconButton(icon:const Icon(Icons.close),onPressed:busy?null:cancel),title:Text(t(widget.entry==null?'Neuer Eintrag|New entry':'Eintrag bearbeiten|Edit entry')),actions:[if(widget.entry!=null)IconButton(tooltip:t('Löschen|Delete'),onPressed:busy?null:delete,icon:const Icon(Icons.delete_outline))]),
 body:Form(key:form,child:ListView(padding:const EdgeInsets.all(16),children:[
 Card(child:Padding(padding:const EdgeInsets.all(16),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
 Text(t('Gestackte DWARF-Bilder|Stacked DWARF images'),style:Theme.of(context).textTheme.titleLarge),
 Text(t('JPG / PNG anzeigen, FITS als Original anhängen.|View JPG / PNG, attach original FITS files.')),
 const SizedBox(height:10),
 ...files.map((f)=>Padding(padding:const EdgeInsets.only(bottom:8),child:Column(children:[if(isPhoto(f))ClipRRect(borderRadius:BorderRadius.circular(10),child:Image.file(widget.store.file(f),height:180,width:double.infinity,fit:BoxFit.contain,cacheWidth:1000,errorBuilder:(_,__,___)=>const Icon(Icons.broken_image)))else const Icon(Icons.insert_drive_file,size:42),
 Row(children:[Expanded(child:Text(f,overflow:TextOverflow.ellipsis)),IconButton(tooltip:t('Original exportieren|Export original'),onPressed:busy?null:()=>exportImage(f),icon:const Icon(Icons.download)),IconButton(tooltip:t('Entfernen|Remove'),onPressed:busy?null:()=>setState(()=>files.remove(f)),icon:const Icon(Icons.close))])]))),
 OutlinedButton.icon(onPressed:busy?null:pick,icon:const Icon(Icons.add_photo_alternate_outlined),label:Text(t('Bilder / FITS importieren|Import images / FITS')))]))),
 ...groups.entries.map((g)=>Card(child:Padding(padding:const EdgeInsets.all(14),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text(t(g.key),style:Theme.of(context).textTheme.titleLarge),...g.value.map((f)=>Padding(padding:const EdgeInsets.symmetric(vertical:6),child:field(f))),if(g.key=='Aufnahme|Capture')Text(t('Nettointegration|Net integration')+': '+(temp.seconds==null?'–':(temp.seconds!/60).toStringAsFixed(1)+' min'))])))),
 const SizedBox(height:20)])),
 bottomNavigationBar:SafeArea(child:Padding(padding:const EdgeInsets.all(12),child:FilledButton.icon(onPressed:busy?null:save,icon:busy?const SizedBox(width:18,height:18,child:CircularProgressIndicator(strokeWidth:2)):const Icon(Icons.save_outlined),label:Text(t('Speichern|Save')))))));
 }
}
