import 'package:flutter/foundation.dart';

class AdUnitIds {
  // Google demo IDs are used by debug/profile builds. Never click live ads
  // during development; release builds use the verified AdMob units below.
  static String get banner => !kReleaseMode
      ? 'ca-app-pub-3940256099942544/6300978111'
      : 'ca-app-pub-5188079514897026/7248278394';

  static String get interstitial => !kReleaseMode
      ? 'ca-app-pub-3940256099942544/1033173712'
      : 'ca-app-pub-5188079514897026/6502172933';

  static String get rewarded => !kReleaseMode
      ? 'ca-app-pub-3940256099942544/5354046379'
      : 'ca-app-pub-5188079514897026/2809118748';
}