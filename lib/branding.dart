import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

const brandNavy = Color(0xff03121e);
const brandTeal = Color(0xff16cbd0);
const brandIcon = 'assets/branding/icon.webp';
const brandSplash = 'assets/branding/splash.webp';

class BrandTitle extends StatelessWidget {
  const BrandTitle({super.key});
  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      ClipRRect(
        borderRadius: BorderRadius.circular(7),
        child: Image.asset(brandIcon, width: 32, height: 32,
          excludeFromSemantics: true),
      ),
      const SizedBox(width: 10),
      const Text('AstroLog'),
    ],
  );
}

class BrandSplash extends StatelessWidget {
  final bool failed;
  const BrandSplash({super.key, required this.failed});
  @override
  Widget build(BuildContext context) => AnnotatedRegion<SystemUiOverlayStyle>(
    value: SystemUiOverlayStyle.light,
    child: Scaffold(
      backgroundColor: brandNavy,
      body: Stack(
        fit: StackFit.expand,
        children: [
          Image.asset(brandSplash, fit: BoxFit.contain,
            semanticLabel: 'AstroLog',
            errorBuilder: (context, error, stackTrace) => Center(
              child: Image.asset(brandIcon, width: 128,
                semanticLabel: 'AstroLog',
                errorBuilder: (_, error, stackTrace) => const Text(
                  'AstroLog', style: TextStyle(color: Colors.white, fontSize: 30)),
              ),
            ),
          ),
          SafeArea(
            child: Align(
              alignment: const Alignment(0, .86),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: failed
                  ? const Text(
                      'Speicher konnte nicht geöffnet werden.\nStorage initialization failed.',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: Colors.white),
                    )
                  : const SizedBox(width: 24, height: 24,
                      child: CircularProgressIndicator(
                        color: brandTeal, strokeWidth: 2,
                        semanticsLabel: 'Loading AstroLog')),
              ),
            ),
          ),
        ],
      ),
    ),
  );
}
