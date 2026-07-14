import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'screens/root_nav.dart';
import 'services/content_service.dart';
import 'services/progress_service.dart';
import 'theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final prefs = await SharedPreferences.getInstance();
  final content = ContentService();
  await content.load();
  runApp(LaPermanenceApp(content: content, prefs: prefs));
}

class LaPermanenceApp extends StatelessWidget {
  final ContentService content;
  final SharedPreferences prefs;

  const LaPermanenceApp({super.key, required this.content, required this.prefs});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        Provider<ContentService>.value(value: content),
        ChangeNotifierProvider<ProgressService>(
          create: (_) => ProgressService(prefs),
        ),
      ],
      child: MaterialApp(
        title: 'La Permanence',
        debugShowCheckedModeBanner: false,
        theme: buildTheme(Brightness.light),
        darkTheme: buildTheme(Brightness.dark),
        themeMode: ThemeMode.system,
        home: const RootNav(),
      ),
    );
  }
}
