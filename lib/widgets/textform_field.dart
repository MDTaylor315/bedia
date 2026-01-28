import 'package:flutter/material.dart';
import 'package:intruder_alert/theme/app_theme.dart';

class TextFormFieldWidget extends StatefulWidget {
  final TextEditingController controller;
  final String labelText;
  final String hintText;
  final bool obscureText;
  final String? Function(String?)? validator;
  final Widget? suffixIcon;
  final TextInputType? keyboardType;

  const TextFormFieldWidget(
      {super.key,
      required this.controller,
      required this.labelText,
      required this.hintText,
      this.obscureText = false,
      this.validator,
      this.suffixIcon,
      this.keyboardType});

  @override
  State<TextFormFieldWidget> createState() => _TextFormFieldWidgetState();
}

class _TextFormFieldWidgetState extends State<TextFormFieldWidget> {
  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          widget.labelText,
          style: Theme.of(context)
              .textTheme
              .displaySmall!
              .copyWith(color: AppTheme.primaryTextColor),
        ),
        const SizedBox(height: 8),
        TextFormField(
          controller: widget.controller,
          obscureText: widget.obscureText,
          validator: widget.validator,
          decoration: InputDecoration(
            hintText: widget.hintText,
            suffixIcon: widget.suffixIcon,
          ),
          keyboardType: widget.keyboardType,
          style: TextStyle(color: AppTheme.primaryTextColor, fontSize: 13),
        ),
      ],
    );
  }
}
