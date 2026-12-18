import 'dart:ui';

final class Appearance {
  const Appearance({
    this.fontFamily,
    this.accentColor,
    this.buttonBackgroundColor,
    this.buttonTitleColor,
    this.buttonBorderColor,
    this.secondaryButtonBackgroundColor,
    this.secondaryButtonTitleColor,
    this.secondaryButtonBorderColor,
    this.disableButtonBackgroundColor,
    this.disableButtonTitleColor,
    this.checkboxColor,
  });

  final String? fontFamily;
  final Color? accentColor;
  final Color? buttonBackgroundColor;
  final Color? buttonTitleColor;
  final Color? buttonBorderColor;
  final Color? secondaryButtonBackgroundColor;
  final Color? secondaryButtonTitleColor;
  final Color? secondaryButtonBorderColor;
  final Color? disableButtonBackgroundColor;
  final Color? disableButtonTitleColor;
  final Color? checkboxColor;
}
