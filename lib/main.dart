import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'core/widgets/scroll.dart';
import 'screens/home_screen.dart';
import 'theme/app_theme.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final prefs = await SharedPreferences.getInstance();
  final isDark = prefs.getBool('isDark') ?? true;
  final lang = prefs.getString('lang') ?? 'ru';
  runApp(MyApp(isDark: isDark, lang: lang));
}

class MyApp extends StatefulWidget {
  final bool isDark;
  final String lang;
  const MyApp({super.key, required this.isDark, required this.lang});

  @override
  State<MyApp> createState() => MyAppState();
}

class MyAppState extends State<MyApp> {
  late bool isDark = widget.isDark;
  late String lang = widget.lang;

  void toggleTheme() {
    setState(() => isDark = !isDark);
    SharedPreferences.getInstance().then((p) => p.setBool('isDark', isDark));
  }

  void toggleLang() {
    setState(() => lang = lang == 'ru' ? 'en' : 'ru');
    SharedPreferences.getInstance().then((p) => p.setString('lang', lang));
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      scrollBehavior: const DragScrollBehavior(),
      title: 'Design App',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: isDark ? ThemeMode.dark : ThemeMode.light,
      home: HomeScreen(
        lang: lang,
        onToggleTheme: toggleTheme,
        onToggleLang: toggleLang,
      ),
    );
  }
}