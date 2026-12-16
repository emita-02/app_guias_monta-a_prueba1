import 'dart:async';

import 'package:latlong2/latlong.dart';
import 'package:material_ui/material_ui.dart';
import 'package:rescate_montana/core/theme/app_theme.dart';
import 'package:rescate_montana/data/datasources/supabase_datasource.dart';
import 'package:rescate_montana/data/models/device_location.dart';
import 'package:rescate_montana/data/models/fall_event.dart';
import 'package:rescate_montana/features/chat/presentation/widgets/session_chat_panel.dart';
import 'package:rescate_montana/features/rescuer/application/rescuer_dashboard_controller.dart';
import 'package:rescate_montana/presentation/widgets/feature_preview_card.dart';
import 'package:rescate_montana/presentation/widgets/open_street_map_view.dart';
import 'package:rescate_montana/presentation/widgets/role_page_scaffold.dart';

class RescuerHomePage extends StatefulWidget {
  const RescuerHomePage({super.key, this.supabaseDatasource});

  final SupabaseDatasource? supabaseDatasource;

  @override
  State<RescuerHomePage> createState() => _RescuerHomePageState();
}

class _RescuerHomePageState extends State<RescuerHomePage> {
  late final RescuerDashboardController _controller;

  @override
  void initState() {
    super.initState();
    _controller = RescuerDashboardController(
      supabaseDatasource: widget.supabaseDatasource,
    );
    unawaited(_controller.start());
  }

  @override
  void dispose() {
    unawaited(_controller.close());
    super.dispose();
  }

  Future<void> _exitRole() => _controller.close();

  Future<void> _openChat() async {
    final controller = _controller.chatController;
    if (controller == null) return;

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => SessionChatPanel(controller: controller),
    );
  }

  @override
  Widget build(BuildContext context) {
    return RolePageScaffold(
      title: 'Panel rescatista',
      onExit: _exitRole,
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, _) => _buildDashboard(),
      ),
    );
  }

  Widget _buildDashboard() {
    final location = _controller.latestLocation;

    return Column(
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
          'Ubicación, alertas, clima y chat compartidos.',
          style: TextStyle(
            color: AppTheme.ink.withValues(alpha: 0.68),
            fontSize: 15,
          ),
        ),
        const SizedBox(height: 18),
        if (_controller.error != null) ...[
          const SizedBox(height: 8),
          Text(
            _controller.error!,
            style: const TextStyle(color: Colors.red, fontSize: 13),
          ),
        ],
        const SizedBox(height: 4),
        _MapPreview(location: location),
        const SizedBox(height: 22),
        const Text(
          'Clima actual',
          style: TextStyle(
            color: AppTheme.ink,
            fontSize: 19,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 10),
        _WeatherCard(
          temperature: _controller.weather?.temperatureCelsius,
          windSpeed: _controller.weather?.windSpeedMetersPerSecond,
          error: _controller.weatherError,
          isLoading: _controller.isWeatherLoading,
          onRefresh: _controller.refreshWeather,
        ),
        const SizedBox(height: 22),
        const Text(
          'Alertas',
          style: TextStyle(
            color: AppTheme.ink,
            fontSize: 19,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 10),
        if (_controller.fallEvents.isEmpty)
          const FeaturePreviewCard(
            icon: Icons.notifications_none_rounded,
            title: 'Alertas',
            description: 'Las alertas recibidas aparecerán aquí.',
            status: 'Sin alertas',
          )
        else
          ..._controller.fallEvents.map(_FallEventCard.new),
        const SizedBox(height: 18),
        FeaturePreviewCard(
          icon: Icons.person_pin_circle_outlined,
          title: 'Ubicación del andinista',
          description: location == null
              ? 'Esperando una ubicación GPS real.'
              : '${location.latitude.toStringAsFixed(5)}, '
                    '${location.longitude.toStringAsFixed(5)}',
          status: location == null ? 'Esperando' : 'En vivo',
        ),
        const SizedBox(height: 10),
        FeaturePreviewCard(
          icon: Icons.chat_bubble_outline_rounded,
          title: 'Chat',
          description: _controller.chatController == null
              ? 'Chat no disponible sin conexión a Supabase.'
              : 'Historial y mensajes en tiempo real.',
          status: _controller.chatController == null
              ? 'Inactivo'
              : 'Disponible',
        ),
        if (_controller.chatController != null) ...[
          const SizedBox(height: 8),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: _openChat,
              icon: const Icon(Icons.chat_rounded),
              label: const Text('Abrir chat'),
            ),
          ),
        ],
      ],
    );
  }
}

class _MapPreview extends StatelessWidget {
  const _MapPreview({required this.location});

  final DeviceLocation? location;

  @override
  Widget build(BuildContext context) {
    final location = this.location;
    if (location != null) {
      return SizedBox(
        height: 230,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(24),
          child: OpenStreetMapView(
            location: LatLng(location.latitude, location.longitude),
            initialZoom: 15,
          ),
        ),
      );
    }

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

class _WeatherCard extends StatelessWidget {
  const _WeatherCard({
    required this.temperature,
    required this.windSpeed,
    required this.error,
    required this.isLoading,
    required this.onRefresh,
  });

  final double? temperature;
  final double? windSpeed;
  final String? error;
  final bool isLoading;
  final Future<void> Function() onRefresh;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFE5EAE3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  error != null
                      ? error!
                      : temperature == null
                      ? 'Esperando ubicación y clima…'
                      : 'Temperatura: ${temperature!.toStringAsFixed(1)} °C',
                  style: const TextStyle(
                    color: AppTheme.ink,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              if (isLoading)
                const SizedBox.square(
                  dimension: 18,
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
            ],
          ),
          if (windSpeed != null) ...[
            const SizedBox(height: 5),
            Text(
              'Viento: ${windSpeed!.toStringAsFixed(1)} m/s',
              style: const TextStyle(color: AppTheme.ink),
            ),
          ],
          const SizedBox(height: 5),
          Align(
            alignment: Alignment.centerRight,
            child: TextButton.icon(
              onPressed: isLoading ? null : onRefresh,
              icon: const Icon(Icons.refresh_rounded),
              label: Text(error == null ? 'Actualizar' : 'Reintentar'),
            ),
          ),
        ],
      ),
    );
  }
}

class _FallEventCard extends StatelessWidget {
  const _FallEventCard(this.event);

  final FallEvent event;

  @override
  Widget build(BuildContext context) {
    final isAlert = event.status == 'alert_sent';
    final coordinates = event.latitude == null || event.longitude == null
        ? 'Ubicación no disponible'
        : '${event.latitude!.toStringAsFixed(5)}, '
              '${event.longitude!.toStringAsFixed(5)}';

    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: FeaturePreviewCard(
        icon: isAlert
            ? Icons.warning_amber_rounded
            : Icons.check_circle_outline_rounded,
        title: isAlert ? 'Alerta de caída' : 'Andinista confirmó estar bien',
        description:
            '$coordinates · ${event.acceleration.toStringAsFixed(1)} m/s²',
        status: isAlert ? 'Alerta' : 'Seguro',
      ),
    );
  }
}
