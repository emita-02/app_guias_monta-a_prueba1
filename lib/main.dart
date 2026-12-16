import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:rescate_montana/core/config/supabase_config.dart';
import 'package:rescate_montana/core/theme/app_theme.dart';
import 'package:rescate_montana/data/datasources/supabase_datasource.dart';
import 'package:rescate_montana/features/home/presentation/pages/home_page.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  var supabaseInitialized = false;
  if (!SupabaseConfig.isConfigured) {
    debugPrint(
      'Supabase no está configurado. Define SUPABASE_URL y '
      'SUPABASE_PUBLISHABLE_KEY para habilitar la conexión.',
    );
  } else {
    try {
      await Supabase.initialize(
        url: SupabaseConfig.url,
        // The publishable key is passed through the SDK parameter required here.
        // ignore: deprecated_member_use
        anonKey: SupabaseConfig.publishableKey,
      );
      supabaseInitialized = true;
    } catch (error, stackTrace) {
      debugPrint('No se pudo inicializar Supabase: $error');
      debugPrintStack(stackTrace: stackTrace);
    }
  }

  runApp(const MyApp());

  if (supabaseInitialized) {
    unawaited(_checkSupabaseConnection());
  }
}

Future<void> _checkSupabaseConnection() async {
  try {
    await SupabaseDatasource(Supabase.instance.client).checkConnection();
    debugPrint('Conexión con Supabase verificada mediante la tabla locations.');
  } catch (error, stackTrace) {
    debugPrint('No se pudo verificar la conexión con Supabase: $error');
    debugPrintStack(stackTrace: stackTrace);
  }
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Rescate Montaña',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      home: const HomePage(),
    );
  }
}
