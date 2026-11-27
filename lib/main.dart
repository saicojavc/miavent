import 'package:material_ui/material_ui.dart';
import 'package:miavent/core/theme/app_theme.dart';
import 'package:miavent/features/events/data/repositories/events_repository_impl.dart';
import 'package:miavent/features/events/presentation/controllers/events_controller.dart';
import 'package:miavent/features/events/presentation/screens/events_feed_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  final repository = EventsRepositoryImpl();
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
      home: EventsFeedScreen(controller: controller),
    );
  }
}
