import 'package:tadaima/app/app.dart';
import 'package:tadaima/bootstrap.dart';

Future<void> main() async {
  await bootstrap(
    (storageService, notificationService, trayService) => App(
      storageService: storageService,
      notificationService: notificationService,
      trayService: trayService,
    ),
  );
}
