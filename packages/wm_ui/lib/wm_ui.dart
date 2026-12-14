import 'dart:ui' show FontFeature;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class WmPrimaryButton extends StatelessWidget {
  const WmPrimaryButton(
      {super.key, required this.label, required this.onPressed, this.icon});
  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  @override
  Widget build(BuildContext context) => SizedBox(
      width: double.infinity,
      height: 52,
      child: FilledButton.icon(
          onPressed: onPressed,
          icon: icon == null ? const SizedBox.shrink() : Icon(icon),
          label: Text(label,
              style:
                  const TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
          style: FilledButton.styleFrom(shape: const StadiumBorder())));
}

class WmStatusChip extends StatelessWidget {
  const WmStatusChip(this.status, {super.key});
  final String status;
  @override
  Widget build(BuildContext context) {
    final normalized = status.toLowerCase();
    final c = normalized == 'paid' ||
            normalized == 'active' ||
            normalized == 'verified'
        ? const Color(0xFF0E6337)
        : normalized == 'pending' || normalized == 'in review'
            ? const Color(0xFF9A6500)
            : normalized == 'failed'
                ? const Color(0xFFB3261E)
                : Theme.of(context).colorScheme.onSurfaceVariant;
    return Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        decoration: BoxDecoration(
            color: c.withValues(alpha: .12),
            borderRadius: BorderRadius.circular(999)),
        child: Text(status,
            style: TextStyle(
                color: c, fontSize: 12, fontWeight: FontWeight.w600)));
  }
}

class WmAmount extends StatelessWidget {
  const WmAmount(this.amount, {super.key, this.obscured = false});
  final String amount;
  final bool obscured;
  @override
  Widget build(BuildContext context) => Text(obscured ? 'USD ••••••' : amount,
      style: Theme.of(context)
          .textTheme
          .displayLarge
          ?.copyWith(fontFeatures: const [FontFeature.tabularFigures()]),
      semanticsLabel: obscured ? 'Balance hidden' : amount);
}

class WmStepIndicator extends StatelessWidget {
  const WmStepIndicator(
      {super.key, required this.current, required this.total});
  final int current, total;
  @override
  Widget build(BuildContext context) => Row(
        children: List.generate(
          total,
          (i) => Expanded(
            child: Container(
              height: 4,
              margin: const EdgeInsets.only(right: 5),
              decoration: BoxDecoration(
                color: i < current
                    ? Theme.of(context).colorScheme.primary
                    : Theme.of(context).colorScheme.outlineVariant,
                borderRadius: BorderRadius.circular(4),
              ),
            ),
          ),
        ),
      );
}

/// Platform-neutral wallet action. The caller supplies the correct platform label.
class WmWalletButton extends StatelessWidget {
  const WmWalletButton(
      {super.key,
      required this.label,
      required this.onPressed,
      this.enabled = true});
  final String label;
  final VoidCallback? onPressed;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final isApple = label.toLowerCase().contains('apple');
    final background = isApple ? Colors.black : Colors.white;
    final foreground = isApple ? Colors.white : const Color(0xFF202124);
    return SizedBox(
      height: 52,
      width: double.infinity,
      child: OutlinedButton.icon(
        onPressed: enabled ? onPressed : null,
        icon: Icon(isApple ? Icons.account_balance_wallet : Icons.wallet,
            color: foreground),
        label: Text(label,
            textAlign: TextAlign.center,
            style: TextStyle(color: foreground, fontWeight: FontWeight.w600)),
        style: OutlinedButton.styleFrom(
          backgroundColor: background,
          side: BorderSide(
              color: isApple ? Colors.black : const Color(0xFFDADCE0)),
          shape: const StadiumBorder(),
        ),
      ),
    );
  }
}

class WmCardTile extends StatelessWidget {
  const WmCardTile(
      {super.key,
      required this.title,
      required this.subtitle,
      required this.status,
      this.onTap});
  final String title, subtitle, status;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => Card(
        child: ListTile(
          leading: const Icon(Icons.credit_card_outlined, size: 28),
          title: Text(title),
          subtitle: Text(subtitle),
          trailing: WmStatusChip(status),
          onTap: onTap,
        ),
      );
}

class WmListRow extends StatelessWidget {
  const WmListRow(
      {super.key,
      required this.title,
      required this.subtitle,
      this.trailing,
      this.leading,
      this.onTap});
  final String title, subtitle;
  final Widget? trailing, leading;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => ListTile(
        leading: leading,
        title: Text(title),
        subtitle: Text(subtitle),
        trailing: trailing,
        onTap: onTap,
      );
}

class WmSegmentedControl extends StatelessWidget {
  const WmSegmentedControl(
      {super.key,
      required this.values,
      required this.selected,
      required this.onChanged});
  final List<String> values;
  final String selected;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) => SegmentedButton<String>(
        segments: values
            .map((value) =>
                ButtonSegment<String>(value: value, label: Text(value)))
            .toList(),
        selected: {selected},
        onSelectionChanged: (selection) => onChanged(selection.first),
      );
}

class WmCodeInput extends StatelessWidget {
  const WmCodeInput({super.key, required this.controller, this.onChanged});
  final TextEditingController controller;
  final ValueChanged<String>? onChanged;

  @override
  Widget build(BuildContext context) => TextField(
        controller: controller,
        onChanged: onChanged,
        keyboardType: TextInputType.number,
        textInputAction: TextInputAction.done,
        autofillHints: const [AutofillHints.oneTimeCode],
        maxLength: 6,
        inputFormatters: [
          FilteringTextInputFormatter.digitsOnly,
          LengthLimitingTextInputFormatter(6)
        ],
        decoration: const InputDecoration(
            labelText: '6-digit verification code',
            hintText: 'Enter code',
            counterText: ''),
      );
}

class WmCameraFrame extends StatelessWidget {
  const WmCameraFrame(
      {super.key,
      this.child,
      this.label = 'Position your document within the frame'});
  final Widget? child;
  final String label;

  @override
  Widget build(BuildContext context) => Semantics(
        label: label,
        child: Container(
          constraints: const BoxConstraints(minHeight: 180),
          width: double.infinity,
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.surfaceContainerHighest,
            border: Border.all(color: Theme.of(context).colorScheme.outline),
            borderRadius: BorderRadius.circular(12),
          ),
          child: child ??
              const Center(
                  child: Icon(Icons.document_scanner_outlined, size: 42)),
        ),
      );
}
