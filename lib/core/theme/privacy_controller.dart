import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// User privacy preferences, persisted locally.
///
/// [hideAmounts] masks money values (balance, next installment, profile
/// stats) until the user taps to reveal them.
abstract final class PrivacyController {
  static const _hideAmountsKey = 'privacy_hide_amounts';

  static final ValueNotifier<bool> hideAmounts = ValueNotifier<bool>(false);

  static Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    hideAmounts.value = prefs.getBool(_hideAmountsKey) ?? false;
  }

  static Future<void> setHideAmounts(bool value) async {
    hideAmounts.value = value;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_hideAmountsKey, value);
  }
}

/// Shows [text], or a mask of dots while [PrivacyController.hideAmounts] is
/// on. Tapping a masked value reveals it for this widget only.
class PrivateAmount extends StatefulWidget {
  const PrivateAmount(this.text, {super.key, required this.style});

  final String text;
  final TextStyle style;

  @override
  State<PrivateAmount> createState() => _PrivateAmountState();
}

class _PrivateAmountState extends State<PrivateAmount> {
  bool _revealed = false;

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<bool>(
      valueListenable: PrivacyController.hideAmounts,
      builder: (context, hide, _) {
        final masked = hide && !_revealed;
        return GestureDetector(
          onTap: hide ? () => setState(() => _revealed = !_revealed) : null,
          child: AnimatedSwitcher(
            duration: const Duration(milliseconds: 220),
            child: Text(
              masked ? '••••' : widget.text,
              key: ValueKey(masked),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: widget.style,
            ),
          ),
        );
      },
    );
  }
}
