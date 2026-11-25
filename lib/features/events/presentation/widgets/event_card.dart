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

  String _monthName(int month) {
    const months = ['ENE', 'FEB', 'MAR', 'ABR', 'MAY', 'JUN', 'JUL', 'AGO', 'SEP', 'OCT', 'NOV', 'DIC'];
    return months[(month - 1).clamp(0, 11)];
  }

  String _dayOfWeek(int weekday) {
    const days = ['LUN', 'MAR', 'MIÉ', 'JUE', 'VIE', 'SÁB', 'DOM'];
    return days[(weekday - 1).clamp(0, 6)];
  }

  String _formatTime(DateTime dt) {
    return '${dt.hour.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')}';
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
        border: Border.all(color: AppColors.borderSubtle, width: 1),
        boxShadow: const [
          BoxShadow(
            color: Color(0x28000000),
            blurRadius: 14,
            offset: Offset(0, 4),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          splashColor: AppColors.accentCoral.withValues(alpha: 0.1),
          highlightColor: Colors.white.withValues(alpha: 0.05),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 1. HERO BANNER VISUAL (Estilo Luma / DICE 2026)
              Container(
                height: 110,
                width: double.infinity,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [c1, c2],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                ),
                padding: const EdgeInsets.all(AppSpacing.space3),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    // Fila superior: Fecha en tile de cristal + Badge "GRATIS"
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Bloque de fecha tipo calendario moderno
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                          decoration: BoxDecoration(
                            color: const Color(0xAA0B0E14),
                            borderRadius: BorderRadius.circular(AppSpacing.radiusMedium),
                            border: Border.all(color: const Color(0x44FFFFFF), width: 1),
                          ),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                _dayOfWeek(event.startTime.weekday),
                                style: const TextStyle(
                                  color: AppColors.textSecondary,
                                  fontSize: 10,
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: 0.5,
                                ),
                              ),
                              Text(
                                '${event.startTime.day}',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 18,
                                  fontWeight: FontWeight.w900,
                                  height: 1.1,
                                ),
                              ),
                              Text(
                                _monthName(event.startTime.month),
                                style: const TextStyle(
                                  color: AppColors.accentCoral,
                                  fontSize: 9,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ],
                          ),
                        ),

                        // Badges superiores: "GRATIS" + Distancia
                        Row(
                          children: [
                            if (distMiles != null) ...[
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
                                decoration: BoxDecoration(
                                  color: const Color(0xAA0B0E14),
                                  borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
                                  border: Border.all(color: const Color(0x33FFFFFF)),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    const Icon(Icons.near_me_rounded, size: 11, color: AppColors.accentCyan),
                                    const SizedBox(width: 4),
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
                                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                                decoration: BoxDecoration(
                                  color: AppColors.badgeFreeBg,
                                  borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
                                  border: Border.all(color: AppColors.badgeFreeBorder, width: 1),
                                ),
                                child: const Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(Icons.bolt, size: 13, color: AppColors.badgeFreeText),
                                    SizedBox(width: 3),
                                    Text(
                                      'GRATIS',
                                      style: TextStyle(
                                        color: AppColors.badgeFreeText,
                                        fontSize: 11,
                                        fontWeight: FontWeight.w900,
                                        letterSpacing: 0.8,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                          ],
                        ),
                      ],
                    ),

                    // Fila inferior del banner: Categoría en pill glass
                    Align(
                      alignment: Alignment.bottomLeft,
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: const Color(0x99000000),
                          borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
                        ),
                        child: Text(
                          event.category.toUpperCase(),
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 10,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 0.8,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              // 2. CONTENIDO PRINCIPAL DE LA TARJETA
              Padding(
                padding: const EdgeInsets.all(AppSpacing.space4),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Título moderno con gran jerarquía
                    Text(
                      event.title,
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.w800,
                            fontSize: 18,
                            letterSpacing: -0.3,
                          ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: AppSpacing.space3),

                    // Horario y Venue
                    Row(
                      children: [
                        const Icon(Icons.schedule_rounded, size: 14, color: AppColors.accentCoral),
                        const SizedBox(width: AppSpacing.space1),
                        Text(
                          '${_formatTime(event.startTime)} hs',
                          style: const TextStyle(
                            color: AppColors.textPrimary,
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(width: AppSpacing.space3),
                        const Text('•', style: TextStyle(color: AppColors.textMuted)),
                        const SizedBox(width: AppSpacing.space3),
                        const Icon(Icons.place_outlined, size: 14, color: AppColors.textSecondary),
                        const SizedBox(width: AppSpacing.space1),
                        Expanded(
                          child: Text(
                            event.venue.name,
                            style: const TextStyle(
                              color: AppColors.textSecondary,
                              fontSize: 13,
                              fontWeight: FontWeight.w500,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.space3),

                    // Fila de metadatos y fuente emisora
                    Row(
                      children: [
                        // Pill de fuente con color de marca
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color: AppColors.surfaceElevated,
                            borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
                            border: Border.all(color: AppColors.borderSubtle),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Container(
                                width: 7,
                                height: 7,
                                decoration: BoxDecoration(
                                  color: _sourceColor(event.canonicalSource),
                                  shape: BoxShape.circle,
                                ),
                              ),
                              const SizedBox(width: 6),
                              Text(
                                _formatSource(event.canonicalSource),
                                style: const TextStyle(
                                  color: AppColors.textPrimary,
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ],
                          ),
                        ),

                        // Si fue deduplicado (múltiples fuentes encontradas)
                        if (event.alternateSources.isNotEmpty) ...[
                          const SizedBox(width: AppSpacing.space2),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                            decoration: BoxDecoration(
                              color: AppColors.accentIndigo.withValues(alpha: 0.15),
                              borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
                              border: Border.all(
                                color: AppColors.accentIndigo.withValues(alpha: 0.4),
                              ),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(Icons.link_rounded, size: 12, color: AppColors.accentIndigo),
                                const SizedBox(width: 4),
                                Text(
                                  '+${event.alternateSources.length} fuente coincidente',
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 10,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],

                        const Spacer(),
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
      ),
    );
  }
}
