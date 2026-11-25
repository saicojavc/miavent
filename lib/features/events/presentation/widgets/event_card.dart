import 'package:material_ui/material_ui.dart';
import 'package:miavent/core/geo/geohash.dart';
import 'package:miavent/core/theme/app_theme.dart';
import '../../domain/entities/event.dart';

class EventCard extends StatelessWidget {
  final Event event;
  final double? userLat;
  final double? userLng;
  final VoidCallback onTap;

  const EventCard({
    super.key,
    required this.event,
    this.userLat,
    this.userLng,
    required this.onTap,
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

  String _formatDate(DateTime dt) {
    final now = DateTime.now();
    final diff = dt.difference(now);

    String timeStr = '${dt.hour.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')}';
    if (diff.inDays == 0 && dt.day == now.day) {
      return 'Hoy $timeStr';
    } else if (diff.inDays <= 1 && dt.day == now.day + 1) {
      return 'Mañana $timeStr';
    } else {
      return '${dt.day}/${dt.month} $timeStr';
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

    return Card(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppSpacing.radiusMedium),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.space4),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Fila de metadatos superiores (Fecha/Hora + Badges)
              Row(
                children: [
                  Text(
                    _formatDate(event.startTime),
                    style: const TextStyle(
                      color: AppColors.accentPrimary,
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const Spacer(),
                  if (event.isFree)
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.space2,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.badgeFreeBg,
                        borderRadius: BorderRadius.circular(AppSpacing.radiusSmall),
                      ),
                      child: const Text(
                        'GRATIS',
                        style: TextStyle(
                          color: AppColors.badgeFreeText,
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 0.5,
                        ),
                      ),
                    ),
                  const SizedBox(width: AppSpacing.space2),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.space2,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.badgeSourceBg,
                      borderRadius: BorderRadius.circular(AppSpacing.radiusSmall),
                    ),
                    child: Text(
                      _formatSource(event.canonicalSource),
                      style: const TextStyle(
                        color: AppColors.badgeSourceText,
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.space2),

              // Título del evento
              Text(
                event.title,
                style: Theme.of(context).textTheme.titleMedium,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: AppSpacing.space2),

              // Ubicación y distancia
              Row(
                children: [
                  const Icon(
                    Icons.location_on_outlined,
                    size: 15,
                    color: AppColors.textMuted,
                  ),
                  const SizedBox(width: AppSpacing.space1),
                  Expanded(
                    child: Text(
                      event.venue.name,
                      style: Theme.of(context).textTheme.bodySmall,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  if (distMiles != null) ...[
                    const SizedBox(width: AppSpacing.space2),
                    Text(
                      '${distMiles.toStringAsFixed(1)} mi',
                      style: const TextStyle(
                        color: AppColors.textMuted,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ],
              ),

              // Indicador si fue deduplicado (múltiples fuentes encontradas)
              if (event.alternateSources.isNotEmpty) ...[
                const SizedBox(height: AppSpacing.space3),
                Row(
                  children: [
                    const Icon(
                      Icons.merge_type_rounded,
                      size: 14,
                      color: AppColors.accentPrimary,
                    ),
                    const SizedBox(width: AppSpacing.space1),
                    Text(
                      'Detectado también en ${event.alternateSources.length} fuente(s) más',
                      style: const TextStyle(
                        color: AppColors.accentPrimary,
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
