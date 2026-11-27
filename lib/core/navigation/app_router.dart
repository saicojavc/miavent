import 'package:material_ui/material_ui.dart';
import '../../features/events/presentation/screens/event_detail_screen.dart';
import '../../features/events/presentation/screens/events_feed_screen.dart';
import '../../features/events/presentation/controllers/events_controller.dart';
import '../domain/entities/event.dart';

class AppRouter {
  static void navigateToEventDetail(
    BuildContext context, {
    required Event event,
    double? userLat,
    double? userLng,
  }) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => EventDetailScreen(
          event: event,
          userLat: userLat,
          userLng: userLng,
        ),
      ),
    );
  }

  static Widget buildFeedScreen(EventsController controller) {
    return EventsFeedScreen(controller: controller);
  }
}
