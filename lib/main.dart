import 'package:material_ui/material_ui.dart';

import 'app_state.dart';
import 'screens/auth.dart';
import 'theme.dart';

void main() {
  runApp(AppScope(state: AppState(), child: const VegLinkApp()));
}

class VegLinkApp extends StatelessWidget {
  const VegLinkApp({super.key});

  @override
  Widget build(BuildContext context) {
    final app = context.app;
    return MaterialApp(
      title: 'VegLink',
      debugShowCheckedModeBanner: false,
      theme: buildTheme(),
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context).copyWith(
          textScaler: TextScaler.linear(app.largeText ? 1.3 : 1.0),
        ),
        child: child!,
      ),
      home: const SignInScreen(),
    );
  }
}
