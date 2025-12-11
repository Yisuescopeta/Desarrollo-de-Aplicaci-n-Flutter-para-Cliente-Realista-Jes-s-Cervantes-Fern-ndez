// Componente Campo de Texto Personalizado
// Input estilizado para formularios

import 'package:flutter/material.dart';
import '../configuracion/tema.dart';

class CampoTextoPersonalizado extends StatelessWidget {
  final TextEditingController? controller;
  final String? label;
  final String? hint;
  final IconData? prefixIcon;
  final Widget? suffixIcon;
  final bool obscureText;
  final TextInputType? keyboardType;
  final String? Function(String?)? validator;
  final void Function(String)? onChanged;
  final int maxLines;
  final bool enabled;
  final bool autofocus;

  const CampoTextoPersonalizado({
    super.key,
    this.controller,
    this.label,
    this.hint,
    this.prefixIcon,
    this.suffixIcon,
    this.obscureText = false,
    this.keyboardType,
    this.validator,
    this.onChanged,
    this.maxLines = 1,
    this.enabled = true,
    this.autofocus = false,
  });

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      obscureText: obscureText,
      keyboardType: keyboardType,
      validator: validator,
      onChanged: onChanged,
      maxLines: maxLines,
      enabled: enabled,
      autofocus: autofocus,
      style: Theme.of(context).textTheme.bodyLarge,
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        prefixIcon: prefixIcon != null
            ? Icon(prefixIcon, color: TemaApp.colorTextoSecundario)
            : null,
        suffixIcon: suffixIcon,
        filled: true,
        fillColor: enabled
            ? Theme.of(context).scaffoldBackgroundColor
            : TemaApp.colorBorde.withOpacity(0.3),
        contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(TemaApp.radioBoton),
          borderSide: const BorderSide(color: TemaApp.colorBorde),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(TemaApp.radioBoton),
          borderSide: const BorderSide(color: TemaApp.colorBorde),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(TemaApp.radioBoton),
          borderSide: const BorderSide(color: TemaApp.colorPrimario, width: 2),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(TemaApp.radioBoton),
          borderSide: const BorderSide(color: TemaApp.colorError),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(TemaApp.radioBoton),
          borderSide: const BorderSide(color: TemaApp.colorError, width: 2),
        ),
      ),
    );
  }
}
