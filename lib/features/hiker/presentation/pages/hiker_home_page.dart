import 'package:material_ui/material_ui.dart';
import 'package:rescate_montana/core/theme/app_theme.dart';
import 'package:rescate_montana/presentation/widgets/feature_preview_card.dart';
import 'package:rescate_montana/presentation/widgets/role_page_scaffold.dart';

class HikerHomePage extends StatelessWidget {
  const HikerHomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return RolePageScaffold(
      title: 'Panel andinista',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const _RoleIntro(
            eyebrow: 'MODO ANDINISTA',
            title: 'Tu ruta,\ncon respaldo.',
            description:
                'Aquí tendrás a mano la información para tu próxima salida.',
          ),
          const SizedBox(height: 20),
          const _ConnectionStatusCard(),
          const SizedBox(height: 26),
          const Text(
            'Tu actividad',
            style: TextStyle(
              color: AppTheme.ink,
              fontSize: 19,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 12),
          const FeaturePreviewCard(
            icon: Icons.my_location_rounded,
            title: 'Ubicación GPS',
            description: 'La ubicación se mostrará aquí.',
            status: 'Preparado',
          ),
          const SizedBox(height: 10),
          const FeaturePreviewCard(
            icon: Icons.sensors_rounded,
            title: 'Acelerómetro',
            description: 'Lecturas del sensor disponibles próximamente.',
            status: 'Preparado',
          ),
          const SizedBox(height: 10),
          const FeaturePreviewCard(
            icon: Icons.directions_walk_rounded,
            title: 'Estado de actividad',
            description: 'Tu estado aparecerá en esta sección.',
            status: 'En espera',
          ),
          const SizedBox(height: 10),
          const FeaturePreviewCard(
            icon: Icons.chat_bubble_outline_rounded,
            title: 'Acceso al chat',
            description: 'Comunicación de emergencia.',
            status: 'Próximamente',
          ),
        ],
      ),
    );
  }
}

class _RoleIntro extends StatelessWidget {
  const _RoleIntro({
    required this.eyebrow,
    required this.title,
    required this.description,
  });

  final String eyebrow;
  final String title;
  final String description;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          eyebrow,
          style: const TextStyle(
            color: AppTheme.pine,
            fontSize: 11,
            fontWeight: FontWeight.w800,
            letterSpacing: 1.2,
          ),
        ),
        const SizedBox(height: 9),
        Text(
          title,
          style: const TextStyle(
            color: AppTheme.ink,
            fontSize: 34,
            height: 1.08,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 9),
        Text(
          description,
          style: TextStyle(
            color: AppTheme.ink.withValues(alpha: 0.68),
            fontSize: 15,
          ),
        ),
      ],
    );
  }
}

class _ConnectionStatusCard extends StatelessWidget {
  const _ConnectionStatusCard();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(17),
      decoration: BoxDecoration(
        color: AppTheme.forest,
        borderRadius: BorderRadius.circular(22),
      ),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(14),
            ),
            child: const Icon(Icons.wifi_off_rounded, color: Colors.white),
          ),
          const SizedBox(width: 13),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Estado de conexión',
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.74),
                    fontSize: 12,
                  ),
                ),
                const SizedBox(height: 4),
                const Text(
                  'Sin conexión remota',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              color: AppTheme.amber,
              borderRadius: BorderRadius.circular(20),
            ),
            child: const Text(
              'LOCAL',
              style: TextStyle(
                color: AppTheme.forest,
                fontSize: 10,
                fontWeight: FontWeight.w900,
                letterSpacing: 0.7,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
