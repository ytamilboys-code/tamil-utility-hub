import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

/// Collects the current UMP consent before any ad request is made.
class ConsentManager {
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
            completer.complete(await ConsentInformation.instance.canRequestAds());
          }
        });
      },
      (error) async {
        debugPrint('UMP consent update: ${error.message}');
        if (!completer.isCompleted) {
          // Google permits using the previous consent state after an update
          // failure, so do not permanently suppress ads on a transient error.
          completer.complete(await ConsentInformation.instance.canRequestAds());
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
  }
}