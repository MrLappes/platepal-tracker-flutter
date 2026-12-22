import 'package:material_ui/material_ui.dart';
import 'package:platepal_tracker/l10n/app_localizations.dart';

import '../../services/account/platepal_account_service.dart';
import '../../services/community/showcase_api.dart';

/// The reasons a report can give, in the order the sheet lists them. The
/// codes are the backend's `REASON_CODES`.
const List<String> reportReasonCodes = [
  'prank_or_nonsense',
  'not_food',
  'spam_or_ads',
  'people_in_photo',
  'not_own_photo',
  'misleading_nutrition',
  'dangerous_advice',
  'hate_or_harassment',
  'sexual_content',
  'illegal_content',
  'personal_data',
  'duplicate',
  'other',
];

/// The localised name of a report reason code.
String reportReasonLabel(AppLocalizations l10n, String code) => switch (code) {
  'prank_or_nonsense' => l10n.communityReasonPrankOrNonsense,
  'not_food' => l10n.communityReasonNotFood,
  'spam_or_ads' => l10n.communityReasonSpamOrAds,
  'people_in_photo' => l10n.communityReasonPeopleInPhoto,
  'not_own_photo' => l10n.communityReasonNotOwnPhoto,
  'misleading_nutrition' => l10n.communityReasonMisleadingNutrition,
  'dangerous_advice' => l10n.communityReasonDangerousAdvice,
  'hate_or_harassment' => l10n.communityReasonHateOrHarassment,
  'sexual_content' => l10n.communityReasonSexualContent,
  'illegal_content' => l10n.communityReasonIllegalContent,
  'personal_data' => l10n.communityReasonPersonalData,
  'duplicate' => l10n.communityReasonDuplicate,
  _ => l10n.communityReasonOther,
};

/// The localised name of a post status.
String postStatusLabel(AppLocalizations l10n, String status) =>
    switch (status) {
      'in_review' => l10n.communityStatusInReview,
      'published' => l10n.communityStatusPublished,
      'rejected' => l10n.communityStatusRejected,
      _ => l10n.communityStatusRemoved,
    };

/// Opens the report sheet; true after a report was sent.
Future<bool> showReportSheet(
  BuildContext context, {
  required String targetType,
  required String targetId,
  ShowcaseApi? api,
  Future<String?> Function()? sessionToken,
  bool openedFromLink = false,
}) async {
  final sent = await showModalBottomSheet<bool>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder:
        (_) => ReportSheet(
          targetType: targetType,
          targetId: targetId,
          api: api,
          sessionToken: sessionToken,
          openedFromLink: openedFromLink,
        ),
  );
  return sent == true;
}

/// Reports a post or a profile. Needs a reason and the good-faith statement;
/// signed out it also asks for a name and an e-mail address. Nothing is sent
/// before the button is pressed.
class ReportSheet extends StatefulWidget {
  const ReportSheet({
    super.key,
    required this.targetType,
    required this.targetId,
    this.api,
    this.sessionToken,
    this.openedFromLink = false,
  });

  /// `post` or `profile`.
  final String targetType;
  final String targetId;
  final ShowcaseApi? api;

  /// The bearer token of the signed-in account, or null when signed out.
  final Future<String?> Function()? sessionToken;

  /// The post was opened from a link while the community is off.
  final bool openedFromLink;

  @override
  State<ReportSheet> createState() => _ReportSheetState();
}

class _ReportSheetState extends State<ReportSheet> {
  static const int _explanationMax = 2000;
  static const int _legalReasonMax = 500;

  late final ShowcaseApi _api = widget.api ?? ShowcaseApi();
  final _explanation = TextEditingController();
  final _legalReason = TextEditingController();
  final _name = TextEditingController();
  final _email = TextEditingController();
  String? _category;
  bool _goodFaith = false;
  bool _sending = false;
  bool _sessionKnown = false;
  bool _signedIn = false;
  String? _token;

  @override
  void initState() {
    super.initState();
    _loadSession();
  }

  Future<void> _loadSession() async {
    final reader = widget.sessionToken ?? PlatePalAccountService().sessionToken;
    String? token;
    try {
      token = await reader();
    } on Object {
      token = null;
    }
    if (!mounted) return;
    setState(() {
      _token = token;
      _signedIn = token != null;
      _sessionKnown = true;
    });
  }

  @override
  void dispose() {
    _explanation.dispose();
    _legalReason.dispose();
    _name.dispose();
    _email.dispose();
    super.dispose();
  }

  bool get _emailLooksValid =>
      RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(_email.text.trim());

  bool get _ready =>
      !_sending &&
      _sessionKnown &&
      _category != null &&
      _goodFaith &&
      (_signedIn || (_name.text.trim().isNotEmpty && _emailLooksValid));

  Future<void> _send() async {
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    setState(() => _sending = true);
    try {
      await _api.report(
        ReportDraft(
          targetType: widget.targetType,
          targetId: widget.targetId,
          category: _category!,
          goodFaith: _goodFaith,
          explanation: _explanation.text,
          legalReason:
              _category == 'illegal_content' ? _legalReason.text : null,
          name: _name.text,
          email: _email.text,
          lang: Localizations.localeOf(context).languageCode,
        ),
        bearer: _token,
        openedFromLink: widget.openedFromLink,
      );
      messenger.showSnackBar(SnackBar(content: Text(l10n.communityReportSent)));
      navigator.pop(true);
    } on ShowcaseException catch (error) {
      messenger.showSnackBar(
        SnackBar(
          content: Text(
            error.code == 'platepal_report_rate_limit'
                ? l10n.communityReportRateLimit
                : l10n.communityReportFailed,
          ),
        ),
      );
      if (mounted) setState(() => _sending = false);
    } on Object {
      messenger.showSnackBar(
        SnackBar(content: Text(l10n.communityReportFailed)),
      );
      if (mounted) setState(() => _sending = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(l10n.communityReportTitle, style: theme.textTheme.titleLarge),
            const SizedBox(height: 8),
            Text(
              l10n.communityReportReasonLabel,
              style: theme.textTheme.titleSmall,
            ),
            RadioGroup<String>(
              groupValue: _category,
              onChanged: (value) => setState(() => _category = value),
              child: Column(
                children: [
                  for (final code in reportReasonCodes)
                    RadioListTile<String>(
                      dense: true,
                      value: code,
                      title: Text(reportReasonLabel(l10n, code)),
                    ),
                ],
              ),
            ),
            if (_category == 'illegal_content')
              TextField(
                controller: _legalReason,
                maxLength: _legalReasonMax,
                decoration: InputDecoration(
                  labelText: l10n.communityReportLegalReason,
                ),
              ),
            TextField(
              controller: _explanation,
              maxLength: _explanationMax,
              minLines: 2,
              maxLines: 5,
              decoration: InputDecoration(
                labelText: l10n.communityReportExplanation,
              ),
            ),
            if (_sessionKnown && !_signedIn) ...[
              TextField(
                controller: _name,
                onChanged: (_) => setState(() {}),
                textInputAction: TextInputAction.next,
                decoration: InputDecoration(
                  labelText: l10n.communityReportName,
                ),
              ),
              TextField(
                controller: _email,
                onChanged: (_) => setState(() {}),
                keyboardType: TextInputType.emailAddress,
                decoration: InputDecoration(
                  labelText: l10n.communityReportEmail,
                  errorText:
                      _email.text.isNotEmpty && !_emailLooksValid
                          ? l10n.communityReportInvalidEmail
                          : null,
                ),
              ),
            ],
            CheckboxListTile(
              contentPadding: EdgeInsets.zero,
              controlAffinity: ListTileControlAffinity.leading,
              value: _goodFaith,
              onChanged: (value) => setState(() => _goodFaith = value ?? false),
              title: Text(l10n.communityReportGoodFaith),
            ),
            const SizedBox(height: 8),
            FilledButton(
              onPressed: _ready ? _send : null,
              child: Text(l10n.communityReportSubmit),
            ),
          ],
        ),
      ),
    );
  }
}
