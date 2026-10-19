import 'package:flutter/material.dart';

// Adapted from the owner's NeuroRoute Canva reference: cobalt / silver / white.
const workspaceBackground = Color(0xFFE8E8E8);
const ink = Color(0xFF121824);
const mutedInk = Color(0xFF4B5260);
const cobalt = Color(0xFF0054C9);
const focus = Color(0xFF003F99);
const controlBorder = Color(0xFF62666D);
const surfaceMuted = Color(0xFFE5EEFC);
const surfaceHover = Color(0xFFC2DCFF);
const decorativeBorder = Color(0xFFB7BCC4);
const errorInk = Color(0xFFA01C35);
const silver = Color(0xFFCDCDCD);

const _buttonTextStyle = TextStyle(
  fontFamily: 'Roboto',
  fontSize: 16,
  fontWeight: FontWeight.w600,
);

const _shape = RoundedRectangleBorder(
  side: BorderSide(color: decorativeBorder),
  borderRadius: BorderRadius.all(Radius.circular(3)),
);

ButtonStyle _secondaryButtonStyle() =>
    OutlinedButton.styleFrom(
      foregroundColor: ink,
      textStyle: _buttonTextStyle,
      minimumSize: const Size(48, 48),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      side: const BorderSide(color: controlBorder),
      shape: _shape,
    ).copyWith(
      side: WidgetStateProperty.resolveWith(
        (states) => states.contains(WidgetState.focused)
            ? const BorderSide(color: focus, width: 2)
            : const BorderSide(color: controlBorder),
      ),
      overlayColor: WidgetStateProperty.resolveWith(
        (states) => states.contains(WidgetState.focused) ? surfaceHover : null,
      ),
    );

final appTheme = ThemeData(
  useMaterial3: true,
  scaffoldBackgroundColor: workspaceBackground,
  focusColor: surfaceHover,
  hoverColor: surfaceMuted,
  materialTapTargetSize: MaterialTapTargetSize.padded,
  visualDensity: VisualDensity.standard,
  appBarTheme: const AppBarTheme(
    backgroundColor: cobalt,
    foregroundColor: Colors.white,
    iconTheme: IconThemeData(color: Colors.white),
    actionsIconTheme: IconThemeData(color: Colors.white),
    titleTextStyle: TextStyle(
      fontFamily: 'Roboto',
      fontSize: 18,
      fontWeight: FontWeight.w700,
      color: Colors.white,
      letterSpacing: .2,
    ),
    surfaceTintColor: Colors.transparent,
  ),
  cardTheme: const CardThemeData(
    color: Colors.white,
    elevation: 0,
    shape: _shape,
    surfaceTintColor: Colors.transparent,
  ),
  dialogTheme: const DialogThemeData(
    backgroundColor: Colors.white,
    surfaceTintColor: Colors.transparent,
    shape: _shape,
  ),
  colorScheme: ColorScheme.fromSeed(seedColor: focus).copyWith(
    primary: cobalt,
    onPrimary: Colors.white,
    surface: Colors.white,
    onSurface: ink,
    error: errorInk,
    onError: Colors.white,
    onSurfaceVariant: mutedInk,
    surfaceContainerHighest: surfaceMuted,
    outline: controlBorder,
  ),
  iconButtonTheme: IconButtonThemeData(
    style:
        IconButton.styleFrom(
          minimumSize: const Size(48, 48),
          foregroundColor: ink,
          highlightColor: surfaceHover,
        ).copyWith(
          side: WidgetStateProperty.resolveWith(
            (states) => states.contains(WidgetState.focused)
                ? const BorderSide(color: focus, width: 2)
                : null,
          ),
        ),
  ),
  outlinedButtonTheme: OutlinedButtonThemeData(style: _secondaryButtonStyle()),
  textButtonTheme: TextButtonThemeData(
    style:
        TextButton.styleFrom(
          foregroundColor: ink,
          textStyle: _buttonTextStyle,
          minimumSize: const Size(48, 48),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          shape: _shape,
        ).copyWith(
          side: WidgetStateProperty.resolveWith(
            (states) => states.contains(WidgetState.focused)
                ? const BorderSide(color: focus, width: 2)
                : null,
          ),
        ),
  ),
  inputDecorationTheme: InputDecorationTheme(
    filled: true,
    fillColor: Colors.white,
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(3),
      borderSide: const BorderSide(color: controlBorder),
    ),
    enabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(3),
      borderSide: const BorderSide(color: controlBorder),
    ),
    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(3),
      borderSide: const BorderSide(color: focus, width: 2),
    ),
  ),
  filledButtonTheme: FilledButtonThemeData(
    style:
        FilledButton.styleFrom(
          textStyle: _buttonTextStyle,
          minimumSize: const Size(44, 48),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(3)),
        ).copyWith(
          side: WidgetStateProperty.resolveWith(
            (states) => states.contains(WidgetState.focused)
                ? const BorderSide(color: focus, width: 3)
                : null,
          ),
        ),
  ),
  textTheme: const TextTheme(
    bodyLarge: TextStyle(fontSize: 16, color: ink),
    bodyMedium: TextStyle(fontSize: 16, color: ink),
    bodySmall: TextStyle(fontSize: 14, color: mutedInk),
    titleMedium: TextStyle(
      fontSize: 18,
      fontWeight: FontWeight.w600,
      color: ink,
    ),
    titleLarge: TextStyle(
      fontSize: 22,
      fontWeight: FontWeight.w700,
      color: cobalt,
    ),
    headlineMedium: TextStyle(
      fontSize: 32,
      fontWeight: FontWeight.w800,
      letterSpacing: -.7,
      color: cobalt,
    ),
  ),
);
