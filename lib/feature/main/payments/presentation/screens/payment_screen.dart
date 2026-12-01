import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';

import '../../../../../core/theme/app_colors.dart';
import '../../../../../core/theme/app_text_theme.dart';
import '../../../contracts/presentation/widget/ui_kit.dart';

// NOTE: this screen still shows mock data (amounts, contracts, receipt);
// it is not wired to an API yet.

String _money(num v) => '${v.toStringAsFixed(0)} ${'common.sar'.tr()}';

class PaymentScreen extends StatefulWidget {
  final int? contractId;
  const PaymentScreen({super.key, this.contractId});
  @override
  State<PaymentScreen> createState() => _PaymentScreenState();
}

class _PaymentScreenState extends State<PaymentScreen> {
  final _amtCtrl = TextEditingController(text: '400');
  final _amountFocus = FocusNode();
  int _method = 0;
  int _contract = 0;
  static const double _due = 800, _prevPaid = 400;
  static const _methods = [
    ('payments.mada', Icons.credit_card_rounded),
    ('payments.transfer', Icons.account_balance_rounded),
    ('payments.stc_pay', Icons.phone_iphone_rounded),
    ('payments.cash', Icons.payments_rounded),
  ];

  double get _amount => double.tryParse(_amtCtrl.text) ?? 0;
  double get _remain => (_due - _prevPaid - _amount).clamp(0, _due);

  @override
  void dispose() {
    _amtCtrl.dispose();
    _amountFocus.dispose();
    super.dispose();
  }

  void _setAmount(num v) => setState(() {
    _amtCtrl.text = v.round().toString();
  });

  void _submit() {
    HapticFeedback.mediumImpact();
    context.go('/payment/success');
  }

  @override
  Widget build(BuildContext context) {
    final contracts = [
      'Samsung S25 — 5/12 (${_money(800)})',
      'LG — 8/24 (${_money(450)})',
    ];

    return Scaffold(
      backgroundColor: AppColors.bgPrimary,
      body: Column(
        children: [
          PageTopBar(
            title: 'payments.title'.tr(),
            subtitle: 'payments.partial_allowed'.tr(),
            showBack: true,
          ),
          Expanded(
            child: ListView(
              padding: EdgeInsets.fromLTRB(16.w, 4.h, 16.w, 120.h),
              children: [
                // Contract selector
                SurfaceCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'payments.select_contract'.tr(),
                        style: AppTextTheme.captionBold,
                      ),
                      SizedBox(height: 10.h),
                      DropdownButtonFormField<int>(
                        initialValue: _contract,
                        borderRadius: BorderRadius.circular(16.r),
                        dropdownColor: AppColors.bgSecondary,
                        items: [
                          for (var i = 0; i < contracts.length; i++)
                            DropdownMenuItem(
                              value: i,
                              child: Text(
                                contracts[i],
                                style: AppTextTheme.body2,
                              ),
                            ),
                        ],
                        onChanged: (v) => setState(() => _contract = v ?? 0),
                      ),
                      SizedBox(height: 12.h),
                      Row(
                        children: [
                          _miniStat(
                            _money(_prevPaid),
                            'payments.prev_paid'.tr(),
                            AppColors.success,
                            AppColors.successLight,
                          ),
                          SizedBox(width: 8.w),
                          _miniStat(
                            _money(_due - _prevPaid),
                            'payments.remaining'.tr(),
                            AppColors.warning,
                            AppColors.warningLight,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                SizedBox(height: 12.h),

                // Amount hero
                Container(
                  padding: EdgeInsets.all(20.w),
                  decoration: BoxDecoration(
                    color: AppColors.ink,
                    borderRadius: BorderRadius.circular(28.r),
                    border: Border.all(
                      color: AppColors.highlight.withValues(alpha: 0.35),
                      width: 1.5,
                    ),
                  ),
                  child: Column(
                    children: [
                      Text(
                        'payments.amount_label'.tr(),
                        style: AppTextTheme.caption.copyWith(
                          color: Colors.white70,
                        ),
                      ),
                      SizedBox(height: 6.h),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.baseline,
                        textBaseline: TextBaseline.alphabetic,
                        children: [
                          IntrinsicWidth(
                            child: TextField(
                              controller: _amtCtrl,
                              focusNode: _amountFocus,
                              keyboardType: TextInputType.number,
                              textAlign: TextAlign.center,
                              onChanged: (_) => setState(() {}),
                              cursorColor: Colors.white,
                              style: AppTextTheme.display1.copyWith(
                                color: Colors.white,
                              ),
                              decoration: const InputDecoration(
                                filled: false,
                                border: InputBorder.none,
                                enabledBorder: InputBorder.none,
                                focusedBorder: InputBorder.none,
                                contentPadding: EdgeInsets.zero,
                                isDense: true,
                              ),
                            ),
                          ),
                          SizedBox(width: 6.w),
                          Text(
                            'common.sar'.tr(),
                            style: AppTextTheme.h4.copyWith(
                              color: Colors.white70,
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: 10.h),
                      Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: 12.w,
                          vertical: 5.h,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.15),
                          borderRadius: BorderRadius.circular(20.r),
                        ),
                        child: Text(
                          _remain == 0
                              ? 'payments.will_complete'.tr()
                              : 'payments.will_remain'.tr(
                                  namedArgs: {
                                    'amount': _remain.toStringAsFixed(0),
                                  },
                                ),
                          style: AppTextTheme.captionBold.copyWith(
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                SizedBox(height: 10.h),
                _QuickAmounts(
                  outstanding: _due - _prevPaid,
                  current: _amount,
                  onSelect: _setAmount,
                  onCustom: _amountFocus.requestFocus,
                ),
                SizedBox(height: 4.h),
                SliderTheme(
                  data: SliderTheme.of(context).copyWith(
                    trackHeight: 6,
                    activeTrackColor: AppColors.mainAppColor,
                    inactiveTrackColor: AppColors.mainLight,
                    thumbColor: AppColors.mainAppColor,
                    overlayColor: AppColors.mainAppColor.withValues(
                      alpha: 0.12,
                    ),
                  ),
                  child: Slider(
                    min: 0,
                    max: _due - _prevPaid,
                    divisions: 40,
                    value: _amount.clamp(0, _due - _prevPaid).toDouble(),
                    onChanged: (v) {
                      HapticFeedback.selectionClick();
                      _setAmount(v);
                    },
                  ),
                ),
                SizedBox(height: 8.h),

                // Summary
                SurfaceCard(
                  child: Column(
                    children: [
                      _sumRow('payments.due'.tr(), _money(_due)),
                      _sumRow(
                        'payments.prev_paid'.tr(),
                        _money(_prevPaid),
                        color: AppColors.success,
                      ),
                      _sumRow('payments.current_payment'.tr(), _money(_amount)),
                      _sumRow(
                        'payments.remaining'.tr(),
                        _money(_remain),
                        color: _remain == 0
                            ? AppColors.success
                            : AppColors.error,
                      ),
                      Divider(height: 18.h),
                      _sumRow(
                        'payments.total_due'.tr(),
                        _money(4800),
                        color: AppColors.error,
                        bold: true,
                      ),
                    ],
                  ),
                ),
                SizedBox(height: 18.h),

                Text('payments.payment_method'.tr(), style: AppTextTheme.h4),
                SizedBox(height: 10.h),
                GridView.count(
                  crossAxisCount: 2,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  mainAxisSpacing: 10.h,
                  crossAxisSpacing: 10.w,
                  childAspectRatio: 2.6,
                  children: [
                    for (var i = 0; i < _methods.length; i++)
                      _MethodTile(
                        label: _methods[i].$1.tr(),
                        icon: _methods[i].$2,
                        selected: i == _method,
                        onTap: () => setState(() => _method = i),
                      ),
                  ],
                ),
                SizedBox(height: 20.h),
                ElevatedButton(
                  onPressed: _submit,
                  child: Text(
                    '${'payments.confirm_payment'.tr()} · ${_money(_amount)}',
                    style: AppTextTheme.button,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _miniStat(String val, String lbl, Color col, Color bg) => Expanded(
    child: Container(
      padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 10.h),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(14.r),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(lbl, style: AppTextTheme.caption),
          Text(val, style: AppTextTheme.captionBold.copyWith(color: col)),
        ],
      ),
    ),
  );

  Widget _sumRow(String lbl, String val, {Color? color, bool bold = false}) =>
      Padding(
        padding: EdgeInsets.symmetric(vertical: 5.h),
        child: Row(
          children: [
            Expanded(
              child: Text(
                lbl,
                style: bold
                    ? AppTextTheme.h4
                    : AppTextTheme.body2.copyWith(
                        color: AppColors.textSecondary,
                      ),
              ),
            ),
            Text(
              val,
              style: (bold ? AppTextTheme.h4 : AppTextTheme.body2).copyWith(
                color: color ?? AppColors.textPrimary,
                fontWeight: bold ? FontWeight.w700 : FontWeight.w600,
              ),
            ),
          ],
        ),
      );
}

/// Full / half / custom amount shortcuts.
class _QuickAmounts extends StatelessWidget {
  const _QuickAmounts({
    required this.outstanding,
    required this.current,
    required this.onSelect,
    required this.onCustom,
  });

  final VoidCallback onCustom;
  final double outstanding;
  final double current;
  final ValueChanged<num> onSelect;

  @override
  Widget build(BuildContext context) {
    final options = [
      ('payments.full_installment', outstanding),
      ('payments.half_installment', (outstanding / 2).roundToDouble()),
    ];
    return Row(
      children: [
        for (final (label, value) in options) ...[
          Expanded(
            child: _AmountChip(
              label: label.tr(),
              amount: _money(value),
              selected: current.round() == value.round(),
              onTap: () {
                HapticFeedback.selectionClick();
                onSelect(value);
              },
            ),
          ),
          SizedBox(width: 8.w),
        ],
        Expanded(
          child: _AmountChip(
            label: 'payments.custom_amount'.tr(),
            amount: '✎',
            selected: options.every((o) => o.$2.round() != current.round()),
            onTap: onCustom,
          ),
        ),
      ],
    );
  }
}

class _AmountChip extends StatelessWidget {
  const _AmountChip({
    required this.label,
    required this.amount,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final String amount;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: EdgeInsets.symmetric(vertical: 10.h, horizontal: 6.w),
        decoration: BoxDecoration(
          color: selected ? AppColors.mainAppColor : AppColors.bgSecondary,
          borderRadius: BorderRadius.circular(16.r),
          border: Border.all(
            color: selected ? AppColors.mainAppColor : AppColors.border,
          ),
        ),
        child: Column(
          children: [
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTextTheme.caption.copyWith(
                color: selected ? Colors.white70 : AppColors.textSecondary,
                fontSize: 10.sp,
              ),
            ),
            Text(
              amount,
              style: AppTextTheme.captionBold.copyWith(
                color: selected ? Colors.white : AppColors.textPrimary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MethodTile extends StatelessWidget {
  const _MethodTile({
    required this.label,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: EdgeInsets.symmetric(horizontal: 12.w),
        decoration: BoxDecoration(
          color: selected ? AppColors.mainLight : AppColors.bgSecondary,
          borderRadius: BorderRadius.circular(16.r),
          border: Border.all(
            color: selected ? AppColors.mainAppColor : AppColors.border,
            width: selected ? 1.5 : 1,
          ),
        ),
        child: Row(
          children: [
            Icon(
              icon,
              size: 20.sp,
              color: selected ? AppColors.mainAppColor : AppColors.textHint,
            ),
            SizedBox(width: 8.w),
            Expanded(
              child: Text(
                label,
                style: AppTextTheme.captionBold.copyWith(
                  color: selected
                      ? AppColors.mainAppColor
                      : AppColors.textSecondary,
                ),
              ),
            ),
            if (selected)
              Icon(
                Icons.check_circle_rounded,
                size: 18.sp,
                color: AppColors.mainAppColor,
              ),
          ],
        ),
      ),
    );
  }
}

// ─── Payment Success ──────────────────────────────────────────
class PaymentSuccessScreen extends StatelessWidget {
  const PaymentSuccessScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final date = DateFormat('yyyy/MM/dd — HH:mm').format(now);

    return Scaffold(
      backgroundColor: AppColors.bgPrimary,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.all(22.w),
          child: Column(
            children: [
              SizedBox(height: 30.h),
              TweenAnimationBuilder<double>(
                tween: Tween(begin: 0.6, end: 1),
                duration: const Duration(milliseconds: 600),
                curve: Curves.elasticOut,
                builder: (_, v, child) =>
                    Transform.scale(scale: v, child: child),
                child: Container(
                  width: 140.w,
                  height: 140.w,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: AppColors.secondaryLight,
                  ),
                  child: Center(
                    child: Container(
                      width: 90.w,
                      height: 90.w,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: LinearGradient(
                          colors: [
                            AppColors.secondaryColor,
                            AppColors.accentTeal,
                          ],
                        ),
                      ),
                      child: Icon(
                        Icons.check_rounded,
                        color: Colors.white,
                        size: 48.sp,
                      ),
                    ),
                  ),
                ),
              ),
              SizedBox(height: 22.h),
              Text('payments.success_title'.tr(), style: AppTextTheme.h1),
              SizedBox(height: 8.h),
              Text(
                'payments.success_amount'.tr(namedArgs: {'amount': '400'}),
                style: AppTextTheme.body2.copyWith(
                  color: AppColors.textSecondary,
                ),
                textAlign: TextAlign.center,
              ),
              SizedBox(height: 24.h),
              SurfaceCard(
                child: Column(
                  children: [
                    _receiptRow(
                      'payments.receipt_no'.tr(),
                      '#RCP-2025-04-0892',
                    ),
                    Divider(height: 20.h),
                    _receiptRow('payments.receipt_date'.tr(), date),
                  ],
                ),
              ),
              SizedBox(height: 12.h),
              Container(
                padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 12.h),
                decoration: BoxDecoration(
                  color: AppColors.whatsappLight,
                  borderRadius: BorderRadius.circular(18.r),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 38.w,
                      height: 38.w,
                      decoration: BoxDecoration(
                        color: AppColors.whatsapp,
                        borderRadius: BorderRadius.circular(12.r),
                      ),
                      child: Icon(
                        Icons.chat_rounded,
                        color: Colors.white,
                        size: 18.sp,
                      ),
                    ),
                    SizedBox(width: 12.w),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'payments.whatsapp_sent'.tr(),
                            style: AppTextTheme.captionBold.copyWith(
                              color: AppColors.success,
                            ),
                          ),
                          Text(
                            '+966 501234567',
                            textDirection: TextDirection.ltr,
                            style: AppTextTheme.caption,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(height: 28.h),
              ElevatedButton(
                onPressed: () => context.go('/home'),
                child: Text(
                  'payments.return_home'.tr(),
                  style: AppTextTheme.button,
                ),
              ),
              SizedBox(height: 10.h),
              OutlinedButton(
                onPressed: () => context.go('/statement'),
                child: Text('payments.view_statement'.tr()),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _receiptRow(String label, String value) => Row(
    children: [
      Expanded(child: Text(label, style: AppTextTheme.caption)),
      Text(value, style: AppTextTheme.captionBold),
    ],
  );
}
