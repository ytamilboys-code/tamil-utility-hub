import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

/// Collects the current UMP consent before any ad request is made.
class ConsentManager {
  static bool canRequestAds = false;
  static final ValueNotifier<int> consentRevision = ValueNotifier<int>(0);

  static Future<void> _refreshCanRequestAds() async {
    canRequestAds = await ConsentInformation.instance.canRequestAds();
    consentRevision.value++;
  }

  static Future<bool> gather() async {
    final completer = Completer<bool>();
    final parameters = ConsentRequestParameters(
      consentDebugSettings: kDebugMode
          ? ConsentDebugSettings(
              debugGeography: DebugGeography.debugGeographyDisabled,
            )
          : null,
    );

    ConsentInformation.instance.requestConsentInfoUpdate(
      parameters,
      () async {
        await ConsentForm.loadAndShowConsentFormIfRequired((error) async {
          if (error != null) {
            debugPrint('UMP consent form: ${error.message}');
          }
          if (!completer.isCompleted) {
            await _refreshCanRequestAds();
            completer.complete(canRequestAds);
          }
        });
      },
      (error) async {
        debugPrint('UMP consent update: ${error.message}');
        if (!completer.isCompleted) {
          // Google permits using the previous consent state after an update
          // failure, so do not permanently suppress ads on a transient error.
          await _refreshCanRequestAds();
          completer.complete(canRequestAds);
        }
      },
    );
    return completer.future;
  }

  static Future<bool> isPrivacyOptionsRequired() async {
    return await ConsentInformation.instance.getPrivacyOptionsRequirementStatus() ==
        PrivacyOptionsRequirementStatus.required;
  }

  static Future<void> showPrivacyOptions() async {
    await ConsentForm.showPrivacyOptionsForm((error) {
      if (error != null) debugPrint('UMP privacy options: ${error.message}');
    });
    await _refreshCanRequestAds();
  }
}