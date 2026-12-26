import 'package:clock/clock.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:in_app_purchase_android/in_app_purchase_android.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nudge/core/account/account_provider.dart';
import 'package:nudge/core/app_route.dart';
import 'package:nudge/core/is_on_top.dart';
import 'package:nudge/core/layout.dart';
import 'package:nudge/core/privacy_policy.dart';
import 'package:nudge/core/pro/entitlement.dart';
import 'package:nudge/core/pro/open_subscription_page.dart';
import 'package:nudge/core/pro/pro_provider.dart';
import 'package:nudge/core/pro/store.dart';
import 'package:nudge/core/tell.dart';
import 'package:nudge/core/text_styles.dart';
import 'package:nudge/core/usage_data/collection.dart';
import 'package:nudge/core/widgets/confirm_dialog.dart';
import 'package:nudge/core/widgets/field_hint.dart';
import 'package:nudge/core/widgets/heading.dart';
import 'package:nudge/core/widgets/hint_text.dart';
import 'package:nudge/core/widgets/leave_button.dart';
import 'package:nudge/core/widgets/main_button.dart';
import 'package:nudge/core/widgets/offline_footer.dart';
import 'package:nudge/core/widgets/quiet_button.dart';
import 'package:nudge/core/widgets/try_again_button.dart';
import 'package:nudge/features/paywall/plan_picker.dart';

// What Pro costs, and the way to buy it. No account is needed to look (user choice).
class PaywallScreen extends ConsumerStatefulWidget {
  const PaywallScreen({super.key});

  @override
  ConsumerState<PaywallScreen> createState() => _PaywallScreenState();
}

class _PaywallScreenState extends ConsumerState<PaywallScreen> {
  // Null until the user picks one.
  Plan? _picked;
  // The purchase or the restore the user asked for before the login.
  VoidCallback? _afterLogIn;

  @override
  void initState() {
    super.initState();
    logEvent(UsageEvent.paywallOpened);
  }

  void _continue(Plan plan, GooglePlayProductDetails product) {
    final store = ref.read(storeProvider.notifier);
    if (ref.read(accountProvider).value != null) {
      store.buy(plan, product);
      return;
    }
    _afterLogIn = () {
      // The account can have Pro already, or a payment that still waits.
      final saved = ref.read(entitlementProvider).value;
      if (!ref.read(isProProvider) && !(saved?.isPending ?? false)) {
        store.buy(plan, product);
      }
    };
    context.pushNamed(
      AppRoute.signUp.name,
      extra: '${plan.label} plan: ${plan.priced(product.price)}',
    );
  }

  void _restore() {
    final restore = ref.read(storeProvider.notifier).restore;
    if (ref.read(accountProvider).value != null) {
      restore();
      return;
    }
    _afterLogIn = restore;
    context.pushNamed(AppRoute.logIn.name);
  }

  // Closes once Pro comes with a plan the phone did not have.
  Future<void> _closeWhenBought(
    AsyncValue<Entitlement?>? previous,
    AsyncValue<Entitlement?> next,
  ) async {
    Plan? paidPlan(Entitlement? saved) =>
        saved != null && saved.hasAccessAt(clock.now()) ? saved.plan : null;
    if (previous case AsyncData(:final value)) {
      final plan = paidPlan(next.value);
      if (plan == null || plan == paidPlan(value) || !isOnTop(context)) return;
      final messenger = ScaffoldMessenger.of(context);
      tell(messenger, 'Nudge Pro is on.');
      if (next.value?.isChargedTwice ?? false) {
        final isManaging = await showConfirmDialog(
          context,
          title: 'Cancel your subscription',
          message: 'You have lifetime Pro now. Your subscription still renews, and charges you until you cancel it in Google Play.',
          confirmLabel: manageSubscriptionLabel,
          cancelLabel: 'Later',
        );
        if (isManaging) await openSubscriptionPage(messenger);
        if (!mounted) return;
      }
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    ref
      ..listen(accountProvider.select((saved) => saved.value?.token), (
        _,
        token,
      ) {
        if (token == null) return;
        final next = _afterLogIn;
        _afterLogIn = null;
        next?.call();
      })
      ..listen(entitlementProvider, _closeWhenBought)
      ..listen(storeProvider, (_, next) {
        if (next.problem case final problem?) {
          tell(ScaffoldMessenger.of(context), problem);
        }
      });
    final saved = ref.watch(entitlementProvider).value;
    final current = ref.watch(isProProvider) ? saved?.plan : null;
    final store = ref.watch(storeProvider);
    final selected = _picked ?? current ?? Plan.yearly;
    // Why the button is off.
    final reason = switch (null) {
      _ when store.isBusy => 'Checking your purchase.',
      _ when store.isPending || (saved?.isPending ?? false) =>
        'Your payment is pending. Pro turns on when Google confirms it.',
      _ when current == Plan.lifetime => 'You have lifetime Pro.',
      _ when current == selected => 'This is your plan.',
      _ => null,
    };
    return Scaffold(
      appBar: AppBar(leading: const LeaveButton(isClose: true)),
      bottomNavigationBar: const OfflineFooter(),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.only(bottom: space12),
          children: [
            const Padding(
              padding: EdgeInsets.fromLTRB(
                sidePadding,
                space12,
                sidePadding,
                space24,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: space8,
                children: [
                  Heading('Nudge Pro', style: pageTitleStyle),
                  HintText('Unlimited items · sync · calendar · year view'),
                ],
              ),
            ),
            ...switch (ref.watch(plansProvider)) {
              AsyncData(value: final plans) => [
                PlanPicker(
                  plans: plans,
                  selected: selected,
                  onSelected: (plan) => setState(() => _picked = plan),
                ),
                FieldHint(reason, indent: sidePadding),
                Padding(
                  padding: const EdgeInsets.all(sidePadding),
                  child: MainButton(
                    'Continue',
                    onPressed: switch (plans[selected]) {
                      final product? when reason == null => () => _continue(
                        selected,
                        product,
                      ),
                      _ => null,
                    },
                  ),
                ),
              ],
              AsyncError() => [
                const Padding(
                  padding: EdgeInsets.all(sidePadding),
                  child: HintText(
                    'Could not get the prices from Google Play.',
                    textAlign: TextAlign.center,
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(sidePadding),
                  child: TryAgainButton(
                    onPressed: () => ref.invalidate(plansProvider),
                  ),
                ),
              ],
              _ => const <Widget>[],
            },
            QuietButton('Restore purchases', onPressed: _restore),
            QuietButton(
              manageSubscriptionLabel,
              onPressed: () =>
                  openSubscriptionPage(ScaffoldMessenger.of(context)),
            ),
            QuietButton(
              privacyPolicyLabel,
              onPressed: () => openPrivacyPolicy(ScaffoldMessenger.of(context)),
            ),
          ],
        ),
      ),
    );
  }
}
