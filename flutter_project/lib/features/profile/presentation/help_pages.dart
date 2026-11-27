// AI-assisted change: Help and FAQ, terms of use, privacy policy and about pages for the profile's support section.
import 'package:flutter/material.dart';

import '../../../core/theme/app_theme.dart';
import '../../../shared/widgets/app_widgets.dart';
import 'profile_page.dart' show appVersion;

class HelpPage extends StatelessWidget {
  const HelpPage({super.key});
  @override
  Widget build(BuildContext context) {
    final s = l10n(context);
    final faqs = [
      (s.faq1Q, s.faq1A),
      (s.faq2Q, s.faq2A),
      (s.faq3Q, s.faq3A),
      (s.faq4Q, s.faq4A),
      (s.faq5Q, s.faq5A),
    ];
    return Scaffold(
      appBar: AppBar(title: Text(s.helpFaq)),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
        children: [
          Container(
            decoration: BoxDecoration(
              color: AppColors.mist,
              borderRadius: BorderRadius.circular(AppRadii.large),
            ),
            clipBehavior: Clip.antiAlias,
            child: Column(
              children: [
                for (final (i, (question, answer)) in faqs.indexed) ...[
                  if (i > 0)
                    const Divider(
                      height: 1,
                      indent: 16,
                      endIndent: 16,
                      color: Color(0xFFE0E0DB),
                    ),
                  Theme(
                    data: Theme.of(
                      context,
                    ).copyWith(dividerColor: Colors.transparent),
                    child: ExpansionTile(
                      initiallyExpanded: i == 0,
                      shape: const Border(),
                      collapsedShape: const Border(),
                      tilePadding: const EdgeInsets.symmetric(horizontal: 16),
                      childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                      expandedCrossAxisAlignment: CrossAxisAlignment.start,
                      iconColor: AppColors.ink,
                      collapsedIconColor: AppColors.muted,
                      title: Text(
                        question,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      children: [
                        Text(
                          answer,
                          style: const TextStyle(
                            color: AppColors.muted,
                            height: 1.6,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Renders text written as alternating headings and paragraphs separated by
/// blank lines.
class LegalPage extends StatelessWidget {
  const LegalPage({super.key, required this.title, required this.body});
  final String title, body;
  @override
  Widget build(BuildContext context) {
    final blocks = body.split('\n\n');
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 40),
        children: [
          for (final (i, block) in blocks.indexed)
            Padding(
              padding: EdgeInsets.only(top: i.isEven && i > 0 ? 22 : 6),
              child: Text(
                block,
                style: i.isEven
                    ? Theme.of(context).textTheme.titleLarge
                    : const TextStyle(
                        fontSize: 15.5,
                        height: 1.7,
                        color: Color(0xFF3B3B38),
                      ),
              ),
            ),
        ],
      ),
    );
  }
}

class AboutPage extends StatelessWidget {
  const AboutPage({super.key});
  @override
  Widget build(BuildContext context) {
    final s = l10n(context);
    return Scaffold(
      appBar: AppBar(title: Text(s.aboutApp)),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(24, 24, 24, 40),
        children: [
          const Center(child: BrandLogo(width: 180)),
          const SizedBox(height: 28),
          Text(
            s.welcomeHeading,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.headlineSmall,
          ),
          const SizedBox(height: 14),
          Text(
            s.aboutBody,
            textAlign: TextAlign.center,
            style: const TextStyle(color: AppColors.muted, height: 1.7),
          ),
          const SizedBox(height: 28),
          Center(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
              decoration: BoxDecoration(
                color: AppColors.mist,
                borderRadius: BorderRadius.circular(AppRadii.medium),
              ),
              child: Text(
                s.versionLabel(appVersion),
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
