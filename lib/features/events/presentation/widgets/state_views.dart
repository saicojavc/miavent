import 'package:material_ui/material_ui.dart';
import 'package:miavent/core/theme/app_theme.dart';

/// Vista de estado VACÍO moderna
class EmptyStateView extends StatelessWidget {
  final VoidCallback onExpandRadius;

  const EmptyStateView({super.key, required this.onExpandRadius});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.space6),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: AppColors.surfaceElevated,
                shape: BoxShape.circle,
                border: Border.all(color: AppColors.borderSubtle),
              ),
              child: const Icon(
                Icons.radar_rounded,
                size: 40,
                color: AppColors.accentCyan,
              ),
            ),
            const SizedBox(height: AppSpacing.space4),
            const Text(
              'Sin eventos en este radio',
              style: TextStyle(
                color: Colors.white,
                fontSize: 18,
                fontWeight: FontWeight.w800,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppSpacing.space2),
            const Text(
              'No encontramos eventos gratuitos con los filtros actuales en este radio.',
              style: TextStyle(
                color: AppColors.textSecondary,
                fontSize: 13,
                height: 1.4,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppSpacing.space5),
            SizedBox(
              height: 44,
              child: ElevatedButton.icon(
                onPressed: onExpandRadius,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.surfaceElevated,
                  foregroundColor: AppColors.accentCyan,
                  elevation: 0,
                  side: const BorderSide(color: AppColors.accentCyan),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
                  ),
                ),
                icon: const Icon(Icons.explore_outlined, size: 18),
                label: const Text(
                  'Explorar a 10 millas',
                  style: TextStyle(fontWeight: FontWeight.w700),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Vista de estado CARGANDO (Skeletons oscuros pulidos)
class LoadingSkeletonView extends StatelessWidget {
  const LoadingSkeletonView({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.space4,
        AppSpacing.space2,
        AppSpacing.space4,
        AppSpacing.space6,
      ),
      itemCount: 3,
      separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.space4),
      itemBuilder: (_, _) => Container(
        decoration: BoxDecoration(
          color: AppColors.surfaceCard,
          borderRadius: BorderRadius.circular(AppSpacing.radiusCard),
          border: Border.all(color: AppColors.borderSubtle),
        ),
        clipBehavior: Clip.antiAlias,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              height: 110,
              width: double.infinity,
              color: AppColors.skeletonBase,
            ),
            Padding(
              padding: const EdgeInsets.all(AppSpacing.space4),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _skeletonBox(width: double.infinity, height: 20),
                  const SizedBox(height: AppSpacing.space2),
                  _skeletonBox(width: 180, height: 16),
                  const SizedBox(height: AppSpacing.space4),
                  Row(
                    children: [
                      _skeletonBox(width: 80, height: 16),
                      const SizedBox(width: AppSpacing.space3),
                      _skeletonBox(width: 120, height: 16),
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

  Widget _skeletonBox({required double width, required double height}) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: AppColors.skeletonHighlight,
        borderRadius: BorderRadius.circular(AppSpacing.radiusSmall),
      ),
    );
  }
}

/// Vista de estado ERROR moderna
class ErrorStateView extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;

  const ErrorStateView({
    super.key,
    required this.message,
    required this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.space6),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: AppColors.statusError.withValues(alpha: 0.15),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.wifi_off_rounded,
                size: 38,
                color: AppColors.statusError,
              ),
            ),
            const SizedBox(height: AppSpacing.space4),
            const Text(
              'Error de sincronización',
              style: TextStyle(
                color: Colors.white,
                fontSize: 18,
                fontWeight: FontWeight.w800,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppSpacing.space2),
            Text(
              message,
              style: const TextStyle(
                color: AppColors.textSecondary,
                fontSize: 13,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppSpacing.space5),
            ElevatedButton(
              onPressed: onRetry,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.accentCoral,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
                ),
              ),
              child: const Text('Reintentar', style: TextStyle(fontWeight: FontWeight.w700)),
            ),
          ],
        ),
      ),
    );
  }
}

/// Banner de estado SIN CONEXIÓN
class OfflineBannerView extends StatelessWidget {
  const OfflineBannerView({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      color: AppColors.statusOfflineBg,
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.space4,
        vertical: 8,
      ),
      child: const Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.cloud_off_rounded, size: 15, color: AppColors.statusOfflineText),
          SizedBox(width: 8),
          Text(
            'Modo sin conexión · Mostrando eventos cacheados en tu dispositivo',
            style: TextStyle(
              color: AppColors.statusOfflineText,
              fontSize: 12,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}
