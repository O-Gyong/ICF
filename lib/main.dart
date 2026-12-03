import 'package:material_ui/material_ui.dart';

void main() {
  runApp(const IcfApp());
}

class IcfApp extends StatelessWidget {
  const IcfApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'ICF 대회준비',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFFFF6B00),
          primary: const Color(0xFFFF6B00),
          secondary: const Color(0xFF0EA5C4),
          surface: const Color(0xFFF5F6F8),
        ),
        useMaterial3: true,
      ),
      home: const _BootstrapHomePage(),
    );
  }
}

class _BootstrapHomePage extends StatelessWidget {
  const _BootstrapHomePage();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F6F8),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Image.asset(
                'assets/images/icf-logo.png',
                width: 96,
                height: 96,
                errorBuilder: (_, _, _) => const Icon(
                  Icons.sports_basketball,
                  size: 72,
                  color: Color(0xFFFF6B00),
                ),
              ),
              const SizedBox(height: 16),
              Text(
                'ICF 대회준비',
                style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                  color: const Color(0xFF16191F),
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Flutter Web & Android 전환 프로젝트 초기화 완료',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: const Color(0xFF5C636E),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
