import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../app/theme.dart';
import '../l10n/app_localizations.dart';
import '../widgets/common.dart';

class PrivacyScreen extends StatefulWidget {
  const PrivacyScreen({super.key});

  @override
  State<PrivacyScreen> createState() => _PrivacyScreenState();
}

class _PrivacyScreenState extends State<PrivacyScreen> {
  late final Future<String> _text = rootBundle.loadString(
    'assets/legal/privacy_${AppLocalizations.of(context).localeName}.txt',
  );

  @override
  Widget build(BuildContext context) => Scaffold(
    body: PatternBackground(
      child: SafeArea(
        child: Column(
          children: [
            ScreenHeader(AppLocalizations.of(context).privacyPolicy),
            Expanded(
              child: FutureBuilder(
                future: _text,
                builder: (context, snapshot) => SingleChildScrollView(
                  padding: const EdgeInsets.all(16),
                  child: Material(
                    color: AppColors.tileFace,
                    borderRadius: BorderRadius.circular(18),
                    child: Padding(
                      padding: const EdgeInsets.all(18),
                      child: SelectableText(
                        snapshot.data ?? '',
                        style: const TextStyle(
                          fontSize: 14.5,
                          height: 1.5,
                          color: AppColors.ink,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}
