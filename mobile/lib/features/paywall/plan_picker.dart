import 'package:in_app_purchase_android/in_app_purchase_android.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nudge/core/layout.dart';
import 'package:nudge/core/pro/entitlement.dart';
import 'package:nudge/core/text_styles.dart';
import 'package:nudge/core/widgets/hairline.dart';
import 'package:nudge/core/widgets/hint_text.dart';
import 'package:nudge/core/widgets/option_row.dart';

// The plans to choose from, each with its price, and under them how the chosen one is paid.
class PlanPicker extends StatelessWidget {
  const PlanPicker({
    required this.plans,
    required this.selected,
    required this.onSelected,
    super.key,
  });

  final Map<Plan, GooglePlayProductDetails> plans;
  final Plan selected;
  final ValueChanged<Plan> onSelected;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      const Hairline(),
      for (final plan in Plan.values)
        if (plans[plan] case final product?) ...[
          OptionRow(
            label: plan.label,
            selected: plan == selected,
            onTap: () => onSelected(plan),
            trailing: Text(plan.priced(product.price), style: rowStyle),
          ),
          const Hairline(),
        ],
      if (plans[selected] case final product?)
        Padding(
          padding: const EdgeInsets.fromLTRB(
            sidePadding,
            space12,
            sidePadding,
            0,
          ),
          child: HintText(switch (selected.period) {
            final period? =>
              '${product.price} every $period. Renews automatically until you cancel in Google Play.',
            null => '${product.price} paid once. Nothing renews.',
          }),
        ),
    ],
  );
}
