import 'package:sedno_app/l10n/localization.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:sedno_app/app/access_tile.dart';
import 'package:sedno_app/features/quota/domain/quota_state.dart';

/// The server decides access; the device clock is used only to format the date.
class TesterAccessPanel extends StatelessWidget {
  const TesterAccessPanel({required this.quota, super.key});

  final ValueListenable<QuotaState?> quota;

  @override
  Widget build(BuildContext context) => ValueListenableBuilder<QuotaState?>(
    valueListenable: quota,
    builder: (context, value, _) {
      final expiresAt = value?.testerAccessExpiresAt;
      if (value == null || expiresAt == null) return const SizedBox.shrink();
      final date = expiresAt.toLocal();
      final dates = MaterialLocalizations.of(context);
      final until =
          '${dates.formatCompactDate(date)}, ${dates.formatTimeOfDay(TimeOfDay.fromDateTime(date), alwaysUse24HourFormat: true)}';
      final active = expiresAt.isAfter(value.serverTime);
      return AccessTile(
        title: context.l10n.testerAccess,
        summary: active
            ? context.l10n.testerUntil(until)
            : context.l10n.testerExpired,
        details: [
          if (active) ...[
            Text(context.l10n.testerAllowance),
            Text(context.l10n.testerExpiryNotice),
            if (value.tier == QuotaTier.subscription)
              Text(context.l10n.testerHasSubscription),
          ] else ...[
            Text(
              value.tier == QuotaTier.subscription
                  ? context.l10n.subscriptionStillActive
                  : context.l10n.freeLimitRestored,
            ),
          ],
        ],
      );
    },
  );
}
