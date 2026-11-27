import 'package:material_ui/material_ui.dart';
import 'package:miavent/core/theme/app_theme.dart';
import 'package:miavent/features/events/data/datasources/remote_events_datasource.dart';
import 'package:miavent/features/events/data/repositories/events_repository_impl.dart';
import 'package:miavent/features/events/presentation/controllers/events_controller.dart';
import 'package:miavent/features/events/presentation/screens/events_feed_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  // Apunta a la IP local de tu PC en la red Wi-Fi para dispositivos físicos reales
  final remoteDatasource = RemoteEventsDatasource(baseUrl: 'http://192.168.1.142:8080');
  final repository = EventsRepositoryImpl(remoteDatasource: remoteDatasource);
  final controller = EventsController(repository: repository);

  runApp(MiaventApp(controller: controller));
}

class MiaventApp extends StatelessWidget {
  final EventsController controller;

  const MiaventApp({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Miavent · Eventos en Miami',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.darkMidnightTheme,
      home: ResponsiveContainer(
        child: EventsFeedScreen(controller: controller),
      ),
    );
  }
}

/// Contenedor adaptativo: centra el contenido en Web/Desktop a ancho editorial moderno (max 600px)
class ResponsiveContainer extends StatelessWidget {
  final Widget child;

  const ResponsiveContainer({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth > 600) {
          return Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 600),
              child: Container(
                decoration: const BoxDecoration(
                  border: Border.symmetric(
                    vertical: BorderSide(
                      color: AppColors.borderSubtle,
                      width: 1,
                    ),
                  ),
                ),
                child: child,
              ),
            ),
          );
        }
        return child;
      },
    );
  }
}
