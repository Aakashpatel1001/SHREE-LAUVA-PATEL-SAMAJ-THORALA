import 'package:flutter/material.dart';

import 'app_state.dart';

class FirebaseNotice extends StatelessWidget {
  const FirebaseNotice({super.key, this.issue});

  final String? issue;

  @override
  Widget build(BuildContext context) {
    return MaterialBanner(
      leading: const Icon(Icons.cloud_off_outlined),
      content: Text(
        issue == null
            ? tr(
                'Firebase જોડાયેલું નથી. આ એપમાં ઓનલાઇન માહિતી અને સમિતિ પ્રવેશ માટે Firebase સેટઅપ જરૂરી છે.',
                'Firebase is not connected. Set it up to sync content and enable committee sign-in.',
              )
            : tr(
                'Firebase શરૂ કરવામાં ભૂલ: $issue',
                'Firebase could not start: $issue',
              ),
        maxLines: 3,
        overflow: TextOverflow.ellipsis,
      ),
      actions: const <Widget>[SizedBox.shrink()],
      backgroundColor: const Color(0xFFFFF1D9),
    );
  }
}

class DataMessage extends StatelessWidget {
  const DataMessage({
    required this.icon,
    required this.message,
    super.key,
  });

  final IconData icon;
  final String message;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.symmetric(vertical: 4),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: const Color(0xFFF6F0E7),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: <Widget>[
          Icon(icon, color: const Color(0xFF657266)),
          const SizedBox(width: 12),
          Expanded(child: Text(message, style: const TextStyle(fontSize: 16))),
        ],
      ),
    );
  }
}

class LanguageButton extends StatelessWidget {
  const LanguageButton({super.key});

  @override
  Widget build(BuildContext context) {
    return IconButton(
      tooltip: tr('ભાષા બદલો', 'Change language'),
      onPressed: () => useEnglish.value = !useEnglish.value,
      icon: const Icon(Icons.translate),
    );
  }
}
