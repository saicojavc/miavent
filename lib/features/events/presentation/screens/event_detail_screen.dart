import 'package:material_ui/material_ui.dart';
import 'package:miavent/core/geo/geohash.dart';
import 'package:miavent/core/theme/app_theme.dart';
import '../../domain/entities/event.dart';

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

    return Scaffold(
      appBar: AppBar(
        title: const Text('Detalle de evento'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.space4),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Badges
            Row(
              children: [
                if (event.isFree) ...[
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.space2,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.badgeFreeBg,
                      borderRadius: BorderRadius.circular(AppSpacing.radiusSmall),
                    ),
                    child: const Text(
                      'GRATIS',
                      style: TextStyle(
                        color: AppColors.badgeFreeText,
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.5,
                      ),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.space2),
                ],
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.space2,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.badgeSourceBg,
                    borderRadius: BorderRadius.circular(AppSpacing.radiusSmall),
                  ),
                  child: Text(
                    'Fuente: ${_formatSource(event.canonicalSource)}',
                    style: const TextStyle(
                      color: AppColors.badgeSourceText,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.space3),

            // Título
            Text(
              event.title,
              style: Theme.of(context).textTheme.headlineMedium,
            ),
            const SizedBox(height: AppSpacing.space4),

            // Cuadro de fecha y lugar
            Container(
              padding: const EdgeInsets.all(AppSpacing.space4),
              decoration: BoxDecoration(
                color: AppColors.surfaceCard,
                borderRadius: BorderRadius.circular(AppSpacing.radiusMedium),
                border: Border.all(color: AppColors.borderSubtle),
              ),
              child: Column(
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Icon(Icons.schedule, size: 20, color: AppColors.accentPrimary),
                      const SizedBox(width: AppSpacing.space3),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '${event.startTime.day}/${event.startTime.month}/${event.startTime.year} a las ${event.startTime.hour.toString().padLeft(2, '0')}:${event.startTime.minute.toString().padLeft(2, '0')}',
                              style: const TextStyle(fontWeight: FontWeight.w600),
                            ),
                            if (event.endTime != null)
                              Text(
                                'Finaliza: ${event.endTime!.hour.toString().padLeft(2, '0')}:${event.endTime!.minute.toString().padLeft(2, '0')}',
                                style: Theme.of(context).textTheme.bodySmall,
                              ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const Divider(height: AppSpacing.space6, color: AppColors.borderSubtle),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Icon(Icons.place_outlined, size: 20, color: AppColors.accentPrimary),
                      const SizedBox(width: AppSpacing.space3),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              event.venue.name,
                              style: const TextStyle(fontWeight: FontWeight.w600),
                            ),
                            Text(
                              event.venue.address,
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                            if (distMiles != null) ...[
                              const SizedBox(height: 4),
                              Text(
                                'Aprox. a ${distMiles.toStringAsFixed(1)} millas de tu ubicación',
                                style: const TextStyle(
                                  color: AppColors.accentPrimary,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.space6),

            // Descripción editorial
            Text(
              'Sobre este evento',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: AppSpacing.space2),
            Text(
              event.description,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const SizedBox(height: AppSpacing.space6),

            // Fuentes deduplicadas
            if (event.alternateSources.isNotEmpty) ...[
              Text(
                'Fuentes agregadas',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: AppSpacing.space2),
              ...event.alternateSources.map((alt) => Container(
                    margin: const EdgeInsets.only(bottom: AppSpacing.space2),
                    padding: const EdgeInsets.all(AppSpacing.space3),
                    decoration: BoxDecoration(
                      color: AppColors.surfaceCard,
                      borderRadius: BorderRadius.circular(AppSpacing.radiusSmall),
                      border: Border.all(color: AppColors.borderSubtle),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.check_circle_outline, size: 16, color: AppColors.accentPrimary),
                        const SizedBox(width: AppSpacing.space2),
                        Expanded(
                          child: Text(
                            '${_formatSource(alt.source)}: "${alt.originalTitle}" (${(alt.matchScore * 100).toInt()}% coincidencia)',
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                        ),
                      ],
                    ),
                  )),
              const SizedBox(height: AppSpacing.space6),
            ],

            // Botón principal de enlace a la fuente original (Mínimo 48dp de altura garantizado)
            SizedBox(
              width: double.infinity,
              height: AppSpacing.minTouchTarget,
              child: ElevatedButton.icon(
                onPressed: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('Abriendo enlace original en ${event.sourceUrl}'),
                      duration: const Duration(seconds: 2),
                    ),
                  );
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.accentPrimary,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(AppSpacing.radiusMedium),
                  ),
                ),
                icon: const Icon(Icons.open_in_new, size: 18),
                label: Text(
                  'Ver evento original en ${_formatSource(event.canonicalSource)}',
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.space3),
            const Center(
              child: Text(
                'Miavent es un motor de descubrimiento público.\nEl registro y entradas pertenecen a la plataforma emisora.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: AppColors.textMuted,
                  fontSize: 11,
                  height: 1.4,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
