import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

/// A labelled numeric input paired with a slider, kept in sync both ways.
///
/// The text field is the source of truth (it accepts values outside the
/// slider's range, e.g. a ₹5 Cr home loan); the slider is a fast way to
/// explore and simply clamps when the typed value is beyond its track.
class SliderField extends StatefulWidget {
  const SliderField({
    super.key,
    required this.label,
    required this.text,
    required this.onChanged,
    required this.min,
    required this.max,
    required this.divisions,
    required this.formatSliderValue,
    required this.parse,
    required this.minLabel,
    required this.maxLabel,
    this.icon,
    this.prefix,
    this.suffix,
    this.trailing,
    this.errorText,
    this.hint,
    this.inputFormatters = const [],
    this.decimal = false,
  });

  final String label;
  final IconData? icon;
  final String text;
  final ValueChanged<String> onChanged;
  final double min;
  final double max;
  final int divisions;
  final String Function(double) formatSliderValue;
  final double? Function(String) parse;
  final String minLabel;
  final String maxLabel;
  final String? prefix;
  final String? suffix;
  final Widget? trailing;
  final String? errorText;
  final String? hint;
  final List<TextInputFormatter> inputFormatters;
  final bool decimal;

  @override
  State<SliderField> createState() => _SliderFieldState();
}

class _SliderFieldState extends State<SliderField> {
  late final TextEditingController _ctrl = TextEditingController(
    text: widget.text,
  );

  @override
  void didUpdateWidget(covariant SliderField old) {
    super.didUpdateWidget(old);
    // Text changed from outside (slider, unit switch, reset): sync the field.
    if (widget.text != _ctrl.text) {
      _ctrl.value = TextEditingValue(
        text: widget.text,
        selection: TextSelection.collapsed(offset: widget.text.length),
      );
    }
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final parsed = widget.parse(widget.text);
    final sliderValue = (parsed ?? widget.min).clamp(widget.min, widget.max);
    final muted = theme.textTheme.bodySmall?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            if (widget.icon != null) ...[
              Icon(widget.icon, size: 18, color: theme.colorScheme.primary),
              const SizedBox(width: 8),
            ],
            Expanded(
              child: Text(
                widget.label,
                style: theme.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            if (widget.trailing != null) widget.trailing!,
          ],
        ),
        const SizedBox(height: 10),
        TextField(
          controller: _ctrl,
          onChanged: widget.onChanged,
          keyboardType: TextInputType.numberWithOptions(
            decimal: widget.decimal,
          ),
          textInputAction: TextInputAction.next,
          inputFormatters: [
            FilteringTextInputFormatter.allow(
              widget.decimal ? RegExp(r'[0-9.,]') : RegExp(r'[0-9,]'),
            ),
            LengthLimitingTextInputFormatter(15),
            ...widget.inputFormatters,
          ],
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w600,
          ),
          decoration: InputDecoration(
            hintText: widget.hint,
            prefixText: widget.prefix,
            suffixText: widget.suffix,
            errorText: widget.errorText,
          ),
        ),
        Padding(
          padding: const EdgeInsets.only(top: 4),
          child: Slider(
            value: sliderValue.toDouble(),
            min: widget.min,
            max: widget.max,
            divisions: widget.divisions,
            semanticFormatterCallback: widget.formatSliderValue,
            onChanged: (v) => widget.onChanged(widget.formatSliderValue(v)),
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(widget.minLabel, style: muted),
              Text(widget.maxLabel, style: muted),
            ],
          ),
        ),
      ],
    );
  }
}
