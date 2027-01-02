import 'package:material_ui/material_ui.dart';

ThemeData finzTheme() => ThemeData(
  colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFFD97706)),
  useMaterial3: true,
  inputDecorationTheme: const InputDecorationTheme(
    border: OutlineInputBorder(),
  ),
  cardTheme: const CardThemeData(margin: EdgeInsets.symmetric(vertical: 8)),
);

class StatusMessage extends StatelessWidget {
  const StatusMessage(this.message, {super.key});
  final String message;
  @override
  Widget build(BuildContext context) => Semantics(
    liveRegion: true,
    child: Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Text(
        message,
        style: TextStyle(color: Theme.of(context).colorScheme.error),
      ),
    ),
  );
}
