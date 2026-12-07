import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

const kBg = Color(0xFF07070D);
const kSurface = Color(0xFF10101A);
const kText = Color(0xFFEDEDF5);
const kMuted = Color(0xFF9A9AB0);

extension ColorOpacity on Color {
  /// Same colour with the given opacity (0..1). Avoids deprecated APIs.
  Color o(double opacity) => withAlpha((opacity.clamp(0.0, 1.0) * 255).round());
}

TextStyle display(
  double size, {
  Color color = kText,
  FontWeight weight = FontWeight.w700,
  double height = 1.05,
}) =>
    GoogleFonts.spaceGrotesk(
      fontSize: size,
      color: color,
      fontWeight: weight,
      height: height,
      letterSpacing: -size * 0.03,
    );

TextStyle bodyText(
  double size, {
  Color color = kMuted,
  FontWeight weight = FontWeight.w400,
  double height = 1.6,
}) =>
    GoogleFonts.inter(
      fontSize: size,
      color: color,
      fontWeight: weight,
      height: height,
    );

TextStyle mono(
  double size, {
  Color color = kMuted,
  FontWeight weight = FontWeight.w500,
  double height = 1.5,
}) =>
    GoogleFonts.jetBrainsMono(
      fontSize: size,
      color: color,
      fontWeight: weight,
      height: height,
    );

bool isMobile(BuildContext context) => MediaQuery.sizeOf(context).width < 860;
