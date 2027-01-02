import 'package:flutter/material.dart';
import 'package:solar_icons_flutter/solar_icons_flutter.dart';

// Single icon source; widgets never reference Icons.* or package icons
// directly. Solar icon fonts cover UI glyphs (tree-shaken per used glyph
// at release build); bundled SVGs handle domain-specific Islamic icons.
abstract final class AppIcons {
  // Navigation
  static const IconData home = SolarIconsBold.home;

  // Actions
  static const IconData close = SolarIconsBold.close;
  static const IconData add = SolarIconsBold.add;
  static const IconData minus = SolarIconsBold.minus;
  static const IconData info = SolarIconsBold.infoCircle;
  static const IconData more = SolarIconsBold.menuDots;
  static const IconData moreVertical = Icons.more_vert_rounded;
  // Theme modes
  static const IconData themeLight = SolarIconsBold.sun;
  static const IconData themeDark = SolarIconsBold.moon;
  static const IconData themeSystem = Icons.phone_android_rounded;
  // Flipped manually under RTL in AppBackButton (Solar icons do not set
  // matchTextDirection).
  static const IconData back = SolarIconsBold.altArrowLeft;
  // Plain chevrons for inline prev/next labels.
  static const IconData chevronStart = SolarIconsBold.altArrowLeft;
  static const IconData chevronEnd = SolarIconsBold.altArrowRight;
  static const IconData arrowForward = SolarIconsBold.altArrowLeft;
  static const IconData check = SolarIconsBold.unread;
  static const IconData checkCircle = SolarIconsBold.checkCircle;
  static const IconData bookmark = SolarIconsBold.bookmark;
  static const IconData tafsir = SolarIconsBold.notes;
  static const IconData play = SolarIconsBold.play;
  static const IconData pause = SolarIconsBold.pause;
  static const IconData microphone = SolarIconsBold.microphone;
  static const IconData clock = SolarIconsBold.clockCircle;
  static const IconData edit = SolarIconsBold.pen;
  static const IconData delete = SolarIconsBold.trashBinMinimalistic;
  static const IconData refresh = SolarIconsBold.restartCircle;
  static const IconData copy = SolarIconsBold.copy;
  static const IconData share = SolarIconsBold.share;
  static const IconData fingerprint = Icons.fingerprint_rounded;
  static const IconData volume = SolarIconsBold.volume;
  static const IconData lock = SolarIconsBold.lockKeyhole;
  static const IconData error = SolarIconsBold.dangerCircle;
  static const IconData empty = SolarIconsBold.inbox;
  static const IconData search = SolarIconsBold.magnifier;
  static const IconData settings = SolarIconsBold.settingsMinimalistic;
  static const IconData listCheck = SolarIconsBold.listCheck;
  static const IconData listAdd = Icons.playlist_add_rounded;
  static const IconData drag = SolarIconsBold.reorder2;

  // Qibla & Location
  static const IconData compass = SolarIconsBold.compass;
  static const IconData screenRotation = Icons.screen_rotation_rounded;
  static const IconData location = SolarIconsBold.mapPoint;
  static const IconData locationOff = SolarIconsBold.mapPointRemove;
  static const IconData gpsNotFixed = SolarIconsBold.gps;

  // Adhkar categories
  static const IconData morning = SolarIconsBold.sunrise;
  static const IconData evening = SolarIconsBold.sunset;
  static const IconData sleep = SolarIconsBold.moonSleep;
  static const IconData wakingUp = SolarIconsBold.alarm;
  static const IconData clothes = SolarIconsBold.hanger2;

  // Stats & Streaks
  static const IconData calendarToday = Icons.calendar_today_rounded;
  static const IconData flame = Icons.local_fire_department_rounded;
  static const IconData award = Icons.workspace_premium_rounded;
}
