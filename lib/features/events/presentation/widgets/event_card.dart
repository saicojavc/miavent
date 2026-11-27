import 'package:material_ui/material_ui.dart';
import '../../../../core/domain/entities/event.dart';
import '../../../../core/domain/usecases/geohash.dart';
import '../../../../core/theme/app_theme.dart';

class EventCard extends StatelessWidget {
  final Event event;
  final VoidCallback onTap;
  final double? userLat;
  final double? userLng;

  const EventCard({
    super.key,
    required this.event,
    required this.onTap,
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

  String _formatDateBadge(DateTime dt) {
    const days = ['LUN', 'MAR', 'MIÉ', 'JUE', 'VIE', 'SÁB', 'DOM'];
    const months = ['ENE', 'FEB', 'MAR', 'ABR', 'MAY', 'JUN', 'JUL', 'AGO', 'SEP', 'OCT', 'NOV', 'DIC'];

    final dayName = days[(dt.weekday - 1).clamp(0, 6)];
    final monthName = months[(dt.month - 1).clamp(0, 11)];

    return '$dayName\n${dt.day}\n$monthName';
  }

  String _formatTime(DateTime dt) {
    final hour = dt.hour.toString().padLeft(2, '0');
    final minute = dt.minute.toString().padLeft(2, '0');
    return '$hour:$minute hs';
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

    return Container(
      decoration: BoxDecoration(
        color: AppColors.surfaceCard,
        borderRadius: BorderRadius.circular(AppSpacing.radiusCard),
        border: Border.all(color: AppColors.borderSubtle),
        boxShadow: const [
          BoxShadow(
            color: Color(0x22000000),
            blurRadius: 12,
            offset: Offset(0, 4),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 1. BANNER VISUAL CON GRADIENTE Y BADGES SUPERPUESTOS (Hero)
            SizedBox(
              height: 125,
              width: double.infinity,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  // Malla de gradiente visual
                  Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [c1, c2],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                    ),
                  ),

                  // Overlay oscuro sutil para alto contraste
                  Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          Colors.transparent,
                          AppColors.surfaceCard.withValues(alpha: 0.9),
                        ],
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                      ),
                    ),
                  ),

                  // Badge Calendario (Arriba Izquierda)
                  Positioned(
                    top: AppSpacing.space3,
                    left: AppSpacing.space3,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                      decoration: BoxDecoration(
                        color: const Color(0xCC0B0E14),
                        borderRadius: BorderRadius.circular(AppSpacing.radiusSmall),
                        border: Border.all(color: const Color(0x33FFFFFF)),
                      ),
                      child: Text(
                        _formatDateBadge(event.startTime),
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 10,
                          fontWeight: FontWeight.w900,
                          height: 1.1,
                        ),
                      ),
                    ),
                  ),

                  // Badges de Estado Gratis y Distancia (Arriba Derecha)
                  Positioned(
                    top: AppSpacing.space3,
                    right: AppSpacing.space3,
                    child: Row(
                      children: [
                        if (distMiles != null) ...[
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                            decoration: BoxDecoration(
                              color: const Color(0xCC0B0E14),
                              borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
                              border: Border.all(color: const Color(0x33FFFFFF)),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(
                                  Icons.near_me_rounded,
                                  size: 11,
                                  color: AppColors.accentCyan,
                                ),
                                const SizedBox(width: 3),
                                Text(
                                  '${distMiles.toStringAsFixed(1)} mi',
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 11,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: AppSpacing.space2),
                        ],
                        if (event.isFree)
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                            decoration: BoxDecoration(
                              color: AppColors.badgeFreeBg,
                              borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
                              border: Border.all(color: AppColors.badgeFreeBorder),
                            ),
                            child: const Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.bolt,
                                  size: 12,
                                  color: AppColors.badgeFreeText,
                                ),
                                SizedBox(width: 2),
                                Text(
                                  'GRATIS',
                                  style: TextStyle(
                                    color: AppColors.badgeFreeText,
                                    fontSize: 10,
                                    fontWeight: FontWeight.w900,
                                    letterSpacing: 0.5,
                                  ),
                                ),
                              ],
                            ),
                          ),
                      ],
                    ),
                  ),

                  // Chip de Categoría (Abajo Izquierda sobre el Hero)
                  Positioned(
                    bottom: AppSpacing.space2,
                    left: AppSpacing.space3,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: const Color(0xDD0B0E14),
                        borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
                      ),
                      child: Text(
                        event.category.toUpperCase(),
                        style: const TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: 9,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 0.5,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // 2. CUERPO DE DETALLES DEL EVENTO
            Padding(
              padding: const EdgeInsets.all(AppSpacing.space4),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Título principal
                  Text(
                    event.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w800,
                          letterSpacing: -0.2,
                        ),
                  ),
                  const SizedBox(height: AppSpacing.space2),

                  // Hora y Lugar
                  Row(
                    children: [
                      const Icon(
                        Icons.access_time_rounded,
                        size: 14,
                        color: AppColors.accentCoral,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        _formatTime(event.startTime),
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(width: 10),
                      const Text('•', style: TextStyle(color: AppColors.textMuted)),
                      const SizedBox(width: 10),
                      const Icon(
                        Icons.location_on_rounded,
                        size: 14,
                        color: AppColors.textMuted,
                      ),
                      const SizedBox(width: 4),
                      Expanded(
                        child: Text(
                          event.venue.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: AppColors.textSecondary,
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.space3),

                  // Pie con Fuente del Evento e Indicador de Match
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      // Badge de la Fuente Oficial (Eventbrite, Luma, Meetup)
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: _sourceColor(event.canonicalSource).withValues(alpha: 0.15),
                          borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
                          border: Border.all(
                            color: _sourceColor(event.canonicalSource).withValues(alpha: 0.3),
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              width: 6,
                              height: 6,
                              decoration: BoxDecoration(
                                color: _sourceColor(event.canonicalSource),
                                shape: BoxShape.circle,
                              ),
                            ),
                            const SizedBox(width: 5),
                            Text(
                              _formatSource(event.canonicalSource),
                              style: TextStyle(
                                color: _sourceColor(event.canonicalSource),
                                fontSize: 11,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ],
                        ),
                      ),

                      // Indicador de fuentes alternativas unificadas (Deduplicación)
                      if (event.alternateSources.isNotEmpty)
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                          decoration: BoxDecoration(
                            color: AppColors.accentIndigo.withValues(alpha: 0.15),
                            borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
                          ),
                          child: Row(
                            children: [
                              const Icon(
                                Icons.auto_awesome_rounded,
                                size: 11,
                                color: AppColors.accentIndigo,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                '+${event.alternateSources.length} coincidencias',
                                style: const TextStyle(
                                  color: AppColors.accentIndigo,
                                  fontSize: 10,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ],
                          ),
                        )
                      else
                        const Icon(
                          Icons.arrow_forward_rounded,
                          size: 16,
                          color: AppColors.textMuted,
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
