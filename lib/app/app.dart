import 'package:material_ui/material_ui.dart';

import '../l10n/app_localizations.dart';
import '../screens/home_screen.dart';
import 'services.dart';
import 'theme.dart';

class TulipaApp extends StatelessWidget {
  const TulipaApp({super.key});

  @override
  Widget build(BuildContext context) {
    final settings = Services.of(context).settings;
    return ListenableBuilder(
      listenable: settings,
      builder: (context, _) => MaterialApp(
        onGenerateTitle: (context) => AppLocalizations.of(context).appTitle,
        debugShowCheckedModeBanner: false,
        theme: buildTheme(),
        locale: switch (settings.languageCode) {
          final code? => Locale(code),
          null => null,
        },
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: const [
          AppLocalizations.delegate,
          ...GlobalMaterialLocalizations.delegates,
        ],
        home: const HomeScreen(),
      ),
    );
  }
}
