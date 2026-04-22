import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:tadaima/app/app.dart';
import 'package:tadaima/desktop/tray_service.dart';
import 'package:tadaima/notifications/notification_service.dart';
import 'package:tadaima/onboarding/onboarding_page.dart';
import 'package:tadaima/storage/storage_service.dart';
import 'package:tadaima/timer/view/timer_page.dart';

class MockStorageService extends Mock implements StorageService {}
class MockNotificationService extends Mock implements NotificationService {}
class MockTrayService extends Mock implements TrayService {}

void main() {
  group('App', () {
    late StorageService storageService;
    late NotificationService notificationService;
    late TrayService trayService;

    setUp(() {
      storageService = MockStorageService();
      notificationService = MockNotificationService();
      trayService = MockTrayService();

      when(() => storageService.getUserName()).thenReturn(null);
    });

    testWidgets('renders OnboardingPage when user name is null', (tester) async {
      await tester.pumpWidget(App(
        storageService: storageService,
        notificationService: notificationService,
        trayService: trayService,
      ));
      expect(find.byType(OnboardingPage), findsOneWidget);
    });

    testWidgets('renders TimerPage when user name is set', (tester) async {
      when(() => storageService.getUserName()).thenReturn('Daniel');
      await tester.pumpWidget(App(
        storageService: storageService,
        notificationService: notificationService,
        trayService: trayService,
      ));
      expect(find.byType(TimerPage), findsOneWidget);
    });
  });
}
