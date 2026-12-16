import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:rescate_montana/core/theme/app_theme.dart';
import 'package:rescate_montana/data/datasources/supabase_datasource.dart';
import 'package:rescate_montana/features/chat/presentation/widgets/session_chat_panel.dart';
import 'package:rescate_montana/features/hiker/application/hiker_operation_controller.dart';
import 'package:rescate_montana/presentation/widgets/feature_preview_card.dart';
import 'package:rescate_montana/presentation/widgets/role_page_scaffold.dart';

class HikerHomePage extends StatefulWidget {
  const HikerHomePage({super.key, this.supabaseDatasource});

  final SupabaseDatasource? supabaseDatasource;

  @override
  State<HikerHomePage> createState() => _HikerHomePageState();
}

class _HikerHomePageState extends State<HikerHomePage>
    with WidgetsBindingObserver {
  late final HikerOperationController _controller;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _controller = HikerOperationController(
      supabaseDatasource: widget.supabaseDatasource,
    );
    unawaited(_controller.startMonitoring());
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      unawaited(_controller.resumeMonitoring());
    } else {
      unawaited(_controller.pauseMonitoring());
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    unawaited(_controller.close());
    super.dispose();
  }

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

  Future<void> _exitRole() => _controller.close();

  @override
  Widget build(BuildContext context) {
    return RolePageScaffold(
      title: 'Panel andinista',
      onExit: _exitRole,
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, _) => _buildDashboard(context),
      ),
    );
  }

  Widget _buildDashboard(BuildContext context) {
    final location = _controller.latestLocation;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const _RoleIntro(
          eyebrow: 'MODO ANDINISTA',
          title: 'Tu ruta,\ncon respaldo.',
          description:
              'Tu ubicación se comparte mientras permanezcas en este rol.',
        ),
        const SizedBox(height: 20),
        _ConnectionStatusCard(
          isActive: _controller.isActive,
          isStarting: _controller.isStarting,
          isLocationShared:
              _controller.locationStatus == 'Ubicación compartida',
        ),
        const SizedBox(height: 20),
        if (_controller.locationError != null) ...[
          const SizedBox(height: 10),
          _InlineError(message: _controller.locationError!),
          if (_controller.isActive)
            Align(
              alignment: Alignment.centerRight,
              child: TextButton.icon(
                onPressed: _controller.retryLocation,
                icon: const Icon(Icons.refresh_rounded),
                label: const Text('Reintentar GPS'),
              ),
            ),
        ],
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
        FeaturePreviewCard(
          icon: Icons.my_location_rounded,
          title: 'Ubicación GPS',
          description: location == null
              ? _controller.locationStatus
              : '${location.latitude.toStringAsFixed(5)}, '
                    '${location.longitude.toStringAsFixed(5)}'
                    '${location.accuracyMeters == null ? '' : ' · ±${location.accuracyMeters!.toStringAsFixed(0)} m'}',
          status: _controller.isActive ? 'Activo' : 'En espera',
        ),
        const SizedBox(height: 10),
        FeaturePreviewCard(
          icon: Icons.sensors_rounded,
          title: 'Acelerómetro',
          description:
              _controller.sensorError ??
              (_controller.latestAcceleration == null
                  ? _controller.sensorStatus
                  : 'Aceleración: ${_controller.latestAcceleration!.toStringAsFixed(2)} m/s²'),
          status:
              _controller.readingSource ??
              (_controller.isActive ? 'En espera' : 'Inactivo'),
        ),
        const SizedBox(height: 10),
        FeaturePreviewCard(
          icon: Icons.directions_walk_rounded,
          title: 'Estado de actividad',
          description: _controller.fallStatus ?? 'Operación en curso',
          status: _controller.secondsRemaining == null ? 'En espera' : 'Alerta',
        ),
        if (_controller.secondsRemaining != null) ...[
          const SizedBox(height: 12),
          _FallCountdownCard(
            secondsRemaining: _controller.secondsRemaining!,
            onConfirm: _controller.confirmSafe,
          ),
        ],
        if (_controller.fallStatus != null) ...[
          const SizedBox(height: 8),
          _InlineStatus(message: _controller.fallStatus!),
        ],
        const SizedBox(height: 12),
        OutlinedButton.icon(
          onPressed: _controller.isActive
              ? _controller.simulateFallForTesting
              : null,
          icon: const Icon(Icons.science_outlined),
          label: const Text('Simular caída'),
        ),
        if (_controller.isActive) ...[
          const SizedBox(height: 5),
          Text(
            'La simulación solo genera lecturas; cualquier ubicación del evento proviene del GPS real.',
            style: TextStyle(
              color: AppTheme.ink.withValues(alpha: 0.62),
              fontSize: 12,
            ),
          ),
        ],
        const SizedBox(height: 12),
        FeaturePreviewCard(
          icon: Icons.chat_bubble_outline_rounded,
          title: 'Acceso al chat',
          description: _controller.chatController == null
              ? 'Chat no disponible sin conexión a Supabase.'
              : 'Mensajes en tiempo real.',
          status: _controller.chatController == null ? 'Inactivo' : 'Abrir',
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
  const _ConnectionStatusCard({
    required this.isActive,
    required this.isStarting,
    required this.isLocationShared,
  });

  final bool isActive;
  final bool isStarting;
  final bool isLocationShared;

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
            child: Icon(
              isActive ? Icons.wifi_tethering_rounded : Icons.wifi_off_rounded,
              color: Colors.white,
            ),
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
                Text(
                  isLocationShared
                      ? 'Ubicación sincronizada'
                      : isStarting
                      ? 'Iniciando…'
                      : isActive
                      ? 'Esperando GPS'
                      : 'Sin operación activa',
                  style: const TextStyle(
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
            child: Text(
              isLocationShared
                  ? 'EN VIVO'
                  : isActive
                  ? 'PENDIENTE'
                  : 'LOCAL',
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

class _FallCountdownCard extends StatelessWidget {
  const _FallCountdownCard({
    required this.secondsRemaining,
    required this.onConfirm,
  });

  final int secondsRemaining;
  final Future<void> Function() onConfirm;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF1E8),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: const Color(0xFFE9A663)),
      ),
      child: Column(
        children: [
          const Icon(
            Icons.warning_amber_rounded,
            color: Color(0xFF9A4D17),
            size: 32,
          ),
          const SizedBox(height: 5),
          const Text(
            '¿Estás bien?',
            style: TextStyle(
              color: AppTheme.ink,
              fontSize: 18,
              fontWeight: FontWeight.w800,
            ),
          ),
          Text(
            'Se notificará al rescatista en $secondsRemaining s.',
            style: const TextStyle(color: AppTheme.ink),
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: FilledButton(
              onPressed: onConfirm,
              style: FilledButton.styleFrom(
                backgroundColor: AppTheme.forest,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 13),
              ),
              child: const Text('Estoy bien'),
            ),
          ),
        ],
      ),
    );
  }
}

class _InlineError extends StatelessWidget {
  const _InlineError({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Text(
      message,
      style: const TextStyle(color: Colors.red, fontSize: 13),
    );
  }
}

class _InlineStatus extends StatelessWidget {
  const _InlineStatus({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Text(
      message,
      style: TextStyle(
        color: AppTheme.ink.withValues(alpha: 0.72),
        fontSize: 12,
      ),
    );
  }
}
