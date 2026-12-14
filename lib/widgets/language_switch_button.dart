import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/constants/app_colors.dart';
import '../l10n/app_localizations.dart';
import '../providers/locale_provider.dart';

/// Compact, elder-friendly pill button to toggle between Gujarati and English.
class LanguageSwitchButton extends StatelessWidget {
  const LanguageSwitchButton({super.key, this.onDarkBackground = true});

  final bool onDarkBackground;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final localeProvider = context.watch<LocaleProvider>();
    final nextLabel = localeProvider.isEnglish ? l10n.gujarati : l10n.english;

    // FittedBox(scaleDown) prevents RenderFlex overflow even on ultra-narrow viewports.
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: Center(
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: InkWell(
            onTap: () => localeProvider.toggleLanguage(),
            borderRadius: BorderRadius.circular(24),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: onDarkBackground
                    ? Colors.white.withValues(alpha: 0.16)
                    : AppColors.softTint,
                borderRadius: BorderRadius.circular(24),
                border: Border.all(
                  color: onDarkBackground
                      ? Colors.white.withValues(alpha: 0.5)
                      : AppColors.primarySaffron,
                ),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.translate_rounded,
                    size: 16,
                    color: onDarkBackground
                        ? Colors.white
                        : AppColors.secondaryMaroon,
                  ),
                  const SizedBox(width: 5),
                  Text(
                    nextLabel,
                    style: TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w700,
                      color: onDarkBackground
                          ? Colors.white
                          : AppColors.secondaryMaroon,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
