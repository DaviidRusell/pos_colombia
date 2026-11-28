import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'app/home_page.dart';
import 'features/backup/data/startup_restore.dart';

final _messengerKey = GlobalKey<ScaffoldMessengerState>();

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Si hay una restauración pendiente, se aplica antes de abrir la base.
  final notice = await applyPendingRestore();
  runApp(ProviderScope(child: PosApp(startupNotice: notice)));
}

class PosApp extends StatefulWidget {
  const PosApp({super.key, this.startupNotice});
  final String? startupNotice;

  @override
  State<PosApp> createState() => _PosAppState();
}

class _PosAppState extends State<PosApp> {
  @override
  void initState() {
    super.initState();
    final notice = widget.startupNotice;
    if (notice != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _messengerKey.currentState?.showSnackBar(
          SnackBar(content: Text(notice), duration: const Duration(seconds: 6)),
        );
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'POS Colombia',
      scaffoldMessengerKey: _messengerKey,
      theme: ThemeData(colorSchemeSeed: Colors.indigo, useMaterial3: true),
      home: const HomePage(),
    );
  }
}
