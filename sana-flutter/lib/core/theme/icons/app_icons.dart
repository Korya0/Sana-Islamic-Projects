import 'package:flutter/material.dart';
import 'package:flutter_islamic_icons/flutter_islamic_icons.dart';
import 'package:solar_icons_flutter/solar_icons_flutter.dart';

// Single icon source; widgets never reference Icons.* or package icons
// directly. Mirrors the old app's approach: Solar icon fonts for UI
// icons and Flutter Islamic icons for the adhkar-category glyphs. Both
// fonts are tree-shaken per used glyph at release build.
abstract final class AppIcons {
  // Navigation
  static const IconData home = SolarIconsBold.home;

  // Actions
  static const IconData close = SolarIconsBold.close;
  static const IconData add = SolarIconsBold.add;
  static const IconData minus = SolarIconsBold.minus;
  static const IconData info = SolarIconsBold.infoCircle;
  static const IconData more = SolarIconsBold.menuDots;
  // Mirrored automatically under RTL (matchTextDirection).
  static const IconData back = Icons.arrow_back_ios_new_rounded;
  // Plain chevrons for inline prev/next labels; draw them with
  // matchTextDirection so RTL points toward the start/end edge.
  static const IconData chevronStart = Icons.chevron_left;
  static const IconData chevronEnd = Icons.chevron_right;
  static const IconData arrowForward = SolarIconsBold.altArrowLeft;
  static const IconData check = Icons.check_rounded;
  static const IconData checkCircle = SolarIconsBold.checkCircle;
  static const IconData bookmark = SolarIconsBold.bookmark;
  static const IconData tafsir = SolarIconsBold.notes;
  static const IconData customCategory = FlutterIslamicIcons.solidTasbih;
  static const IconData play = SolarIconsBold.play;
  static const IconData pause = SolarIconsBold.pause;
  static const IconData microphone = SolarIconsBold.microphone;
  static const IconData clock = SolarIconsBold.clockCircle;
  static const IconData edit = SolarIconsOutline.pen;
  static const IconData delete = SolarIconsBold.trashBinMinimalistic;
  static const IconData refresh = SolarIconsBold.restartCircle;
  static const IconData copy = SolarIconsOutline.copy;
  static const IconData fingerprint = Icons.fingerprint_rounded;
  static const IconData volume = SolarIconsBold.volume;
  static const IconData lock = SolarIconsBold.lockKeyhole;
  static const IconData error = SolarIconsBold.dangerCircle;
  static const IconData empty = SolarIconsBold.inbox;
  static const IconData search = Icons.search;
  static const IconData settings = SolarIconsBold.settingsMinimalistic;
  static const IconData listCheck = SolarIconsBold.listCheck;
  static const IconData drag = SolarIconsBold.reorder2;

  // Qibla & Location
  static const IconData compass = SolarIconsBold.compass;
  static const IconData location = SolarIconsBold.mapPoint;
  static const IconData locationOff = SolarIconsBold.mapPointRemove;
  static const IconData gpsNotFixed = SolarIconsBold.gps;
  static const IconData kaaba = FlutterIslamicIcons.solidKaaba;
  static const IconData namesOfAllah = FlutterIslamicIcons.solidAllah;

  // Adhkar categories
  static const IconData morning = SolarIconsBold.sunrise;
  static const IconData evening = SolarIconsBold.sunset;
  static const IconData afterPrayer = FlutterIslamicIcons.solidTasbihHand;
  static const IconData sleep = SolarIconsBold.moonSleep;
  static const IconData wakingUp = SolarIconsBold.alarm;
  static const IconData mosque = FlutterIslamicIcons.solidMosque;
  static const IconData clothes = SolarIconsBold.hanger2;
  static const IconData openingSupplication = FlutterIslamicIcons.solidSajadah;
}
