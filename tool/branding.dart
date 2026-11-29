// Generate native branding from checked-in artwork.
import 'dart:convert';
import 'dart:io';
import 'package:image/image.dart' as img;

void write(String path, String text) {
  final f = File(path);
  f.parent.createSync(recursive: true);
  f.writeAsStringSync(text);
}
void png(String path, img.Image image) {
  final f = File(path);
  f.parent.createSync(recursive: true);
  f.writeAsBytesSync(img.encodePng(image));
}
img.Image resize(img.Image source, int size) => img.copyResize(
  source, width: size, height: size, interpolation: img.Interpolation.cubic,
);
img.Image pad(img.Image source, int size, int artwork) {
  final canvas = img.Image(width: size, height: size, numChannels: 4);
  img.fill(canvas, color: img.ColorRgba8(3, 18, 30, 0));
  img.compositeImage(canvas, resize(source, artwork),
    dstX: (size - artwork) ~/ 2, dstY: (size - artwork) ~/ 2);
  return canvas;
}
void main() {
  final decoded = img.decodeImage(File('assets/branding/icon.webp').readAsBytesSync());
  if (decoded == null || decoded.width != decoded.height) {
    throw StateError('Brand icon is not a square decodable image');
  }
  if (img.decodeImage(File('assets/branding/splash.webp').readAsBytesSync()) == null) {
    throw StateError('Brand splash is not decodable');
  }
  final source = decoded.convert(numChannels: 3);
  final r = source.width * .27;
  for (final pixel in source) {
    final x = pixel.x.toDouble(), y = pixel.y.toDouble();
    final cx = x.clamp(r, source.width - 1 - r);
    final cy = y.clamp(r, source.height - 1 - r);
    if ((x-cx)*(x-cx)+(y-cy)*(y-cy)>r*r) pixel.setRgb(3,18,30);
  }
  if (Directory('android').existsSync()) {
    const res = 'android/app/src/main/res';
    final densities = {'mdpi':1.0, 'hdpi':1.5, 'xhdpi':2.0, 'xxhdpi':3.0, 'xxxhdpi':4.0};
    for (final d in densities.entries) {
      final mipmap='$res/mipmap-'+d.key, drawable='$res/drawable-'+d.key;
      png('$mipmap/ic_launcher.png',resize(source,(48*d.value).round()));
      png('$drawable/astrolog_launch.png',resize(source,(128*d.value).round()));
      png('$drawable/astrolog_adaptive.png',pad(source,(108*d.value).round(),(60*d.value).round()));
      png('$drawable/astrolog_system_splash.png',pad(source,(288*d.value).round(),(164*d.value).round()));
    }
    write('$res/values/astrolog_colors.xml','''<?xml version="1.0" encoding="utf-8"?>
<resources><color name="astrolog_navy">#03121E</color></resources>
''');
    write('$res/mipmap-anydpi-v26/ic_launcher.xml','''<?xml version="1.0" encoding="utf-8"?>
<adaptive-icon xmlns:android="http://schemas.android.com/apk/res/android">
  <background android:drawable="@color/astrolog_navy"/>
  <foreground android:drawable="@drawable/astrolog_adaptive"/>
</adaptive-icon>
''');
    const launch='''<?xml version="1.0" encoding="utf-8"?>
<layer-list xmlns:android="http://schemas.android.com/apk/res/android">
  <item android:drawable="@color/astrolog_navy"/>
  <item><bitmap android:gravity="center" android:src="@drawable/astrolog_launch"/></item>
</layer-list>
''';
    write('$res/drawable/launch_background.xml',launch);
    write('$res/drawable-v21/launch_background.xml',launch);
    for (final dir in ['values-v31','values-night-v31']) {
      final theme=dir.contains('night')?'android:style/Theme.Black.NoTitleBar':'android:style/Theme.Light.NoTitleBar';
      write('$res/$dir/astrolog_splash.xml','''<?xml version="1.0" encoding="utf-8"?>
<resources>
  <style name="LaunchTheme" parent="$theme">
    <item name="android:windowBackground">@color/astrolog_navy</item>
    <item name="android:windowSplashScreenBackground">@color/astrolog_navy</item>
    <item name="android:windowSplashScreenAnimatedIcon">@drawable/astrolog_system_splash</item>
    <item name="android:windowLightStatusBar">false</item>
  </style>
</resources>
''');
    }
    final manifest=File('android/app/src/main/AndroidManifest.xml');
    manifest.writeAsStringSync(manifest.readAsStringSync().replaceAll('android:label="astrolog"','android:label="AstroLog"'));
  }
  if (Directory('ios').existsSync()) {
    const assets='ios/Runner/Assets.xcassets';
    const iconDir='$assets/AppIcon.appiconset';
    final contents=File('$iconDir/Contents.json');
    final spec=jsonDecode(contents.readAsStringSync()) as Map<String,dynamic>;
    for (final raw in spec['images'] as List) {
      final entry=raw as Map<String,dynamic>;
      final size=double.parse((entry['size'] as String).split('x').first);
      final scale=double.parse((entry['scale'] as String? ?? '1x').replaceAll('x',''));
      final pixels=(size*scale).round();
      final filename=entry['filename'] as String? ?? 'AstroLog-$pixels.png';
      entry['filename']=filename;
      png('$iconDir/$filename',resize(source,pixels));
    }
    contents.writeAsStringSync(const JsonEncoder.withIndent('  ').convert(spec));
    const launchDir='$assets/LaunchImage.imageset';
    final launchSpec=<String,dynamic>{'images':[], 'info':{'author':'xcode','version':1}};
    for(var scale=1;scale<=3;scale++){
      final filename='AstroLogLaunch@'+scale.toString()+'x.png';
      png('$launchDir/$filename',resize(source,128*scale));
      (launchSpec['images'] as List).add({'filename':filename,'idiom':'universal','scale':scale.toString()+'x'});
    }
    write('$launchDir/Contents.json',const JsonEncoder.withIndent('  ').convert(launchSpec));
    final storyboard=File('ios/Runner/Base.lproj/LaunchScreen.storyboard');
    final xml=storyboard.readAsStringSync().replaceAll(
      RegExp(r'<color key="backgroundColor"[^>]*/>'),
      '<color key="backgroundColor" red="0.0117647" green="0.0705882" blue="0.1176471" alpha="1" colorSpace="custom" customColorSpace="sRGB"/>');
    storyboard.writeAsStringSync(xml.replaceAll(
      RegExp(r'<image name="LaunchImage"[^>]*/>'),
      '<image name="LaunchImage" width="128" height="128"/>'));
    final plist=File('ios/Runner/Info.plist');
    plist.writeAsStringSync(plist.readAsStringSync().replaceAllMapped(
      RegExp(r'(<key>CFBundleDisplayName</key>\s*<string>)[^<]*(</string>)'),
      (m)=>(m[1]??'')+'AstroLog'+(m[2]??'')));
  }
  stdout.writeln('AstroLog native branding generated.');
}
