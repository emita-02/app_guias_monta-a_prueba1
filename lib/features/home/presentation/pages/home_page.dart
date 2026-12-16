import 'package:material_ui/material_ui.dart';
import 'package:rescate_montana/core/theme/app_theme.dart';
import 'package:rescate_montana/data/datasources/supabase_datasource.dart';
import 'package:rescate_montana/features/hiker/presentation/pages/hiker_home_page.dart';
import 'package:rescate_montana/features/rescuer/presentation/pages/rescuer_home_page.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key, this.supabaseDatasource});

  final SupabaseDatasource? supabaseDatasource;

  void _openHiker(BuildContext context) {
    Navigator.push<void>(
      context,
      MaterialPageRoute<void>(
        builder: (_) => HikerHomePage(supabaseDatasource: supabaseDatasource),
      ),
    );
  }

  void _openRescuer(BuildContext context) {
    Navigator.push<void>(
      context,
      MaterialPageRoute<void>(
        builder: (_) => RescuerHomePage(supabaseDatasource: supabaseDatasource),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(22, 18, 22, 28),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 42,
                    height: 42,
                    decoration: BoxDecoration(
                      color: AppTheme.forest,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: const Icon(
                      Icons.terrain_rounded,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(width: 11),
                  const Text(
                    'RESCATE · MONTAÑA',
                    style: TextStyle(
                      color: AppTheme.forest,
                      fontSize: 13,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 1.1,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 22),
              _WelcomeCard(),
              const SizedBox(height: 28),
              const Text(
                'Elige cómo ingresar',
                style: TextStyle(
                  color: AppTheme.ink,
                  fontSize: 22,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 7),
              Text(
                'Selecciona un perfil para continuar.',
                style: TextStyle(
                  color: AppTheme.ink.withValues(alpha: 0.65),
                  fontSize: 15,
                ),
              ),
              const SizedBox(height: 18),
              _RoleEntryCard(
                icon: Icons.hiking_rounded,
                title: 'Entrar como andinista',
                description: 'Prepara tu salida y mantente acompañado.',
                onTap: () => _openHiker(context),
              ),
              const SizedBox(height: 12),
              _RoleEntryCard(
                icon: Icons.health_and_safety_outlined,
                title: 'Entrar como rescatista',
                description: 'Accede al panel de apoyo y coordinación.',
                onTap: () => _openRescuer(context),
              ),
              const SizedBox(height: 20),
              Center(
                child: Text(
                  'Perfiles locales · Sin inicio de sesión',
                  style: TextStyle(
                    color: AppTheme.ink.withValues(alpha: 0.55),
                    fontSize: 12,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _WelcomeCard extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      height: 238,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(30),
        gradient: const LinearGradient(
          colors: [AppTheme.forest, AppTheme.pine],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Stack(
        children: [
          Positioned(
            right: -24,
            bottom: -34,
            child: Icon(
              Icons.terrain_rounded,
              size: 220,
              color: Colors.white.withValues(alpha: 0.09),
            ),
          ),
          Positioned(
            top: 24,
            right: 24,
            child: Icon(
              Icons.wb_sunny_outlined,
              color: AppTheme.amber.withValues(alpha: 0.9),
              size: 27,
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 11,
                    vertical: 7,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.13),
                    borderRadius: BorderRadius.circular(30),
                  ),
                  child: const Text(
                    'SEGURIDAD EN CADA RUTA',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 10,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 1,
                    ),
                  ),
                ),
                const Spacer(),
                const Text(
                  'Rescate\nMontaña',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 38,
                    height: 1.02,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.8,
                  ),
                ),
                const SizedBox(height: 9),
                Text(
                  'Conectados para cuidarnos en la montaña.',
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.82),
                    fontSize: 14,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _RoleEntryCard extends StatelessWidget {
  const _RoleEntryCard({
    required this.icon,
    required this.title,
    required this.description,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String description;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(22),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(22),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: const Color(0xFFE5EAE3)),
          ),
          child: Row(
            children: [
              Container(
                width: 50,
                height: 50,
                decoration: BoxDecoration(
                  color: AppTheme.paleGreen,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Icon(icon, color: AppTheme.forest, size: 25),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        color: AppTheme.ink,
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      description,
                      style: TextStyle(
                        color: AppTheme.ink.withValues(alpha: 0.63),
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              const Icon(Icons.arrow_forward_rounded, color: AppTheme.pine),
            ],
          ),
        ),
      ),
    );
  }
}
