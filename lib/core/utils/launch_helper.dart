import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../l10n/app_localizations.dart';

/// Launches phone dialer, WhatsApp chat, email, or Google Maps safely.
class LaunchHelper {
  LaunchHelper._();

  static Future<void> callPhone(BuildContext context, String phone) async {
    final clean = phone.replaceAll(RegExp(r'[^0-9+]'), '');
    if (clean.isEmpty) {
      _showMessage(context, AppLocalizations.of(context)!.noPhoneAvailable);
      return;
    }
    await _launch(context, Uri(scheme: 'tel', path: clean));
  }

  static Future<void> openWhatsApp(BuildContext context, String phone) async {
    var digits = phone.replaceAll(RegExp(r'[^0-9]'), '');
    if (digits.isEmpty) {
      _showMessage(context, AppLocalizations.of(context)!.noPhoneAvailable);
      return;
    }
    // Add India country code (91) if user entered a 10-digit mobile number.
    if (digits.length == 10) {
      digits = '91$digits';
    }
    await _launch(context, Uri.parse('https://wa.me/$digits'));
  }

  static Future<void> openUrl(BuildContext context, String url) async {
    final trimmed = url.trim();
    if (trimmed.isEmpty) return;
    final uri = Uri.tryParse(trimmed);
    if (uri == null) return;
    await _launch(context, uri);
  }

  static Future<void> sendEmail(BuildContext context, String email) async {
    final trimmed = email.trim();
    if (trimmed.isEmpty) return;
    await _launch(context, Uri(scheme: 'mailto', path: trimmed));
  }

  static Future<void> _launch(BuildContext context, Uri uri) async {
    final ok = await launchUrl(uri, mode: LaunchMode.externalApplication);
    if (!ok && context.mounted) {
      _showMessage(context, AppLocalizations.of(context)!.couldNotOpenLink);
    }
  }

  static void _showMessage(BuildContext context, String text) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(text)),
    );
  }
}
