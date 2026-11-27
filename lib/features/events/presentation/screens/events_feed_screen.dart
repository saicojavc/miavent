import 'package:material_ui/material_ui.dart';
import 'package:miavent/core/theme/app_theme.dart';
import 'package:miavent/features/subscription/presentation/widgets/subscription_modal.dart';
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
  final TextEditingController _searchController = TextEditingController();

  final List<Map<String, String>> _categories = const [
    {'label': '🔥 Todos', 'val': 'Todos'},
    {'label': '🎷 Música & Cultura', 'val': 'Música & Cultura'},
    {'label': '🏛️ Gobierno & Ciudad', 'val': 'Gobierno & Ciudad'},
    {'label': '👥 Comunidad & Bienestar', 'val': 'Comunidad & Bienestar'},
    {'label': '🎉 Festivales & Fiestas', 'val': 'Festivales & Fiestas'},
    {'label': '🌱 Mercados & Gastro', 'val': 'Mercados & Gastro'},
  ];

  @override
  void initState() {
    super.initState();
    widget.controller.loadEvents();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: widget.controller,
      builder: (context, _) {
        final ctrl = widget.controller;

        return Scaffold(
          backgroundColor: AppColors.background,
          body: SafeArea(
            child: LayoutBuilder(
              builder: (context, constraints) {
                final screenWidth = constraints.maxWidth;
                final isDesktop = screenWidth >= 1000;
                final isTablet = screenWidth >= 600 && screenWidth < 1000;

                return Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 1200),
                    child: Column(
                      children: [
                        if (ctrl.state == EventsFeedState.offline)
                          const OfflineBannerView(),

                        // 1. CABECERA MODERNA CON MARCA Y ESTADO EN VIVO
                        _buildHeader(ctrl),

                        // 2. BARRA DE BÚSQUEDA INTERACTIVA
                        _buildSearchBar(ctrl),

                        // 3. CHIPS DE CATEGORÍAS (Scroll horizontal)
                        _buildCategoryChips(ctrl),

                        // 4. BANDA DE CONTROL DE RADIO Y PRECIO
                        _buildDistanceFilterBar(ctrl),

                        // 5. FEED DE TARJETAS RESPONSIVO
                        Expanded(
                          child: _buildBody(ctrl, isDesktop, isTablet, screenWidth),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        );
      },
    );
  }

  Widget _buildHeader(EventsController ctrl) {
    return Container(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.space4,
        AppSpacing.space4,
        AppSpacing.space4,
        AppSpacing.space2,
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Text(
                    'MIAVENT',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 24,
                      fontWeight: FontWeight.w900,
                      letterSpacing: -0.5,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.space2),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [AppColors.accentCoral, AppColors.accentIndigo],
                      ),
                      borderRadius: BorderRadius.circular(AppSpacing.radiusSmall),
                    ),
                    child: const Text(
                      'MIAMI',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 10,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 1.0,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 3),
              Row(
                children: [
                  Container(
                    width: 7,
                    height: 7,
                    decoration: const BoxDecoration(
                      color: AppColors.badgeFreeText,
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 6),
                  Text(
                    '${ctrl.userLocationName} • ${ctrl.events.length} planes disponibles',
                    style: const TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ],
          ),

          // Botones de acción (Suscripción al boletín + Refresco)
          Row(
            children: [
              Container(
                decoration: BoxDecoration(
                  color: AppColors.surfaceElevated,
                  borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
                  border: Border.all(color: AppColors.borderSubtle),
                ),
                child: IconButton(
                  tooltip: 'Suscribirse al boletín semanal',
                  icon: const Icon(Icons.notifications_active_rounded, color: AppColors.accentCoral, size: 20),
                  onPressed: () => SubscriptionModal.show(context),
                ),
              ),
              const SizedBox(width: 8),
              Container(
                decoration: BoxDecoration(
                  color: AppColors.surfaceElevated,
                  borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
                  border: Border.all(color: AppColors.borderSubtle),
                ),
                child: IconButton(
                  tooltip: 'Actualizar eventos',
                  icon: const Icon(Icons.refresh_rounded, color: Colors.white, size: 20),
                  onPressed: () => ctrl.loadEvents(),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSearchBar(EventsController ctrl) {
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.space4,
        vertical: AppSpacing.space2,
      ),
      child: Container(
        height: 48,
        decoration: BoxDecoration(
          color: AppColors.surfaceInput,
          borderRadius: BorderRadius.circular(AppSpacing.radiusCard),
          border: Border.all(color: AppColors.borderSubtle),
        ),
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.space3),
        child: Row(
          children: [
            const Icon(Icons.search_rounded, color: AppColors.textMuted, size: 22),
            const SizedBox(width: AppSpacing.space2),
            Expanded(
              child: TextField(
                controller: _searchController,
                onChanged: (val) => ctrl.setSearchQuery(val),
                style: const TextStyle(color: Colors.white, fontSize: 14),
                decoration: InputDecoration(
                  hintText: 'Buscar mercados, cultura, festivales...',
                  hintStyle: const TextStyle(color: AppColors.textMuted, fontSize: 14),
                  border: InputBorder.none,
                  isDense: true,
                  suffixIcon: ctrl.searchQuery.isNotEmpty
                      ? IconButton(
                          icon: const Icon(Icons.close_rounded, size: 18, color: AppColors.textMuted),
                          onPressed: () {
                            _searchController.clear();
                            ctrl.setSearchQuery('');
                          },
                        )
                      : null,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCategoryChips(EventsController ctrl) {
    return SizedBox(
      height: 44,
      child: ListView.separated(
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.space4),
        scrollDirection: Axis.horizontal,
        itemCount: _categories.length,
        separatorBuilder: (_, _) => const SizedBox(width: AppSpacing.space2),
        itemBuilder: (context, index) {
          final cat = _categories[index];
          final val = cat['val']!;
          final isSelected = (ctrl.selectedCategory == null && val == 'Todos') ||
              ctrl.selectedCategory == val;

          return Center(
            child: InkWell(
              onTap: () => ctrl.selectCategory(val == 'Todos' ? null : val),
              borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 150),
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                decoration: BoxDecoration(
                  color: isSelected ? AppColors.accentCoral : AppColors.surfaceElevated,
                  borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
                  border: Border.all(
                    color: isSelected ? AppColors.accentCoral : AppColors.borderSubtle,
                  ),
                ),
                child: Text(
                  cat['label']!,
                  style: TextStyle(
                    color: isSelected ? Colors.white : AppColors.textSecondary,
                    fontWeight: isSelected ? FontWeight.w800 : FontWeight.w600,
                    fontSize: 12,
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildDistanceFilterBar(EventsController ctrl) {
    final radii = [
      {'label': '2 mi', 'val': 2.0},
      {'label': '5 mi', 'val': 5.0},
      {'label': '10 mi', 'val': 10.0},
      {'label': 'Todo Miami', 'val': null},
    ];

    return Container(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.space4,
        AppSpacing.space2,
        AppSpacing.space4,
        AppSpacing.space3,
      ),
      child: Row(
        children: [
          // Radio en pills
          Expanded(
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: radii.map((r) {
                  final val = r['val'] as double?;
                  final isSelected = ctrl.radiusMiles == val;

                  return Padding(
                    padding: const EdgeInsets.only(right: AppSpacing.space2),
                    child: InkWell(
                      onTap: () => ctrl.setRadius(val),
                      borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                        decoration: BoxDecoration(
                          color: isSelected
                              ? AppColors.surfaceElevated
                              : Colors.transparent,
                          borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
                          border: Border.all(
                            color: isSelected
                                ? AppColors.accentCyan
                                : AppColors.borderSubtle,
                          ),
                        ),
                        child: Text(
                          r['label'] as String,
                          style: TextStyle(
                            color: isSelected ? AppColors.accentCyan : AppColors.textMuted,
                            fontWeight: isSelected ? FontWeight.w800 : FontWeight.w600,
                            fontSize: 11,
                          ),
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),
          ),

          // Switch Solo Gratis
          InkWell(
            onTap: () => ctrl.toggleFreeOnly(),
            borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: ctrl.freeOnly ? AppColors.badgeFreeBg : AppColors.surfaceElevated,
                borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
                border: Border.all(
                  color: ctrl.freeOnly ? AppColors.badgeFreeBorder : AppColors.borderSubtle,
                ),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.bolt_rounded,
                    size: 13,
                    color: ctrl.freeOnly ? AppColors.badgeFreeText : AppColors.textMuted,
                  ),
                  const SizedBox(width: 3),
                  Text(
                    'Solo Gratis',
                    style: TextStyle(
                      color: ctrl.freeOnly ? AppColors.badgeFreeText : AppColors.textMuted,
                      fontWeight: FontWeight.w800,
                      fontSize: 11,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBody(EventsController ctrl, bool isDesktop, bool isTablet, double screenWidth) {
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
          color: AppColors.accentCoral,
          backgroundColor: AppColors.surfaceCard,
          child: (isDesktop || isTablet)
              ? GridView.builder(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.space4,
                    0,
                    AppSpacing.space4,
                    AppSpacing.space6,
                  ),
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: isDesktop ? 3 : 2,
                    crossAxisSpacing: AppSpacing.space4,
                    mainAxisSpacing: AppSpacing.space4,
                    mainAxisExtent: 310,
                  ),
                  itemCount: ctrl.events.length,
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
                )
              : ListView.separated(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.space4,
                    0,
                    AppSpacing.space4,
                    AppSpacing.space6,
                  ),
                  itemCount: ctrl.events.length,
                  separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.space4),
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
