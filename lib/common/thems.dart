import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:jobstags/common/colors.dart';

ThemeData lightTheme() {
  final ThemeData base = ThemeData.light();
  return base.copyWith(
    // ignore: deprecated_member_use
    scaffoldBackgroundColor: colors.backgroundLight,
    iconTheme: const IconThemeData(
      color: colors.backgroundDark,
    ),
    extensions: [
      CustomThemeExtension.lightMode,
    ],
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: colors.purpleLight,
        foregroundColor: colors.backgroundLight,
        splashFactory: NoSplash.splashFactory,
        elevation: 0.2,
        shadowColor: Colors.transparent,
      ),
    ),
    bottomSheetTheme: const BottomSheetThemeData(
      backgroundColor: colors.backgroundLight,
      modalBackgroundColor: colors.backgroundLight,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(20),
        ),
      ),
    ),
    appBarTheme: const AppBarTheme(
      backgroundColor: colors.backgroundLight,
      systemOverlayStyle: SystemUiOverlayStyle(
        statusBarBrightness: Brightness.dark,
        systemNavigationBarIconBrightness: Brightness.dark,
        systemNavigationBarColor: colors.backgroundLight,
        statusBarIconBrightness: Brightness.light,
        systemStatusBarContrastEnforced: true,
        systemNavigationBarContrastEnforced: true,
      ),
      titleTextStyle: TextStyle(
        color: colors.backgroundDark,
        fontSize: 22,
      ),
      iconTheme: IconThemeData(
        color: colors.backgroundDark,
      ),
    ),
    colorScheme: const ColorScheme(
        brightness: Brightness.dark,
        primary: colors.purpleLight,
        onPrimary: colors.backgroundDark,
        secondary: colors.greenLight,
        onSecondary: colors.backgroundDark,
        error: Colors.red,
        onError: Colors.red,
        surface: colors.greyBackgroundLight,
        onSurface: colors.greyBackgroundLight),
    brightness: Brightness.dark,
  );
}

ThemeData darkTheme() {
  final ThemeData base = ThemeData.dark();
  return base.copyWith(
    // ignore: deprecated_member_use
    scaffoldBackgroundColor: colors.backgroundDark,
    iconTheme: const IconThemeData(
      color: colors.backgroundLight,
    ),
    extensions: [
      CustomThemeExtension.darkMode,
    ],
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: colors.purpleDark,
        foregroundColor: colors.backgroundDark,
        splashFactory: NoSplash.splashFactory,
        elevation: 0.2,
        shadowColor: const Color(0x00000000),
      ),
    ),
    bottomSheetTheme: const BottomSheetThemeData(
      backgroundColor: colors.greyBackgroundDark,
      modalBackgroundColor: colors.greyBackgroundDark,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(20),
        ),
      ),
    ),
    appBarTheme: const AppBarTheme(
      backgroundColor: colors.backgroundDark,
      systemOverlayStyle: SystemUiOverlayStyle(
        statusBarBrightness: Brightness.light,
        systemNavigationBarIconBrightness: Brightness.light,
        systemNavigationBarColor: colors.backgroundDark,
        statusBarIconBrightness: Brightness.light,
        systemStatusBarContrastEnforced: true,
        systemNavigationBarContrastEnforced: true,
      ),
      actionsIconTheme: IconThemeData(
        color: colors.backgroundLight,
      ),
      titleTextStyle: TextStyle(
        color: colors.backgroundLight,
        fontSize: 22,
      ),
      iconTheme: IconThemeData(
        color: colors.backgroundLight,
      ),
    ),
    colorScheme: const ColorScheme(
      brightness: Brightness.dark,
      primary: colors.purpleDark,
      onPrimary: colors.backgroundDark,
      secondary: colors.greenDark,
      onSecondary: colors.backgroundLight,
      error: Colors.red,
      onError: Colors.red,
      surface: colors.greyBackgroundDark,
      onSurface: colors.greyBackgroundDark,
    ),
    brightness: Brightness.light,
  );
}

extension ExtendedTheme on BuildContext {
  CustomThemeExtension get theme {
    return Theme.of(this).extension<CustomThemeExtension>()!;
  }
}

class CustomThemeExtension extends ThemeExtension<CustomThemeExtension> {
  static const lightMode = CustomThemeExtension(
    greyColor: colors.greyLight,
    langColor: colors.purpleLight,
    blueColor: colors.blueLight,
    backgroundColor: colors.backgroundLight,
    greenColor: colors.greenLight,
    greyBackground: colors.greyBackgroundLight,
  );
  static const darkMode = CustomThemeExtension(
    greyColor: colors.greyDark,
    langColor: colors.purpleDark,
    blueColor: colors.blueDark,
    backgroundColor: colors.backgroundDark,
    greenColor: colors.greenDark,
    greyBackground: colors.greyBackgroundDark,
  );
  final Color? greyColor;
  final Color? langColor;
  final Color? blueColor;
  final Color? backgroundColor;
  final Color? greenColor;
  final Color? greyBackground;

  const CustomThemeExtension({
    this.greyColor,
    this.langColor,
    this.blueColor,
    this.backgroundColor,
    this.greenColor,
    this.greyBackground,
  });

  @override
  ThemeExtension<CustomThemeExtension> copyWith({
    Color? greyColor,
    Color? langColor,
    Color? blueColor,
    Color? backgroundColor,
    Color? greenColor,
    Color? greyBackground,
  }) {
    return CustomThemeExtension(
      greenColor: greenColor ?? this.greenColor,
      greyColor: greyColor ?? this.greyColor,
      blueColor: blueColor ?? this.blueColor,
      backgroundColor: backgroundColor ?? this.backgroundColor,
      langColor: langColor ?? this.langColor,
      greyBackground: greyBackground ?? this.greyBackground,
    );
  }

  @override
  ThemeExtension<CustomThemeExtension> lerp(
      covariant ThemeExtension<CustomThemeExtension>? other, double t) {
    if (other is! CustomThemeExtension) return this;
    return CustomThemeExtension(
      greyColor: Color.lerp(greyColor, other.greyColor, t),
      greenColor: Color.lerp(greenColor, other.greenColor, t),
      langColor: Color.lerp(langColor, other.langColor, t),
      backgroundColor: Color.lerp(backgroundColor, other.backgroundColor, t),
      blueColor: Color.lerp(blueColor, other.blueColor, t),
      greyBackground: Color.lerp(greyBackground, other.greyBackground, t),
    );
  }
}
