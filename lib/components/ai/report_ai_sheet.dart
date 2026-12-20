import 'package:material_ui/material_ui.dart';
import 'package:platepal_tracker/l10n/app_localizations.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../services/ai/ai_report_service.dart';
import '../../services/chat/openai_service.dart';
import '../../utils/feedback_mail.dart';
import 'package:platepal_tracker/themes/app_icons.dart';

/// Opens the "Report this answer" sheet. Shows a thank-you snackbar when the
/// report was sent (managed mode) or the email draft was opened (own key).
Future<void> showReportAiSheet(
  BuildContext context, {
  required String messageText,
  String? requestId,
  String? model,
  AiReportService? service,
  Future<bool> Function()? managedModeReader,
}) async {
  final messenger = ScaffoldMessenger.of(context);
  final l10n = AppLocalizations.of(context);
  final result = await showModalBottomSheet<ReportOutcome>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    useSafeArea: true,
    builder:
        (_) => ReportAiSheet(
          messageText: messageText,
          requestId: requestId,
          model: model,
          service: service,
          managedModeReader: managedModeReader,
        ),
  );
  if (result == null) return;
  messenger.showSnackBar(
    SnackBar(
      content: Text(switch (result) {
        ReportOutcome.sent => l10n.componentsAiReportThanks,
        ReportOutcome.emailOpened => l10n.componentsAiReportThanksEmail,
      }),
    ),
  );
}

enum ReportOutcome { sent, emailOpened }

class ReportAiSheet extends StatefulWidget {
  const ReportAiSheet({
    super.key,
    required this.messageText,
    this.requestId,
    this.model,
    this.service,
    this.managedModeReader,
  });

  final String messageText;
  final String? requestId;
  final String? model;
  final AiReportService? service;
  final Future<bool> Function()? managedModeReader;

  @override
  State<ReportAiSheet> createState() => _ReportAiSheetState();
}

class _ReportAiSheetState extends State<ReportAiSheet> {
  late final AiReportService _service = widget.service ?? AiReportService();
  final _commentController = TextEditingController();
  AiReportCategory? _category;
  bool _includeText = false;
  bool _submitting = false;
  bool _forceEmail = false;
  bool? _viaServer;
  String? _error;
  bool _offerEmail = false;

  @override
  void initState() {
    super.initState();
    _resolveChannel();
  }

  @override
  void dispose() {
    _commentController.dispose();
    super.dispose();
  }

  Future<void> _resolveChannel() async {
    var managed = false;
    try {
      managed =
          await (widget.managedModeReader ?? OpenAIService().getIsManagedMode)();
    } catch (_) {}
    final viaServer = await _service.canReportViaServer(
      managedMode: managed || widget.requestId != null,
    );
    if (mounted) setState(() => _viaServer = viaServer);
  }

  String _categoryLabel(AppLocalizations l10n, AiReportCategory category) =>
      switch (category) {
        AiReportCategory.incorrectNutrition =>
          l10n.componentsAiReportCategoryNutrition,
        AiReportCategory.harmfulAdvice => l10n.componentsAiReportCategoryHarmful,
        AiReportCategory.offensive => l10n.componentsAiReportCategoryOffensive,
        AiReportCategory.other => l10n.componentsAiReportCategoryOther,
      };

  Future<void> _submit() async {
    final category = _category;
    if (category == null || _submitting) return;
    final l10n = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context).languageCode;
    setState(() {
      _submitting = true;
      _error = null;
    });
    final useServer = (_viaServer ?? false) && !_forceEmail;
    try {
      if (useServer) {
        await _service.submit(
          category: category,
          requestId: widget.requestId,
          model: widget.model,
          comment: _commentController.text,
          messageText: widget.messageText,
          includeText: _includeText,
          locale: locale,
        );
        if (mounted) Navigator.of(context).pop(ReportOutcome.sent);
      } else {
        final uri = await _service.buildMailUri(
          subject: l10n.componentsAiReportEmailSubject,
          categoryLabel: _categoryLabel(l10n, category),
          commentLabel: l10n.componentsAiReportCommentLabel,
          textLabel: l10n.componentsAiReportEmailTextLabel,
          requestId: widget.requestId,
          model: widget.model,
          comment: _commentController.text,
          messageText: widget.messageText,
          includeText: _includeText,
          locale: locale,
        );
        var opened = false;
        try {
          opened = await launchUrl(uri);
        } catch (_) {}
        if (!mounted) return;
        if (opened) {
          Navigator.of(context).pop(ReportOutcome.emailOpened);
        } else {
          setState(() {
            _submitting = false;
            _error = l10n.componentsAiReportNoMailApp(developerContactEmail);
          });
        }
      }
    } on AiReportException catch (error) {
      if (!mounted) return;
      setState(() {
        _submitting = false;
        _offerEmail = true;
        _error = switch (error.failure) {
          AiReportFailure.rateLimited => l10n.componentsAiReportRateLimited,
          AiReportFailure.unauthorized => l10n.componentsAiReportSignInAgain,
          AiReportFailure.network ||
          AiReportFailure.server => l10n.componentsAiReportFailed,
        };
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _submitting = false;
        _offerEmail = true;
        _error = l10n.componentsAiReportFailed;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final viaServer = (_viaServer ?? false) && !_forceEmail;
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;
    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(24, 0, 24, 24 + bottomInset),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.componentsAiReportTitle,
            style: theme.textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            l10n.componentsAiReportIntro,
            style: theme.textTheme.bodyMedium,
          ),
          const SizedBox(height: 8),
          RadioGroup<AiReportCategory>(
            groupValue: _category,
            onChanged:
                (value) => setState(() {
                  if (!_submitting) _category = value;
                }),
            child: Column(
              children: [
                for (final category in AiReportCategory.values)
                  RadioListTile<AiReportCategory>(
                    contentPadding: EdgeInsets.zero,
                    value: category,
                    title: Text(_categoryLabel(l10n, category)),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          TextField(
            controller: _commentController,
            enabled: !_submitting,
            maxLength: AiReportService.maxCommentLength,
            maxLines: 3,
            minLines: 2,
            textCapitalization: TextCapitalization.sentences,
            decoration: InputDecoration(
              labelText: l10n.componentsAiReportCommentLabel,
              border: const OutlineInputBorder(),
            ),
          ),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            value: _includeText,
            onChanged:
                _submitting ? null : (value) => setState(() => _includeText = value),
            title: Text(l10n.componentsAiReportIncludeText),
            subtitle: Text(l10n.componentsAiReportIncludeTextHint),
          ),
          if (_viaServer != null)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Text(
                viaServer
                    ? l10n.componentsAiReportServerHint
                    : l10n.componentsAiReportEmailHint,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ),
          if (_error != null)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Text(
                _error!,
                style: TextStyle(color: theme.colorScheme.error),
              ),
            ),
          Wrap(
            alignment: WrapAlignment.end,
            spacing: 8,
            runSpacing: 8,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              if (_offerEmail && viaServer)
                TextButton(
                  onPressed:
                      _submitting
                          ? null
                          : () => setState(() {
                            _forceEmail = true;
                            _error = null;
                          }),
                  child: Text(l10n.componentsAiReportSendByEmailInstead),
                ),
              TextButton(
                onPressed:
                    _submitting ? null : () => Navigator.of(context).pop(),
                child: Text(
                  l10n.componentsChatBotProfileCustomizationDialogCancel,
                ),
              ),
              FilledButton.icon(
                onPressed:
                    (_category == null || _submitting || _viaServer == null)
                        ? null
                        : _submit,
                icon:
                    _submitting
                        ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                        : Icon(viaServer ? AppIcons.send : AppIcons.mail),
                label: Text(
                  viaServer
                      ? l10n.componentsAiReportSend
                      : l10n.componentsAiReportWriteEmail,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
