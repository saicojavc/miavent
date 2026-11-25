import 'package:material_ui/material_ui.dart';
import 'package:miavent/core/theme/app_theme.dart';

/// Vista de estado VACÍO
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
            const Icon(
              Icons.event_busy_outlined,
              size: 48,
              color: AppColors.textMuted,
            ),
            const SizedBox(height: AppSpacing.space4),
            Text(
              'No hay eventos en este radio',
              style: Theme.of(context).textTheme.titleMedium,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppSpacing.space2),
            Text(
              'No encontramos eventos gratuitos programados en el radio seleccionado para los próximos 7 días.',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: AppColors.textMuted,
                  ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppSpacing.space6),
            SizedBox(
              height: AppSpacing.minTouchTarget,
              child: OutlinedButton(
                onPressed: onExpandRadius,
                style: OutlinedButton.styleFrom(
                  side: const BorderSide(color: AppColors.accentPrimary),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(AppSpacing.radiusMedium),
                  ),
                ),
                child: const Text('Ampliar radio a 10 millas'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Vista de estado CARGANDO (Skeletons estructurados sin spinners flotantes)
class LoadingSkeletonView extends StatelessWidget {
  const LoadingSkeletonView({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      padding: const EdgeInsets.all(AppSpacing.space4),
      itemCount: 4,
      separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.space3),
      itemBuilder: (_, _) => Container(
        padding: const EdgeInsets.all(AppSpacing.space4),
        decoration: BoxDecoration(
          color: AppColors.surfaceCard,
          borderRadius: BorderRadius.circular(AppSpacing.radiusMedium),
          border: Border.all(color: AppColors.borderSubtle),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                _skeletonBox(width: 60, height: 20),
                const SizedBox(width: AppSpacing.space2),
                _skeletonBox(width: 80, height: 20),
              ],
            ),
            const SizedBox(height: AppSpacing.space3),
            _skeletonBox(width: double.infinity, height: 20),
            const SizedBox(height: AppSpacing.space2),
            _skeletonBox(width: 180, height: 16),
            const SizedBox(height: AppSpacing.space4),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _skeletonBox(width: 120, height: 14),
                _skeletonBox(width: 70, height: 14),
              ],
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
        color: AppColors.skeleton,
        borderRadius: BorderRadius.circular(AppSpacing.radiusSmall),
      ),
    );
  }
}

/// Vista de estado ERROR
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
            const Icon(
              Icons.warning_amber_rounded,
              size: 48,
              color: AppColors.statusError,
            ),
            const SizedBox(height: AppSpacing.space4),
            Text(
              'No se pudo actualizar el feed',
              style: Theme.of(context).textTheme.titleMedium,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppSpacing.space2),
            Text(
              message,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: AppColors.textMuted,
                  ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppSpacing.space6),
            SizedBox(
              height: AppSpacing.minTouchTarget,
              child: ElevatedButton(
                onPressed: onRetry,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.accentPrimary,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(AppSpacing.radiusMedium),
                  ),
                ),
                child: const Text('Reintentar actualización'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Banner de estado SIN CONEXIÓN (persistente y no bloqueante)
class OfflineBannerView extends StatelessWidget {
  const OfflineBannerView({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      color: AppColors.statusOfflineBg,
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.space4,
        vertical: AppSpacing.space2,
      ),
      child: const Row(
        children: [
          Icon(Icons.wifi_off, size: 16, color: AppColors.statusOfflineText),
          SizedBox(width: AppSpacing.space2),
          Expanded(
            child: Text(
              'Modo sin conexión · Mostrando eventos guardados localmente',
              style: TextStyle(
                color: AppColors.statusOfflineText,
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
