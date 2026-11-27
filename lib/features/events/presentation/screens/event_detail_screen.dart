import 'package:material_ui/material_ui.dart';
import 'package:miavent/core/domain/usecases/geohash.dart';
import 'package:miavent/core/theme/app_theme.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../../core/domain/entities/event.dart';

class EventDetailScreen extends StatelessWidget {
  final Event event;
  final double? userLat;
  final double? userLng;

  const EventDetailScreen({
    super.key,
    required this.event,
    this.userLat,
    this.userLng,
  });

  String _formatSource(EventSource source) {
    switch (source) {
      case EventSource.eventbrite:
        return 'Eventbrite';
      case EventSource.luma:
        return 'Luma';
      case EventSource.meetup:
        return 'Meetup';
      case EventSource.manual:
        return 'Comunidad';
    }
  }

  Color _sourceColor(EventSource source) {
    switch (source) {
      case EventSource.eventbrite:
        return AppColors.sourceEventbrite;
      case EventSource.luma:
        return AppColors.sourceLuma;
      case EventSource.meetup:
        return AppColors.sourceMeetup;
      case EventSource.manual:
        return AppColors.accentCyan;
    }
  }

  String _fallbackUrlForSource(EventSource source) {
    switch (source) {
      case EventSource.eventbrite:
        return 'https://www.eventbrite.com/d/fl--miami/free--events/';
      case EventSource.luma:
        return 'https://lu.ma/miami';
      case EventSource.meetup:
        return 'https://www.meetup.com/find/us--fl--miami/';
      case EventSource.manual:
        return 'https://events.miamibeachfl.gov/events/';
    }
  }

  String _formatFullDate(DateTime dt) {
    const days = ['Lunes', 'Martes', 'Miércoles', 'Jueves', 'Viernes', 'Sábado', 'Domingo'];
    const months = ['Enero', 'Febrero', 'Marzo', 'Abril', 'Mayo', 'Junio', 'Julio', 'Agosto', 'Septiembre', 'Octubre', 'Noviembre', 'Diciembre'];

    final dayName = days[(dt.weekday - 1).clamp(0, 6)];
    final monthName = months[(dt.month - 1).clamp(0, 11)];
    final time = '${dt.hour.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')}';

    return '$dayName, ${dt.day} de $monthName · $time hs';
  }

  Future<void> _openUrl(BuildContext context, String urlString, [EventSource? source]) async {
    final targetUrl = urlString.isNotEmpty
        ? urlString
        : (source != null ? _fallbackUrlForSource(source) : 'https://events.miamibeachfl.gov/events/');

    final Uri uri = Uri.parse(targetUrl);
    try {
      final bool launched = await launchUrl(uri, mode: LaunchMode.externalApplication);
      if (!launched) {
        final fallbackUri = Uri.parse(source != null ? _fallbackUrlForSource(source) : 'https://events.miamibeachfl.gov/events/');
        await launchUrl(fallbackUri, mode: LaunchMode.externalApplication);
      }
    } catch (_) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Abriendo fuente oficial: $targetUrl'),
            backgroundColor: AppColors.surfaceElevated,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    double? distMiles;
    if (userLat != null && userLng != null) {
      distMiles = Geohash.distanceInMiles(
        userLat!,
        userLng!,
        event.venue.latitude,
        event.venue.longitude,
      );
    }

    final c1 = Color(event.gradientColors[0]);
    final c2 = Color(event.gradientColors.length > 1 ? event.gradientColors[1] : event.gradientColors[0]);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 900),
          child: CustomScrollView(
            slivers: [
              // 1. SLIVER APP BAR CON HERO BANNER
              SliverAppBar(
                expandedHeight: 240,
                pinned: true,
                backgroundColor: AppColors.surfaceCard,
                elevation: 0,
                leading: Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: CircleAvatar(
                    backgroundColor: const Color(0xAA0B0E14),
                    child: IconButton(
                      icon: const Icon(Icons.arrow_back_rounded, color: Colors.white, size: 20),
                      onPressed: () => Navigator.of(context).pop(),
                    ),
                  ),
                ),
                actions: [
                  Padding(
                    padding: const EdgeInsets.only(right: 8.0),
                    child: CircleAvatar(
                      backgroundColor: const Color(0xAA0B0E14),
                      child: IconButton(
                        icon: const Icon(Icons.share_outlined, color: Colors.white, size: 19),
                        onPressed: () {
                          _openUrl(context, event.sourceUrl, event.canonicalSource);
                        },
                      ),
                    ),
                  ),
                ],
                flexibleSpace: FlexibleSpaceBar(
                  background: Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [c1, c2],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                    ),
                    child: Stack(
                      children: [
                        // Gradiente inferior oscuro para suavizar transición
                        Positioned.fill(
                          child: Container(
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                colors: [
                                  Colors.transparent,
                                  AppColors.background.withValues(alpha: 0.8),
                                  AppColors.background,
                                ],
                                begin: Alignment.topCenter,
                                end: Alignment.bottomCenter,
                              ),
                            ),
                          ),
                        ),

                        // Badges flotantes en el hero
                        Positioned(
                          left: AppSpacing.space4,
                          bottom: AppSpacing.space4,
                          child: Row(
                            children: [
                              if (event.isFree) ...[
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                                  decoration: BoxDecoration(
                                    color: AppColors.badgeFreeBg,
                                    borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
                                    border: Border.all(color: AppColors.badgeFreeBorder),
                                  ),
                                  child: const Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(Icons.bolt, size: 13, color: AppColors.badgeFreeText),
                                      SizedBox(width: 4),
                                      Text(
                                        '100% GRATIS',
                                        style: TextStyle(
                                          color: AppColors.badgeFreeText,
                                          fontSize: 11,
                                          fontWeight: FontWeight.w900,
                                          letterSpacing: 0.5,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(width: AppSpacing.space2),
                              ],
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                                decoration: BoxDecoration(
                                  color: const Color(0xAA0B0E14),
                                  borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
                                  border: Border.all(color: const Color(0x33FFFFFF)),
                                ),
                                child: Text(
                                  event.category.toUpperCase(),
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 11,
                                    fontWeight: FontWeight.w800,
                                    letterSpacing: 0.6,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),

              // 2. CONTENIDO PRINCIPAL RESPONSIVO
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.space4,
                    AppSpacing.space2,
                    AppSpacing.space4,
                    100, // Espacio para el botón flotante inferior
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Título principal de gran peso
                      Text(
                        event.title,
                        style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                              fontWeight: FontWeight.w900,
                            ),
                      ),
                      const SizedBox(height: AppSpacing.space4),

                      // TARJETA DE FECHA Y HORA
                      Container(
                        padding: const EdgeInsets.all(AppSpacing.space4),
                        decoration: BoxDecoration(
                          color: AppColors.surfaceCard,
                          borderRadius: BorderRadius.circular(AppSpacing.radiusCard),
                          border: Border.all(color: AppColors.borderSubtle),
                        ),
                        child: Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: AppColors.accentCoral.withValues(alpha: 0.15),
                                borderRadius: BorderRadius.circular(AppSpacing.radiusMedium),
                              ),
                              child: const Icon(
                                Icons.calendar_today_rounded,
                                color: AppColors.accentCoral,
                                size: 22,
                              ),
                            ),
                            const SizedBox(width: AppSpacing.space3),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    _formatFullDate(event.startTime),
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 14,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    event.endTime != null
                                        ? 'Finaliza a las ${event.endTime!.hour.toString().padLeft(2, '0')}:${event.endTime!.minute.toString().padLeft(2, '0')} hs'
                                        : 'Duración aprox. 3 horas',
                                    style: const TextStyle(
                                      color: AppColors.textMuted,
                                      fontSize: 12,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: AppSpacing.space3),

                      // TARJETA DE LUGAR Y DIRECCIÓN
                      Container(
                        padding: const EdgeInsets.all(AppSpacing.space4),
                        decoration: BoxDecoration(
                          color: AppColors.surfaceCard,
                          borderRadius: BorderRadius.circular(AppSpacing.radiusCard),
                          border: Border.all(color: AppColors.borderSubtle),
                        ),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: AppColors.accentCyan.withValues(alpha: 0.15),
                                borderRadius: BorderRadius.circular(AppSpacing.radiusMedium),
                              ),
                              child: const Icon(
                                Icons.location_on_rounded,
                                color: AppColors.accentCyan,
                                size: 22,
                              ),
                            ),
                            const SizedBox(width: AppSpacing.space3),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    event.venue.name,
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 14,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    event.venue.address,
                                    style: const TextStyle(
                                      color: AppColors.textSecondary,
                                      fontSize: 13,
                                    ),
                                  ),
                                  if (distMiles != null) ...[
                                    const SizedBox(height: 6),
                                    Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                      decoration: BoxDecoration(
                                        color: AppColors.surfaceElevated,
                                        borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
                                      ),
                                      child: Text(
                                        'Aprox. a ${distMiles.toStringAsFixed(1)} millas de tu ubicación',
                                        style: const TextStyle(
                                          color: AppColors.accentCyan,
                                          fontSize: 11,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: AppSpacing.space6),

                      // DESCRIPCIÓN DEL EVENTO
                      const Text(
                        'Sobre esta experiencia',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.space2),
                      Text(
                        event.description,
                        style: const TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: 15,
                          height: 1.6,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.space6),

                      // FUENTES AGREGADAS / DEDUPLICACIÓN
                      if (event.alternateSources.isNotEmpty) ...[
                        Container(
                          padding: const EdgeInsets.all(AppSpacing.space4),
                          decoration: BoxDecoration(
                            color: AppColors.accentIndigo.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(AppSpacing.radiusCard),
                            border: Border.all(
                              color: AppColors.accentIndigo.withValues(alpha: 0.3),
                            ),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Row(
                                children: [
                                  Icon(Icons.auto_awesome_rounded, color: AppColors.accentIndigo, size: 18),
                                  SizedBox(width: 8),
                                  Text(
                                    'Detección inteligente de duplicados',
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 13,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: AppSpacing.space2),
                              const Text(
                                'Miavent identificó que este evento se anunció en múltiples plataformas y fusionó la información para ahorrarte tiempo:',
                                style: TextStyle(color: AppColors.textSecondary, fontSize: 12),
                              ),
                              const SizedBox(height: AppSpacing.space3),
                              ...event.alternateSources.map((alt) => Padding(
                                    padding: const EdgeInsets.only(bottom: 6),
                                    child: InkWell(
                                      onTap: () => _openUrl(context, alt.url, alt.source),
                                      borderRadius: BorderRadius.circular(4),
                                      child: Row(
                                        children: [
                                          Container(
                                            width: 6,
                                            height: 6,
                                            decoration: BoxDecoration(
                                              color: _sourceColor(alt.source),
                                              shape: BoxShape.circle,
                                            ),
                                          ),
                                          const SizedBox(width: 8),
                                          Expanded(
                                            child: Text(
                                              'Coincidencia con ${_formatSource(alt.source)}: "${alt.originalTitle}" (${(alt.matchScore * 100).toInt()}% match)',
                                              style: const TextStyle(
                                                color: Colors.white,
                                                fontSize: 12,
                                                fontWeight: FontWeight.w600,
                                                decoration: TextDecoration.underline,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  )),
                            ],
                          ),
                        ),
                        const SizedBox(height: AppSpacing.space6),
                      ],

                      // AVISO TRANSPARENTE
                      Center(
                        child: Container(
                          padding: const EdgeInsets.all(AppSpacing.space3),
                          decoration: BoxDecoration(
                            color: AppColors.surfaceElevated,
                            borderRadius: BorderRadius.circular(AppSpacing.radiusMedium),
                          ),
                          child: const Text(
                            'Miavent agrega contenido público de la comunidad de Miami.\nLa reserva y control de cupos se realiza en el sitio oficial.',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: AppColors.textMuted,
                              fontSize: 11,
                              height: 1.4,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),

      // 3. BOTÓN FLOTANTE INFERIOR DE ACCIÓN DIRECTA CENTRADO RESPONSIVAMENTE
      bottomSheet: Container(
        padding: const EdgeInsets.all(AppSpacing.space4),
        decoration: BoxDecoration(
          color: AppColors.surfaceCard.withValues(alpha: 0.95),
          border: const Border(
            top: BorderSide(color: AppColors.borderSubtle),
          ),
        ),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 600),
            child: SizedBox(
              width: double.infinity,
              height: 52,
              child: ElevatedButton(
                onPressed: () => _openUrl(context, event.sourceUrl, event.canonicalSource),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.accentCoral,
                  foregroundColor: Colors.white,
                  elevation: 4,
                  shadowColor: AppColors.accentCoral.withValues(alpha: 0.4),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
                  ),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      'Reservar gratis en ${_formatSource(event.canonicalSource)}',
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -0.2,
                      ),
                    ),
                    const SizedBox(width: 8),
                    const Icon(Icons.arrow_outward_rounded, size: 18),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
