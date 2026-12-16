import 'package:material_ui/material_ui.dart';
import 'package:rescate_montana/core/theme/app_theme.dart';
import 'package:rescate_montana/presentation/widgets/feature_preview_card.dart';
import 'package:rescate_montana/presentation/widgets/role_page_scaffold.dart';

class RescuerHomePage extends StatelessWidget {
  const RescuerHomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return RolePageScaffold(
      title: 'Panel rescatista',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'MODO RESCATISTA',
            style: TextStyle(
              color: AppTheme.pine,
              fontSize: 11,
              fontWeight: FontWeight.w800,
              letterSpacing: 1.2,
            ),
          ),
          const SizedBox(height: 9),
          const Text(
            'Coordinación\na tu alcance.',
            style: TextStyle(
              color: AppTheme.ink,
              fontSize: 34,
              height: 1.08,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 9),
          Text(
            'Este espacio reunirá la información de apoyo y rescate.',
            style: TextStyle(
              color: AppTheme.ink.withValues(alpha: 0.68),
              fontSize: 15,
            ),
          ),
          const SizedBox(height: 22),
          const _MapPreview(),
          const SizedBox(height: 25),
          const Text(
            'Herramientas de apoyo',
            style: TextStyle(
              color: AppTheme.ink,
              fontSize: 19,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 12),
          const FeaturePreviewCard(
            icon: Icons.person_pin_circle_outlined,
            title: 'Ubicación del andinista',
            description: 'Se mostrará cuando esté disponible.',
            status: 'Preparado',
          ),
          const SizedBox(height: 10),
          const FeaturePreviewCard(
            icon: Icons.cloud_outlined,
            title: 'Clima',
            description: 'Condiciones del área de rescate.',
            status: 'Preparado',
          ),
          const SizedBox(height: 10),
          const FeaturePreviewCard(
            icon: Icons.notifications_none_rounded,
            title: 'Alertas',
            description: 'Avisos y novedades de la operación.',
            status: 'Preparado',
          ),
          const SizedBox(height: 10),
          const FeaturePreviewCard(
            icon: Icons.chat_bubble_outline_rounded,
            title: 'Acceso al chat',
            description: 'Comunicación con el andinista.',
            status: 'Próximamente',
          ),
        ],
      ),
    );
  }
}

class _MapPreview extends StatelessWidget {
  const _MapPreview();

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 180,
      width: double.infinity,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        gradient: const LinearGradient(
          colors: [Color(0xFFDCE8DF), Color(0xFFCADBCF)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          Positioned(
            right: -18,
            bottom: -40,
            child: Icon(
              Icons.terrain_rounded,
              size: 190,
              color: AppTheme.pine.withValues(alpha: 0.12),
            ),
          ),
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 52,
                height: 52,
                decoration: const BoxDecoration(
                  color: AppTheme.forest,
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.map_outlined, color: Colors.white),
              ),
              const SizedBox(height: 10),
              const Text(
                'Mapa operativo',
                style: TextStyle(
                  color: AppTheme.forest,
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                ),
              ),
              Text(
                'La ubicación aparecerá aquí',
                style: TextStyle(
                  color: AppTheme.forest.withValues(alpha: 0.72),
                  fontSize: 12,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
