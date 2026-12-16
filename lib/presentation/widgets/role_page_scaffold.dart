import 'package:material_ui/material_ui.dart';
import 'package:rescate_montana/core/theme/app_theme.dart';

class RolePageScaffold extends StatelessWidget {
  const RolePageScaffold({
    super.key,
    required this.title,
    required this.child,
    required this.onExit,
  });

  final String title;
  final Widget child;
  final Future<void> Function() onExit;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.w700)),
        actions: [
          TextButton.icon(
            onPressed: () async {
              await onExit();
              if (context.mounted) Navigator.of(context).pop();
            },
            icon: const Icon(Icons.logout_rounded, size: 18),
            label: const Text('Salir'),
            style: TextButton.styleFrom(foregroundColor: AppTheme.forest),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: SafeArea(
        top: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
          child: child,
        ),
      ),
    );
  }
}
