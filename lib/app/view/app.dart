import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:tadaima/desktop/tray_service.dart';
import 'package:tadaima/l10n/l10n.dart';
import 'package:tadaima/notifications/notification_service.dart';
import 'package:tadaima/onboarding/onboarding_page.dart';
import 'package:tadaima/storage/storage_service.dart';
import 'package:tadaima/timer/timer_cubit.dart';
import 'package:tadaima/timer/view/timer_page.dart';

class App extends StatelessWidget {
  const App({
    required this.storageService,
    required this.notificationService,
    required this.trayService,
    super.key,
  });

  final StorageService storageService;
  final NotificationService notificationService;
  final TrayService trayService;

  @override
  Widget build(BuildContext context) {
    final userName = storageService.getUserName();

    return MultiRepositoryProvider(
      providers: [
        RepositoryProvider.value(value: storageService),
        RepositoryProvider.value(value: notificationService),
        RepositoryProvider.value(value: trayService),
      ],
      child: BlocProvider(
        create: (context) => TimerCubit(
          storageService,
          notificationService,
        )..loadActiveSession(),
        child: MaterialApp(
          theme: ThemeData(
            appBarTheme: AppBarTheme(
              backgroundColor: Theme.of(context).colorScheme.inversePrimary,
            ),
            useMaterial3: true,
          ),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: userName == null 
              ? const OnboardingPage() 
              : const TimerPage(),
        ),
      ),
    );
  }
}
