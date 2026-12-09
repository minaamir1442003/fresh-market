import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_colors.dart';
import '../../core/utils/ext.dart';
import '../../core/widgets/app_header.dart';
import '../../core/widgets/app_toast.dart';
import '../../core/widgets/common.dart';
import 'payments.dart';

class PaymentsPage extends StatelessWidget {
  const PaymentsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final pay = context.watch<PaymentController>();
    return Scaffold(
      body: Column(children: [
        AppHeader(title: context.t('payment_wallet'), subtitle: context.t('payments_sub')),
        Expanded(
          child: ListView(
            physics: const BouncingScrollPhysics(),
            padding: EdgeInsets.fromLTRB(16, 18, 16, 40 + MediaQuery.paddingOf(context).bottom),
            children: [
              if (pay.hasCard) _CardVisual(pay: pay).animate().fadeIn().slideY(begin: .1, end: 0)
              else
                Container(
                  height: 180,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(28),
                    border: Border.all(color: AppColors.primary.withValues(alpha: .4), width: 2),
                    color: AppColors.pinkTint,
                  ),
                  child: Center(
                    child: Column(mainAxisSize: MainAxisSize.min, children: [
                      const Icon(Icons.credit_card_rounded, size: 42, color: AppColors.primary),
                      const SizedBox(height: 8),
                      Text(context.t('no_card'), style: const TextStyle(fontWeight: FontWeight.w900)),
                    ]),
                  ),
                ),
              const SizedBox(height: 18),
              _tile(context, Icons.payments_rounded, AppColors.teal, context.t('pay_cash'), context.t('pay_cash_sub'),
                  pay.selected == 'cash', () => pay.select('cash')),
              const SizedBox(height: 10),
              _tile(
                context,
                Icons.credit_card_rounded,
                AppColors.blue,
                pay.hasCard ? '${pay.cardBrand == 'visa' ? 'Visa' : 'Mastercard'} •••• ${context.digits(pay.cardLast4!)}' : context.t('pay_card'),
                pay.hasCard ? pay.cardHolder : context.t('add_card_sub'),
                pay.selected == 'card',
                pay.hasCard ? () => pay.select('card') : () => _cardSheet(context),
                trailing: pay.hasCard
                    ? IconButton(onPressed: pay.removeCard, icon: const Icon(Icons.delete_outline_rounded, color: AppColors.danger))
                    : Icon(Icons.add_circle_outline_rounded, color: AppColors.primary),
              ),
              const SizedBox(height: 10),
              _tile(
                context,
                Icons.account_balance_wallet_rounded,
                AppColors.purple,
                context.t('pay_wallet'),
                pay.hasWallet ? context.digits(pay.walletPhone!) : context.t('add_wallet_sub'),
                pay.selected == 'wallet',
                pay.hasWallet ? () => pay.select('wallet') : () => _walletSheet(context),
                trailing: pay.hasWallet
                    ? IconButton(onPressed: pay.removeWallet, icon: const Icon(Icons.delete_outline_rounded, color: AppColors.danger))
                    : Icon(Icons.add_circle_outline_rounded, color: AppColors.primary),
              ),
              const SizedBox(height: 20),
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(color: AppColors.grayLight, borderRadius: BorderRadius.circular(20)),
                child: Row(children: [
                  const Icon(Icons.lock_outline_rounded, color: AppColors.gray),
                  const SizedBox(width: 10),
                  Expanded(child: Text(context.t('payments_secure'), style: const TextStyle(color: AppColors.gray, fontSize: 12, height: 1.5))),
                ]),
              ),
            ],
          ),
        ),
      ]),
    );
  }

  Widget _tile(BuildContext context, IconData i, Color c, String t, String s, bool sel, VoidCallback f, {Widget? trailing}) =>
      AppCard(
        radius: 24,
        onTap: f,
        border: Border.all(color: sel ? AppColors.primary : Colors.transparent, width: 2),
        child: Row(children: [
          Container(
            width: 46,
            height: 46,
            decoration: BoxDecoration(color: c.withValues(alpha: .14), borderRadius: BorderRadius.circular(15)),
            child: Icon(i, color: c),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(t, style: const TextStyle(fontWeight: FontWeight.w900)),
              Text(s, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: AppColors.gray, fontSize: 12)),
            ]),
          ),
          if (trailing != null) trailing else if (sel) const Icon(Icons.check_circle_rounded, color: AppColors.primary),
        ]),
      );

  void _cardSheet(BuildContext context) {
    final pay = context.read<PaymentController>();
    final num = TextEditingController();
    final holder = TextEditingController();
    final exp = TextEditingController();
    final cvv = TextEditingController();
    String? err;
    showAppSheet(
      context,
      (c) => StatefulBuilder(
        builder: (c, set) => SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(22, 0, 22, 22),
            child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
              const SheetHandle(),
              Text(context.t('add_card'), style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 19)),
              const SizedBox(height: 16),
              TextField(
                controller: num,
                keyboardType: TextInputType.number,
                textDirection: TextDirection.ltr,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly, LengthLimitingTextInputFormatter(16), _CardFmt()],
                decoration: InputDecoration(hintText: '0000 0000 0000 0000', prefixIcon: const Icon(Icons.credit_card_rounded)),
              ),
              const SizedBox(height: 12),
              TextField(controller: holder, decoration: InputDecoration(hintText: context.t('card_holder'))),
              const SizedBox(height: 12),
              Row(children: [
                Expanded(
                  child: TextField(
                    controller: exp,
                    keyboardType: TextInputType.number,
                    textDirection: TextDirection.ltr,
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly, LengthLimitingTextInputFormatter(4), _ExpFmt()],
                    decoration: const InputDecoration(hintText: 'MM/YY'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextField(
                    controller: cvv,
                    obscureText: true,
                    keyboardType: TextInputType.number,
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly, LengthLimitingTextInputFormatter(3)],
                    decoration: const InputDecoration(hintText: 'CVV'),
                  ),
                ),
              ]),
              if (err != null)
                Padding(
                  padding: const EdgeInsets.only(top: 10),
                  child: Text(err!, style: const TextStyle(color: AppColors.danger, fontWeight: FontWeight.w700, fontSize: 12.5)),
                ),
              const SizedBox(height: 18),
              PrimaryButton(
                label: context.t('save_card'),
                icon: Icons.lock_rounded,
                onTap: () {
                  final digits = num.text.replaceAll(' ', '');
                  if (digits.length != 16 || holder.text.trim().length < 3 || exp.text.length < 5 || cvv.text.length != 3) {
                    set(() => err = context.t('err_card'));
                    return;
                  }
                  // NOTE: only the last 4 digits are kept. Never store a full card number.
                  pay.saveCard(number: digits, holder: holder.text.trim());
                  Navigator.pop(c);
                  AppToast.success(context.t('card_saved'));
                },
              ),
            ]),
          ),
        ),
      ),
    );
  }

  void _walletSheet(BuildContext context) {
    final pay = context.read<PaymentController>();
    final phone = TextEditingController();
    String? err;
    showAppSheet(
      context,
      (c) => StatefulBuilder(
        builder: (c, set) => SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(22, 0, 22, 22),
            child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
              const SheetHandle(),
              Text(context.t('add_wallet'), style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 19)),
              const SizedBox(height: 16),
              TextField(
                controller: phone,
                keyboardType: TextInputType.phone,
                textDirection: TextDirection.ltr,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly, LengthLimitingTextInputFormatter(11)],
                decoration: InputDecoration(hintText: '01X XXXX XXXX', errorText: err, prefixIcon: const Icon(Icons.phone_iphone_rounded)),
              ),
              const SizedBox(height: 18),
              PrimaryButton(
                label: context.t('save'),
                onTap: () {
                  if (!RegExp(r'^01[0125][0-9]{8}$').hasMatch(phone.text)) {
                    set(() => err = context.t('err_phone'));
                    return;
                  }
                  pay.saveWallet(phone.text);
                  Navigator.pop(c);
                  AppToast.success(context.t('wallet_saved'));
                },
              ),
            ]),
          ),
        ),
      ),
    );
  }
}

class _CardFmt extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(TextEditingValue o, TextEditingValue n) {
    final d = n.text.replaceAll(' ', '');
    final b = StringBuffer();
    for (var i = 0; i < d.length; i++) {
      if (i > 0 && i % 4 == 0) b.write(' ');
      b.write(d[i]);
    }
    final s = b.toString();
    return TextEditingValue(text: s, selection: TextSelection.collapsed(offset: s.length));
  }
}

class _ExpFmt extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(TextEditingValue o, TextEditingValue n) {
    final d = n.text.replaceAll('/', '');
    final s = d.length > 2 ? '${d.substring(0, 2)}/${d.substring(2)}' : d;
    return TextEditingValue(text: s, selection: TextSelection.collapsed(offset: s.length));
  }
}

class _CardVisual extends StatelessWidget {
  const _CardVisual({required this.pay});
  final PaymentController pay;
  @override
  Widget build(BuildContext context) {
    return Container(
      height: 190,
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        gradient: AppColors.plumGradient,
        borderRadius: BorderRadius.circular(28),
        boxShadow: AppColors.softShadow(AppColors.plum, .35),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          const Icon(Icons.contactless_rounded, color: Colors.white70, size: 30),
          const Spacer(),
          Text(pay.cardBrand == 'visa' ? 'VISA' : 'MasterCard',
              style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontStyle: FontStyle.italic, fontSize: 20)),
        ]),
        const Spacer(),
        Directionality(
          textDirection: TextDirection.ltr,
          child: Text('••••  ••••  ••••  ${pay.cardLast4}',
              style: const TextStyle(color: Colors.white, fontSize: 22, letterSpacing: 2, fontWeight: FontWeight.w800)),
        ),
        const SizedBox(height: 10),
        Text(pay.cardHolder.toUpperCase(), style: const TextStyle(color: Colors.white70, fontWeight: FontWeight.w700, letterSpacing: 1)),
      ]),
    );
  }
}
