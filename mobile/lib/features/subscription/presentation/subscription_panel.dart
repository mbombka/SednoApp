import 'package:sedno_app/l10n/localization.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:sedno_app/app/access_tile.dart';
import 'package:sedno_app/features/quota/domain/quota_reset.dart';
import 'package:sedno_app/features/quota/domain/quota_state.dart';
import 'package:sedno_app/features/subscription/presentation/subscription_view_model.dart';

class SubscriptionPanel extends StatelessWidget {
  const SubscriptionPanel({
    required this.model,
    this.signedIn = false,
    this.quota,
    super.key,
  });
  final SubscriptionViewModel? model;
  final bool signedIn;

  /// Server quota with the next reset moment; null before the first read.
  final ValueListenable<QuotaState?>? quota;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: Listenable.merge([model, quota]),
    builder: (context, _) {
      final model = this.model;
      final balance = signedIn ? quota?.value?.packBalance : 0;
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (model != null || (balance ?? 0) > 0)
            AccessTile(
              key: const ValueKey('usagePack'),
              title: context.l10n.packTitle,
              summary: switch (balance) {
                null => null,
                0 => context.l10n.buyPack,
                final count => context.l10n.packBalance(count),
              },
              details: [
                if (model?.packOffer case final offer?)
                  _OfferPrice(offer.price),
                Text(context.l10n.packDescription),
                if (!signedIn) Text(context.l10n.packSignIn),
                if (model != null) ...[
                  const SizedBox(height: 8),
                  FilledButton(
                    onPressed:
                        signedIn &&
                            !model.busy &&
                            model.status?.packPurchasesEnabled == true &&
                            model.packOffer != null
                        ? model.buyPack
                        : null,
                    child: Text(context.l10n.buyPack),
                  ),
                  if (model.status?.active == true && signedIn)
                    OutlinedButton(
                      onPressed: model.busy ? null : model.restore,
                      child: Text(context.l10n.restorePurchases),
                    ),
                ],
              ],
            ),
          if (model != null) ...[
            _subscriptionTile(context, model),
            if (model.busy) const Center(child: CircularProgressIndicator()),
            if (model.message case final message?)
              Semantics(liveRegion: true, child: Text(message)),
          ],
        ],
      );
    },
  );

  Widget _subscriptionTile(BuildContext context, SubscriptionViewModel model) {
    final active = model.status?.active == true;
    final tester = signedIn && quota?.value?.tier == QuotaTier.tester;
    final resetTime = context.l10n.resetDaily(
      QuotaReset.localTime(resetAt: quota?.value?.resetAt),
    );
    return AccessTile(
      key: const ValueKey('subscription'),
      title: context.l10n.subscription,
      summary: active
          ? context.l10n.subscriptionValid
          : tester
          ? context.l10n.subscriptionInactive
          : context.l10n.buySubscription,
      details: [
        if (active) ...[
          _Benefit(context.l10n.subscriptionAllowance),
          _Benefit(resetTime),
          const SizedBox(height: 16),
          Text(context.l10n.manageSubscriptionNotice),
          const SizedBox(height: 8),
          TextButton(
            onPressed: model.busy ? null : model.manage,
            child: Text(context.l10n.manageSubscription),
          ),
        ] else if (tester) ...[
          Text(context.l10n.testerAccessNotice),
          OutlinedButton(
            onPressed: model.busy ? null : model.restore,
            child: Text(context.l10n.restorePurchases),
          ),
          TextButton(
            onPressed: model.busy ? null : model.refresh,
            child: Text(context.l10n.refreshAccess),
          ),
        ] else ...[
          if (model.offer case final offer?) ...[
            _OfferPrice(context.l10n.monthlyPrice(offer.price)),
            const SizedBox(height: 8),
          ],
          _Benefit(context.l10n.subscriptionBenefits),
          _Benefit(resetTime),
          const SizedBox(height: 16),
          if (!signedIn) ...[
            Text(context.l10n.subscriptionSignInNotice),
            const SizedBox(height: 8),
          ],
          FilledButton(
            onPressed: model.busy || model.offer == null ? null : model.buy,
            child: Text(context.l10n.buySubscription),
          ),
          const SizedBox(height: 8),
          OutlinedButton(
            onPressed: model.busy ? null : model.restore,
            child: Text(context.l10n.restorePurchases),
          ),
          TextButton(
            onPressed: model.busy ? null : model.refresh,
            child: Text(context.l10n.refreshSubscription),
          ),
          const SizedBox(height: 8),
          Text(context.l10n.subscriptionRenewalNotice),
          Text(context.l10n.subscriptionCancelNotice),
        ],
      ],
    );
  }
}

class _OfferPrice extends StatelessWidget {
  const _OfferPrice(this.price);
  final String price;

  @override
  Widget build(BuildContext context) => Text(
    price,
    style: Theme.of(context).textTheme.titleMedium
        ?.copyWith(fontWeight: FontWeight.bold),
  );
}

/// A benefit line with a decorative check mark that TalkBack does not read.
class _Benefit extends StatelessWidget {
  const _Benefit(this.text);
  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 2),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ExcludeSemantics(
          child: Icon(
            Icons.check,
            // Grows with the system text size, like the text next to it.
            size: MediaQuery.textScalerOf(context).scale(20),
            color: Theme.of(context).colorScheme.primary,
          ),
        ),
        const SizedBox(width: 8),
        Expanded(child: Text(text)),
      ],
    ),
  );
}
