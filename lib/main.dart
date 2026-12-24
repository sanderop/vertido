import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'comun/tema.dart';
import 'guardado/almacen.dart';
import 'inicio.dart';
import 'plataforma/android.dart'
    if (dart.library.js_interop) 'plataforma/web.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  LicenseRegistry.addLicense(() async* {
    yield LicenseEntryWithLineBreaks([
      'Barlow',
    ], await rootBundle.loadString('assets/fonts/OFL.txt'));
  });
  final almacen = await Almacen.abrir(fabricaDatos, 'vertido.db');
  final arranque = await leerArranque(almacen);
  runApp(
    App(
      inicio: Inicio(almacen: almacen, arranque: arranque),
    ),
  );
}

class App extends StatelessWidget {
  const App({super.key, required this.inicio});
  final Widget inicio;

  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'Vertido',
    debugShowCheckedModeBanner: false,
    theme: tema(Brightness.light),
    darkTheme: tema(Brightness.dark),
    locale: const Locale('es'),
    supportedLocales: const [Locale('es')],
    localizationsDelegates: GlobalMaterialLocalizations.delegates,
    home: inicio,
  );
}
