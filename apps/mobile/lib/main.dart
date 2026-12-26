import 'package:material_ui/material_ui.dart';

void main() {
  runApp(const FinzApp());
}

class FinzApp extends StatelessWidget {
  const FinzApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'FinZ',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFFD97706)),
        useMaterial3: true,
      ),
      home: const HomePage(),
    );
  }
}

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  static const modules = [
    ('Học tập', 'Lộ trình bài học và quiz'),
    ('Ôn tập', 'Thẻ ôn theo nhịp học'),
    ('Tổ Ong', 'Tình huống mô phỏng'),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('FinZ')),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          Text(
            'Khung ứng dụng người học',
            style: Theme.of(context).textTheme.headlineSmall,
          ),
          const SizedBox(height: 8),
          const Text(
            'Mobile Flutter gọi API Spring Boot. Đây là template để nhóm bắt đầu chia việc.',
          ),
          const SizedBox(height: 24),
          ...modules.map(
            (module) => Card(
              child: ListTile(
                title: Text(module.$1),
                subtitle: Text(module.$2),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
