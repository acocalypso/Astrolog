class Field {
 final String key,label;
 final List<String> choices;
 final bool multi,notes,integer;
 final double? min,max;
 const Field(this.key,this.label,{this.choices=const [],this.multi=false,this.notes=false,this.integer=false,this.min,this.max});
}
String tr(String s,bool de){final p=s.split('|');return de?p.first:p.last;}
const devices=['DWARF II','DWARF 3','DWARF mini','DRACO','Sonstiges|Other'];
const groups=<String,List<Field>>{
 'Objekt|Target':[
 Field('target','Objektname|Target name'),Field('catalog','Katalognummer|Catalogue ID'),Field('constellation','Sternbild|Constellation'),
 Field('type','Objekttyp|Object type',choices:['Galaxie|Galaxy','Nebel|Nebula','Sternhaufen|Star cluster','Mond|Moon','Sonne|Sun','Planet','Komet|Comet','Sonstiges|Other']),
 Field('project','Projekt / Serie|Project / series'),Field('tags','Tags'),Field('status','Status',choices:['Entwurf|Draft','Abgeschlossen|Completed','Archiviert|Archived'])],
 'Ort & Zeit|Place & time':[
 Field('date','Datum (YYYY-MM-DD)|Date (YYYY-MM-DD)'),Field('start','Start (HH:mm)'),Field('end','Ende (HH:mm)|End (HH:mm)'),Field('zone','Zeitzone|Time zone'),Field('nextDay','Folgetag|Next day',choices:['Ja|Yes','Nein|No']),Field('location','Standort|Location'),Field('locationType','Standorttyp|Location type',choices:['Stadt|City','Stadtrand|Suburbs','Dorf|Village','Land|Rural','Berge|Mountains','Küste|Coast','Sonstiges|Other']),Field('locationNotes','Besonderheiten am Standort|Site notes',notes:true)],
 'Himmel & Wetter|Sky & weather':[
 Field('weather','Bewölkung / Dunst|Clouds / haze',choices:['klar|clear','leicht bewölkt|partly cloudy','stark bewölkt|mostly cloudy','Nebel / Dunst|fog / haze'],multi:true),Field('temperature','Temperatur (°C)|Temperature (°C)',min:-100,max:100),
 Field('wind','Wind',choices:['still|calm','leicht|light','mäßig|moderate','stark|strong']),Field('humidity','Luftfeuchte (%)|Humidity (%)',min:0,max:100),
 Field('moon','Mondphase|Moon phase',choices:['Neumond|New moon','zun. Sichel|Waxing crescent','erstes Viertel|First quarter','zun. Dreiviertelmond|Waxing gibbous','Vollmond|Full moon','abn. Dreiviertelmond|Waning gibbous','letztes Viertel|Last quarter','abn. Sichel|Waning crescent']),
 Field('moonLight','Mondbeleuchtung (%)|Moon illumination (%)',min:0,max:100),Field('moonDistance','Mondabstand (°)|Moon separation (°)',min:0,max:180),Field('bortle','Bortle-Klasse|Bortle class',min:1,max:9,integer:true),Field('seeing','Seeing (1–5)',min:1,max:5,integer:true),Field('transparency','Transparenz (1–5)|Transparency (1–5)',min:1,max:5,integer:true),Field('altitude','Objekthöhe (°)|Altitude (°)',min:0,max:90),Field('conditions','Bedingungen (1–5)|Conditions (1–5)',min:1,max:5,integer:true)],
 'Aufnahme|Capture':[
 Field('device','Teleskop|Telescope',choices:devices),Field('otherDevice','Anderes Gerät|Other device'),Field('draco','DRACO-Variante|DRACO variant',choices:['Standard','SHO']),Field('accessories','Zubehör|Accessories'),
 Field('exposure','Einzelbelichtung (s)|Exposure (s)',min:0),Field('gain','Gain',min:0),Field('captured','Aufgenommene Frames|Captured frames',min:0,integer:true),Field('used','Verwendete Frames|Used frames',min:0,integer:true),Field('manualMinutes','Nettozeit manuell (min)|Manual net integration (min)',min:0),Field('manualReason','Grund für manuelle Nettozeit|Reason for manual integration'),Field('binning','Binning / Kühlung|Binning / cooling'),
 Field('filter','Filter',choices:['ohne|none','VIS / UV-IR-Cut','Astro','Dual-Band','UHC','LP-Filter|LP filter','Hα / O III','S II / O III','ND / Sonnenfilter|ND / solar filter','anderer|other']),Field('filterOther','Anderer Filter|Other filter'),
 Field('mode','Aufnahmemodus|Capture mode',choices:['Einzelbild|Single image','Stack','Video','Zeitraffer|Timelapse','Mosaik|Mosaic','Sternspuren|Star trails']),Field('optics','Optik|Optics',choices:['Tele','Weitwinkel|Wide angle']),
 Field('functions','Aufnahmefunktionen|Capture features',choices:['Alt-Az','EQ-Modus|EQ mode','Nachführung|Tracking','Guiding','Darks','Flats','Live-Stacking|Live stacking'],multi:true),Field('focus','Fokus|Focus',choices:['Auto-Fokus|Autofocus','manuell|manual','Bahtinov-Maske|Bahtinov mask'])],
 'Bearbeitung & Ergebnis|Processing & result':[
 Field('software','Software'),Field('processing','Bearbeitung|Processing',choices:['gestackt|stacked','gestretcht|stretched','Farben|colors','Kontrast|contrast','beschnitten|cropped','entrauscht|denoised','geschärft|sharpened','Sterne reduziert|stars reduced','Sonstiges|other'],multi:true),Field('rating','Bildqualität (1–5)|Image quality (1–5)',min:1,max:5,integer:true),
 Field('success','Erfolgreich|Successful',choices:['ja|yes','teilweise|partly','nein|no']),Field('problems','Probleme|Problems',choices:['keine|none','Wolken|clouds','Vibrationen|vibration','Ausrichtung|alignment','Fokus|focus','Strom|power','Tracking','Tau|dew','Sonstiges|other'],multi:true),Field('resultNotes','Besonderheiten|Result notes',notes:true),Field('good','Was lief gut?|What went well?',notes:true),Field('improve','Was kann ich verbessern?|What can I improve?',notes:true),Field('next','Ideen für das nächste Mal|Ideas for next time',notes:true)]
};
final fields=groups.values.expand((x)=>x).toList();
double? numVal(String? s){final n=double.tryParse((s??'').trim().replaceAll(',','.'));return n!=null&&n.isFinite?n:null;}
class Entry {
 final String id,updated;
 final Map<String,String> data;
 final List<String> files;
 final bool favorite;
 Entry(this.id,this.updated,this.data,this.files,{this.favorite=false});
 String get title=>[data['catalog'],data['target']].where((x)=>x!=null&&x.trim().isNotEmpty).join(' · ');
 bool get completed=>data['status']=='Abgeschlossen|Completed';
 double? get seconds{
 final m=numVal(data['manualMinutes']);
 if(m!=null&&m>=0&&(data['manualReason']??'').trim().isNotEmpty)return m*60;
 if(['Video','Zeitraffer|Timelapse','Sternspuren|Star trails'].contains(data['mode']))return null;
 final e=numVal(data['exposure']),u=numVal(data['used']);
 return e!=null&&u!=null&&e>=0&&u>=0?e*u:null;
 }
 Map<String,dynamic> toJson()=>{'id':id,'updated':updated,'data':data,'files':files,'favorite':favorite};
 factory Entry.fromJson(Map<String,dynamic> j)=>Entry(j['id'] as String,j['updated'] as String,Map<String,String>.from(j['data'] as Map),List<String>.from(j['files'] as List),favorite:j['favorite']==true);
}
class Stats{
 final List<Entry> entries;
 Stats(this.entries);
 List<Entry> get done=>entries.where((e)=>e.completed).toList();
 double get hours=>done.fold<double>(0,(s,e)=>s+(e.seconds??0)/3600);
 int get unknown=>done.where((e)=>e.seconds==null).length;
 int get nights=>done.map((e)=>e.data['date']??'').where((s)=>s.isNotEmpty).toSet().length;
 int get objects=>done.map((e)=>((e.data['catalog']??'').isNotEmpty?e.data['catalog']!:e.data['target']??'').trim().toLowerCase()).where((s)=>s.isNotEmpty).toSet().length;
 double? get rating{final r=done.map((e)=>numVal(e.data['rating'])).whereType<double>().toList();return r.isEmpty?null:r.reduce((a,b)=>a+b)/r.length;}
 double? get useRate{double c=0,u=0;for(final e in done){final a=numVal(e.data['captured']),b=numVal(e.data['used']);if(a!=null&&b!=null&&a>0&&b>=0&&b<=a){c+=a;u+=b;}}return c==0?null:u/c;}
 Map<String,double> by(String key,{bool time=false}){final m=<String,double>{};for(final e in done){if(time&&e.seconds==null)continue;final v=e.data[key]??'';if(v.isEmpty)continue;m[v]=(m[v]??0)+(time?e.seconds!/3600:1);}return m;}
 Map<String,double> get monthly{final m=<String,double>{};for(final e in done){final d=e.data['date']??'';if(d.length>=7&&e.seconds!=null){final k=d.substring(0,7);m[k]=(m[k]??0)+e.seconds!/3600;}}return Map.fromEntries(m.entries.toList()..sort((a,b)=>a.key.compareTo(b.key)));}
}
