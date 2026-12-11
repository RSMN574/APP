import 'package:com.rsmn574.app/core/widgets/app_custom_bar.dart';
import 'package:flutter/material.dart';

import '../../../../const/app_design_tokens.dart';
import '../../../../core/localization/l10n.dart';
import '../../../../core/localization/transit_formatters.dart';

class LegalPage extends StatelessWidget {
  const LegalPage({
    super.key,
    required this.section,
  });

  final LegalSection section;

  /// 條款最後更新日（固定日期，依語系格式化）。
  static final DateTime lastUpdated = DateTime(2026, 12, 11);

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final isPrivacy = section == LegalSection.privacy;
    final sections = isPrivacy
        ? [
            (l10n.legalPrivacyIntroTitle, l10n.legalPrivacyIntroBody),
            (l10n.legalPrivacyDataTitle, l10n.legalPrivacyDataBody),
            (l10n.legalPrivacyLocationTitle, l10n.legalPrivacyLocationBody),
            (l10n.legalPrivacyFootprintTitle, l10n.legalPrivacyFootprintBody),
            (l10n.legalPrivacyUseTitle, l10n.legalPrivacyUseBody),
            (l10n.legalPrivacyThirdPartyTitle, l10n.legalPrivacyThirdPartyBody),
            (l10n.legalPrivacyRetentionTitle, l10n.legalPrivacyRetentionBody),
            (l10n.legalPrivacyRightsTitle, l10n.legalPrivacyRightsBody),
            (l10n.legalPrivacyChildrenTitle, l10n.legalPrivacyChildrenBody),
            (l10n.legalPrivacySecurityTitle, l10n.legalPrivacySecurityBody),
            (l10n.legalPrivacyChangesTitle, l10n.legalPrivacyChangesBody),
            (l10n.legalPrivacyContactTitle, l10n.legalPrivacyContactBody),
          ]
        : [
            (l10n.legalTermsServiceTitle, l10n.legalTermsServiceBody),
            (l10n.legalTermsSafetyTitle, l10n.legalTermsSafetyBody),
            (l10n.legalTermsAccountTitle, l10n.legalTermsAccountBody),
            (l10n.legalTermsChangesTitle, l10n.legalTermsChangesBody),
          ];
    return Scaffold(
      appBar: AppCustomBar(
        title: isPrivacy
            ? l10n.settingsPrivacyPolicy
            : l10n.settingsTermsOfService,
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.xl20,
          AppSpacing.sm,
          AppSpacing.xl20,
          AppSpacing.xxl,
        ),
        children: [
          Text(
            isPrivacy ? l10n.legalPrivacyHeading : l10n.legalTermsHeading,
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            l10n.legalLastUpdated(TransitFormat.date(context, lastUpdated)),
            style: TextStyle(
                color: Theme.of(context).colorScheme.onSurfaceVariant),
          ),
          const SizedBox(height: AppSpacing.xl),
          for (final (title, body) in sections)
            _LegalSection(title: title, body: body),
        ],
      ),
    );
  }
}

enum LegalSection { privacy, terms }

class _LegalSection extends StatelessWidget {
  const _LegalSection({
    required this.title,
    required this.body,
  });

  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
          ),
          const SizedBox(height: 8),
          Text(
            body,
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(height: 1.6),
          ),
        ],
      ),
    );
  }
}
