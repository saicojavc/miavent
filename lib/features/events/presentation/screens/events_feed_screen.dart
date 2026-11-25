import 'package:material_ui/material_ui.dart';
import 'package:miavent/core/theme/app_theme.dart';
import '../controllers/events_controller.dart';
import '../widgets/event_card.dart';
import '../widgets/state_views.dart';
import 'event_detail_screen.dart';

class EventsFeedScreen extends StatefulWidget {
  final EventsController controller;

  const EventsFeedScreen({super.key, required this.controller});

  @override
  State<EventsFeedScreen> createState() => _EventsFeedScreenState();
}

class _EventsFeedScreenState extends State<EventsFeedScreen> {
  @override
  void initState() {
    super.initState();
    widget.controller.loadEvents();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: widget.controller,
      builder: (context, _) {
        final ctrl = widget.controller;

        return Scaffold(
          appBar: AppBar(
            title: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Miavent · Miami'),
                Text(
                  'Planes comunitarios cerca de ${ctrl.userLocationName}',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            ),
            actions: [
              IconButton(
                tooltip: 'Actualizar',
                icon: const Icon(Icons.refresh_rounded),
                onPressed: () => ctrl.loadEvents(),
              ),
            ],
          ),
          body: Column(
            children: [
              if (ctrl.state == EventsFeedState.offline)
                const OfflineBannerView(),

              // Selector editorial de radio
              _buildFilterBar(ctrl),

              // Contenido según estado
              Expanded(
                child: _buildBody(ctrl),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildFilterBar(EventsController ctrl) {
    final radii = [
      {'label': '2 mi', 'val': 2.0},
      {'label': '5 mi', 'val': 5.0},
      {'label': '10 mi', 'val': 10.0},
      {'label': 'Todo Miami', 'val': null},
    ];

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.space4,
        vertical: AppSpacing.space2,
      ),
      decoration: const BoxDecoration(
        color: AppColors.surfaceDefault,
        border: Border(
          bottom: BorderSide(color: AppColors.borderSubtle, width: 1),
        ),
      ),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: [
            ...radii.map((r) {
              final val = r['val'] as double?;
              final isSelected = ctrl.radiusMiles == val;

              return Padding(
                padding: const EdgeInsets.only(right: AppSpacing.space2),
                child: SizedBox(
                  height: 36,
                  child: FilterChip(
                    label: Text(r['label'] as String),
                    selected: isSelected,
                    onSelected: (_) => ctrl.setRadius(val),
                    backgroundColor: AppColors.surfaceCard,
                    selectedColor: AppColors.accentPrimary.withValues(alpha: 0.15),
                    labelStyle: TextStyle(
                      color: isSelected
                          ? AppColors.accentPrimary
                          : AppColors.textPrimary,
                      fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                      fontSize: 12,
                    ),
                    side: BorderSide(
                      color: isSelected
                          ? AppColors.accentPrimary
                          : AppColors.borderSubtle,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
                    ),
                  ),
                ),
              );
            }),
            const SizedBox(width: AppSpacing.space2),
            SizedBox(
              height: 36,
              child: FilterChip(
                label: const Text('Solo Gratis'),
                selected: ctrl.freeOnly,
                onSelected: (_) => ctrl.toggleFreeOnly(),
                backgroundColor: AppColors.surfaceCard,
                selectedColor: AppColors.badgeFreeBg,
                labelStyle: TextStyle(
                  color: ctrl.freeOnly
                      ? AppColors.badgeFreeText
                      : AppColors.textPrimary,
                  fontWeight: ctrl.freeOnly ? FontWeight.w700 : FontWeight.w500,
                  fontSize: 12,
                ),
                side: BorderSide(
                  color: ctrl.freeOnly
                      ? AppColors.badgeFreeText
                      : AppColors.borderSubtle,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBody(EventsController ctrl) {
    switch (ctrl.state) {
      case EventsFeedState.initial:
      case EventsFeedState.loading:
        return const LoadingSkeletonView();

      case EventsFeedState.empty:
        return EmptyStateView(
          onExpandRadius: () => ctrl.setRadius(10.0),
        );

      case EventsFeedState.error:
        return ErrorStateView(
          message: ctrl.errorMessage ?? 'Ocurrió un error inesperado.',
          onRetry: () => ctrl.loadEvents(),
        );

      case EventsFeedState.success:
      case EventsFeedState.offline:
        return RefreshIndicator(
          onRefresh: () => ctrl.loadEvents(),
          color: AppColors.accentPrimary,
          child: ListView.separated(
            padding: const EdgeInsets.all(AppSpacing.space4),
            itemCount: ctrl.events.length,
            separatorBuilder: (_, _) =>
                const SizedBox(height: AppSpacing.space3),
            itemBuilder: (context, index) {
              final ev = ctrl.events[index];
              return EventCard(
                event: ev,
                userLat: ctrl.userLatitude,
                userLng: ctrl.userLongitude,
                onTap: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => EventDetailScreen(
                        event: ev,
                        userLat: ctrl.userLatitude,
                        userLng: ctrl.userLongitude,
                      ),
                    ),
                  );
                },
              );
            },
          ),
        );
    }
  }
}
