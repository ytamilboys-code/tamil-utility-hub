import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../ads/consent_manager.dart';
import '../services/remote_service.dart';

class AboutScreen extends StatelessWidget {
  final AppConfig config;
  const AboutScreen({super.key, required this.config});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Tamil Utility Hub',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 4),
                const Text(
                  'தமிழ் பயனுள்ள கருவிகள் • பதிப்பு 1.0.0',
                  style: TextStyle(color: Colors.black54),
                ),
                const SizedBox(height: 12),
                Text(config.announcementEn),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        Card(
          child: Column(
            children: [
              ListTile(
                leading: const Icon(Icons.privacy_tip_outlined),
                title: const Text('தனியுரிமைக் கொள்கை (Privacy Policy)'),
                subtitle: Text(config.privacyPolicyUrl),
                trailing: const Icon(Icons.open_in_new_rounded),
                onTap: () async {
                  final uri = Uri.tryParse(config.privacyPolicyUrl);
                  if (uri != null) {
                    await launchUrl(uri, mode: LaunchMode.externalApplication);
                  }
                },
              ),
              const Divider(height: 1),
              ListTile(
                leading: const Icon(Icons.tune_rounded),
                title: const Text('விளம்பர தனியுரிமை விருப்பங்கள்'),
                subtitle: const Text('Ad privacy choices'),
                onTap: () async {
                  if (await ConsentManager.isPrivacyOptionsRequired()) {
                    await ConsentManager.showPrivacyOptions();
                  }
                },
              ),
              const Divider(height: 1),
              ListTile(
                leading: const Icon(Icons.language_rounded),
                title: const Text('Tamil Boss Today வலைப்பதிவு'),
                subtitle: const Text('https://tamilbosstoday.blogspot.com/'),
                trailing: const Icon(Icons.open_in_new_rounded),
                onTap: () async {
                  final uri = Uri.parse('https://tamilbosstoday.blogspot.com/');
                  await launchUrl(uri, mode: LaunchMode.externalApplication);
                },
              ),
            ],
          ),
        ),
      ],
    );
  }
}