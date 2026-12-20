import 'dart:io';

import 'package:flutter/services.dart' show FilteringTextInputFormatter;
import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:path_provider/path_provider.dart';
import 'package:platepal_tracker/l10n/app_localizations.dart';
import 'package:share_plus/share_plus.dart';

import '../../services/account/platepal_account_service.dart';
import '../../utils/legal_links.dart';
import '../../utils/link_handler.dart';
import 'package:platepal_tracker/themes/app_icons.dart';
import 'package:platepal_tracker/widgets/brand/tilli_snack_bar.dart';

class AccountScreen extends StatefulWidget {
  const AccountScreen({super.key, this.accountService});

  final PlatePalAccountService? accountService;

  @override
  State<AccountScreen> createState() => _AccountScreenState();
}

class _AccountScreenState extends State<AccountScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  late final PlatePalAccountService _service;
  AccountState? _state;
  bool _loading = true;
  bool _submitting = false;
  bool _registerMode = false;
  bool _obscurePassword = true;
  bool _termsAccepted = false;
  bool _ageConfirmed = false;
  bool _resendingEmail = false;
  bool _exporting = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _service = widget.accountService ?? PlatePalAccountService();
    _load();
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final state = await _service.fetchAccount();
      if (!mounted) return;
      setState(() {
        _state = state;
        _emailController.text = state?.session.email ?? _emailController.text;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _error = error is PlatePalAccountException ? error.message : '$error';
      });
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  String? _validateEmail(String? value) {
    final email = (value ?? '').trim();
    return _isValidEmail(email)
        ? null
        : AppLocalizations.of(context).screensAccountEmailInvalid;
  }

  bool _isValidEmail(String email) {
    return RegExp(
      r"^[A-Za-z0-9.!#$%&'*+/=?^_`{|}~-]+@[A-Za-z0-9](?:[A-Za-z0-9-]{0,61}[A-Za-z0-9])?(?:\.[A-Za-z0-9](?:[A-Za-z0-9-]{0,61}[A-Za-z0-9])?)+$",
    ).hasMatch(email);
  }

  String? _validatePassword(String? value) {
    final password = value ?? '';
    if (password.length < 8) {
      return AppLocalizations.of(context).screensAccountPasswordTooShort;
    }
    return null;
  }

  Future<void> _submit() async {
    if (_submitting || !_formKey.currentState!.validate()) return;
    final l10n = AppLocalizations.of(context);
    if (_registerMode && !(_termsAccepted && _ageConfirmed)) {
      setState(() => _error = l10n.screensAccountConsentRequired);
      return;
    }
    setState(() {
      _submitting = true;
      _error = null;
    });
    try {
      final state =
          _registerMode
              ? await _service.register(
                _emailController.text.trim(),
                _passwordController.text,
                acceptedTermsVersion: LegalLinks.termsVersion,
                ageConfirmed: _ageConfirmed,
              )
              : await _service.login(
                _emailController.text.trim(),
                _passwordController.text,
              );
      if (!mounted) return;
      final registered = _registerMode;
      _passwordController.clear();
      setState(() {
        _state = state;
        _error = null;
      });
      if (registered) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(tilliSnackBar(l10n.screensAccountCreated));
      }
    } on PlatePalAccountException catch (error) {
      if (!mounted) return;
      final message = switch (error.code) {
        'platepal_invalid_credentials' => l10n.screensAccountLoginFailed,
        'platepal_account_exists' => l10n.screensAccountRegisterFailed,
        'platepal_invalid_email' => l10n.screensAccountEmailInvalid,
        'platepal_invalid_password' => l10n.screensAccountPasswordTooShort,
        _ => error.message,
      };
      setState(() => _error = message);
    } catch (error) {
      if (!mounted) return;
      setState(
        () =>
            _error =
                _registerMode
                    ? l10n.screensAccountRegisterFailed
                    : l10n.screensAccountLoginFailed,
      );
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  Future<void> _resendVerificationEmail() async {
    if (_resendingEmail) return;
    final l10n = AppLocalizations.of(context);
    setState(() => _resendingEmail = true);
    try {
      await _service.requestEmailVerification();
      _showAccountMessage(l10n.screensAccountVerifyResent);
    } on PlatePalAccountException catch (error) {
      _showAccountMessage(
        error.statusCode == 429
            ? l10n.screensAccountVerifyThrottled
            : l10n.screensAccountVerifyResendFailed,
      );
    } catch (_) {
      _showAccountMessage(l10n.screensAccountVerifyResendFailed);
    } finally {
      if (mounted) setState(() => _resendingEmail = false);
    }
  }

  Future<void> _enterVerificationCode() async {
    final l10n = AppLocalizations.of(context);
    final codeController = TextEditingController();
    var submitting = false;
    String? dialogError;
    final verified = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            Future<void> submit() async {
              final code = codeController.text.trim();
              if (!RegExp(r'^\d{6}$').hasMatch(code)) {
                setDialogState(
                  () => dialogError = l10n.screensAccountVerifyCodeInvalid,
                );
                return;
              }
              setDialogState(() {
                submitting = true;
                dialogError = null;
              });
              try {
                await _service.verifyEmail(code);
                if (dialogContext.mounted) {
                  Navigator.of(dialogContext).pop(true);
                }
              } catch (error) {
                if (!dialogContext.mounted) return;
                setDialogState(() {
                  submitting = false;
                  dialogError =
                      error is PlatePalAccountException &&
                              error.statusCode == 429
                          ? l10n.screensAccountVerifyThrottled
                          : l10n.screensAccountVerifyCodeInvalid;
                });
              }
            }

            return AlertDialog(
              title: Text(l10n.screensAccountVerifyEnterCode),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(l10n.screensAccountVerifyCodeHelp),
                  const SizedBox(height: 12),
                  TextField(
                    controller: codeController,
                    autofocus: true,
                    keyboardType: TextInputType.number,
                    maxLength: 6,
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                    onSubmitted: (_) => submit(),
                    decoration: InputDecoration(
                      labelText: l10n.screensAccountVerifyCodeLabel,
                      border: const OutlineInputBorder(),
                      errorText: dialogError,
                    ),
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed:
                      submitting
                          ? null
                          : () => Navigator.of(dialogContext).pop(false),
                  child: Text(
                    l10n.componentsChatBotProfileCustomizationDialogCancel,
                  ),
                ),
                FilledButton(
                  onPressed: submitting ? null : submit,
                  child: Text(l10n.screensAccountVerifyConfirm),
                ),
              ],
            );
          },
        );
      },
    );
    if (verified != true || !mounted) return;
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(tilliSnackBar(l10n.screensAccountVerifyDone));
    await _load();
  }

  Future<void> _exportAccountData() async {
    if (_exporting) return;
    final l10n = AppLocalizations.of(context);
    setState(() => _exporting = true);
    try {
      final json = await _service.exportAccountData();
      final dir = await getTemporaryDirectory();
      final file = File('${dir.path}/platepal-account-data.json');
      await file.writeAsString(json);
      await SharePlus.instance.share(
        ShareParams(
          files: [XFile(file.path, mimeType: 'application/json')],
          subject: l10n.screensAccountExportSubject,
        ),
      );
    } catch (_) {
      _showAccountMessage(l10n.screensAccountExportFailed);
    } finally {
      if (mounted) setState(() => _exporting = false);
    }
  }

  Widget _buildVerificationBanner(AppLocalizations l10n, ThemeData theme) {
    return Container(
      margin: const EdgeInsets.only(top: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: theme.colorScheme.tertiaryContainer,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                AppIcons.mailUnread,
                color: theme.colorScheme.onTertiaryContainer,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  l10n.screensAccountUnverifiedTitle,
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                    color: theme.colorScheme.onTertiaryContainer,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            l10n.screensAccountUnverifiedBody,
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onTertiaryContainer,
            ),
          ),
          const SizedBox(height: 4),
          Wrap(
            spacing: 8,
            children: [
              TextButton.icon(
                onPressed: _resendingEmail ? null : _resendVerificationEmail,
                icon: const Icon(AppIcons.send, size: 18),
                label: Text(l10n.screensAccountVerifyResend),
              ),
              FilledButton.icon(
                onPressed: _enterVerificationCode,
                icon: const Icon(AppIcons.password, size: 18),
                label: Text(l10n.screensAccountVerifyEnterCode),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Future<void> _logout() async {
    final l10n = AppLocalizations.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder:
          (context) => AlertDialog(
            title: Text(l10n.screensAccountLogout),
            content: Text(l10n.screensAccountLogoutConfirm),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(false),
                child: Text(
                  l10n.componentsChatBotProfileCustomizationDialogCancel,
                ),
              ),
              TextButton(
                onPressed: () => Navigator.of(context).pop(true),
                child: Text(l10n.screensAccountLogout),
              ),
            ],
          ),
    );
    if (confirmed != true || !mounted) return;
    setState(() => _loading = true);
    try {
      await _service.logout();
      if (!mounted) return;
      setState(() {
        _state = null;
        _error = null;
      });
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  String _accountErrorMessage(
    Object error,
    AppLocalizations l10n,
    String fallback,
  ) {
    if (error is PlatePalAccountException) {
      return switch (error.code) {
        'platepal_invalid_current_password' =>
          l10n.screensAccountCurrentPasswordWrong,
        'platepal_invalid_password' => l10n.screensAccountPasswordTooShort,
        'platepal_invalid_reset_code' => l10n.screensAccountResetCodeInvalid,
        'platepal_mail_unavailable' ||
        'platepal_mail_failed' => l10n.screensAccountResetMailUnavailable,
        _ => error.message,
      };
    }
    return fallback;
  }

  void _showAccountMessage(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _changePassword() async {
    final l10n = AppLocalizations.of(context);
    final currentController = TextEditingController();
    final newController = TextEditingController();
    final confirmController = TextEditingController();
    var submitting = false;
    String? dialogError;
    final result = await showDialog<AccountState>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            Future<void> submit() async {
              final current = currentController.text;
              final next = newController.text;
              if (next.length < 8) {
                setDialogState(
                  () => dialogError = l10n.screensAccountPasswordTooShort,
                );
                return;
              }
              if (next != confirmController.text) {
                setDialogState(
                  () => dialogError = l10n.screensAccountPasswordsDontMatch,
                );
                return;
              }
              setDialogState(() {
                submitting = true;
                dialogError = null;
              });
              try {
                final state = await _service.changePassword(current, next);
                if (!dialogContext.mounted) return;
                Navigator.of(dialogContext).pop(state);
              } catch (error) {
                if (!dialogContext.mounted) return;
                setDialogState(() {
                  submitting = false;
                  dialogError = _accountErrorMessage(
                    error,
                    l10n,
                    l10n.screensAccountCurrentPasswordWrong,
                  );
                });
              }
            }

            return AlertDialog(
              title: Text(l10n.screensAccountChangePassword),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextField(
                      controller: currentController,
                      obscureText: true,
                      autofocus: true,
                      decoration: InputDecoration(
                        labelText: l10n.screensAccountCurrentPassword,
                        border: const OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: newController,
                      obscureText: true,
                      decoration: InputDecoration(
                        labelText: l10n.screensAccountNewPassword,
                        border: const OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: confirmController,
                      obscureText: true,
                      decoration: InputDecoration(
                        labelText: l10n.screensAccountConfirmPassword,
                        border: const OutlineInputBorder(),
                      ),
                    ),
                    if (dialogError != null) ...[
                      const SizedBox(height: 12),
                      Align(
                        alignment: Alignment.centerLeft,
                        child: Text(
                          dialogError!,
                          style: TextStyle(
                            color: Theme.of(context).colorScheme.error,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed:
                      submitting
                          ? null
                          : () => Navigator.of(dialogContext).pop(),
                  child: Text(
                    l10n.componentsChatBotProfileCustomizationDialogCancel,
                  ),
                ),
                FilledButton(
                  onPressed: submitting ? null : submit,
                  child:
                      submitting
                          ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                          : Text(l10n.screensAccountChangePassword),
                ),
              ],
            );
          },
        );
      },
    );
    if (result == null || !mounted) return;
    setState(() => _state = result);
    _showAccountMessage(l10n.screensAccountPasswordChanged);
  }

  Future<void> _deleteAccount() async {
    final l10n = AppLocalizations.of(context);
    final passwordController = TextEditingController();
    var submitting = false;
    String? dialogError;
    final deleted = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            Future<void> submit() async {
              if (passwordController.text.isEmpty) {
                setDialogState(
                  () => dialogError = l10n.screensAccountCurrentPasswordWrong,
                );
                return;
              }
              setDialogState(() {
                submitting = true;
                dialogError = null;
              });
              try {
                await _service.deleteAccount(passwordController.text);
                if (!dialogContext.mounted) return;
                Navigator.of(dialogContext).pop(true);
              } catch (error) {
                if (!dialogContext.mounted) return;
                setDialogState(() {
                  submitting = false;
                  dialogError = _accountErrorMessage(
                    error,
                    l10n,
                    l10n.screensAccountDeleteFailed,
                  );
                });
              }
            }

            final errorColor = Theme.of(context).colorScheme.error;
            return AlertDialog(
              title: Text(l10n.screensAccountDeleteConfirmTitle),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(l10n.screensAccountDeleteConfirmBody),
                    const SizedBox(height: 16),
                    TextField(
                      controller: passwordController,
                      obscureText: true,
                      autofocus: true,
                      decoration: InputDecoration(
                        labelText: l10n.screensAccountCurrentPassword,
                        border: const OutlineInputBorder(),
                      ),
                    ),
                    if (dialogError != null) ...[
                      const SizedBox(height: 12),
                      Align(
                        alignment: Alignment.centerLeft,
                        child: Text(
                          dialogError!,
                          style: TextStyle(color: errorColor),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed:
                      submitting
                          ? null
                          : () => Navigator.of(dialogContext).pop(false),
                  child: Text(
                    l10n.componentsChatBotProfileCustomizationDialogCancel,
                  ),
                ),
                FilledButton(
                  style: FilledButton.styleFrom(backgroundColor: errorColor),
                  onPressed: submitting ? null : submit,
                  child:
                      submitting
                          ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                          : Text(l10n.screensAccountDeleteAction),
                ),
              ],
            );
          },
        );
      },
    );
    if (deleted != true || !mounted) return;
    setState(() {
      _state = null;
      _error = null;
      _passwordController.clear();
      _registerMode = false;
    });
    _showAccountMessage(l10n.screensAccountDeleted);
  }

  Future<void> _forgotPassword() async {
    final l10n = AppLocalizations.of(context);
    final emailController = TextEditingController(text: _emailController.text);
    final codeController = TextEditingController();
    final passwordController = TextEditingController();
    final confirmController = TextEditingController();
    var sending = false;
    var resetting = false;
    String? dialogError;
    String? dialogMessage;
    final reset = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            Future<void> sendCode() async {
              final email = emailController.text.trim();
              if (!_isValidEmail(email)) {
                setDialogState(() {
                  dialogError = l10n.screensAccountEmailInvalid;
                  dialogMessage = null;
                });
                return;
              }
              setDialogState(() {
                sending = true;
                dialogError = null;
                dialogMessage = null;
              });
              try {
                await _service.requestPasswordReset(email);
                if (!dialogContext.mounted) return;
                setDialogState(() {
                  sending = false;
                  dialogMessage = l10n.screensAccountResetCodeSent;
                });
              } catch (error) {
                if (!dialogContext.mounted) return;
                setDialogState(() {
                  sending = false;
                  dialogError = _accountErrorMessage(
                    error,
                    l10n,
                    l10n.screensAccountResetRequestFailed,
                  );
                });
              }
            }

            Future<void> submitReset() async {
              final email = emailController.text.trim();
              final code = codeController.text.trim();
              final password = passwordController.text;
              if (!_isValidEmail(email)) {
                setDialogState(() {
                  dialogError = l10n.screensAccountEmailInvalid;
                  dialogMessage = null;
                });
                return;
              }
              if (code.isEmpty) {
                setDialogState(() {
                  dialogError = l10n.screensAccountResetCodeInvalid;
                  dialogMessage = null;
                });
                return;
              }
              if (password.length < 8) {
                setDialogState(() {
                  dialogError = l10n.screensAccountPasswordTooShort;
                  dialogMessage = null;
                });
                return;
              }
              if (password != confirmController.text) {
                setDialogState(() {
                  dialogError = l10n.screensAccountPasswordsDontMatch;
                  dialogMessage = null;
                });
                return;
              }
              setDialogState(() {
                resetting = true;
                dialogError = null;
                dialogMessage = null;
              });
              try {
                await _service.resetPassword(email, code, password);
                if (!dialogContext.mounted) return;
                Navigator.of(dialogContext).pop(true);
              } catch (error) {
                if (!dialogContext.mounted) return;
                setDialogState(() {
                  resetting = false;
                  dialogError = _accountErrorMessage(
                    error,
                    l10n,
                    l10n.screensAccountResetRequestFailed,
                  );
                });
              }
            }

            return AlertDialog(
              title: Text(l10n.screensAccountResetPasswordTitle),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextField(
                      controller: emailController,
                      keyboardType: TextInputType.emailAddress,
                      decoration: InputDecoration(
                        labelText: l10n.screensAccountEmail,
                        border: const OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Align(
                      alignment: Alignment.centerLeft,
                      child: TextButton(
                        onPressed: (sending || resetting) ? null : sendCode,
                        child:
                            sending
                                ? const SizedBox(
                                  width: 16,
                                  height: 16,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                  ),
                                )
                                : Text(l10n.screensAccountSendResetCode),
                      ),
                    ),
                    TextField(
                      controller: codeController,
                      decoration: InputDecoration(
                        labelText: l10n.screensAccountResetCode,
                        border: const OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: passwordController,
                      obscureText: true,
                      decoration: InputDecoration(
                        labelText: l10n.screensAccountNewPassword,
                        border: const OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: confirmController,
                      obscureText: true,
                      decoration: InputDecoration(
                        labelText: l10n.screensAccountConfirmPassword,
                        border: const OutlineInputBorder(),
                      ),
                    ),
                    if (dialogMessage != null) ...[
                      const SizedBox(height: 12),
                      Align(
                        alignment: Alignment.centerLeft,
                        child: Text(
                          dialogMessage!,
                          style: TextStyle(
                            color: Theme.of(context).colorScheme.primary,
                          ),
                        ),
                      ),
                    ],
                    if (dialogError != null) ...[
                      const SizedBox(height: 12),
                      Align(
                        alignment: Alignment.centerLeft,
                        child: Text(
                          dialogError!,
                          style: TextStyle(
                            color: Theme.of(context).colorScheme.error,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed:
                      (sending || resetting)
                          ? null
                          : () => Navigator.of(dialogContext).pop(false),
                  child: Text(
                    l10n.componentsChatBotProfileCustomizationDialogCancel,
                  ),
                ),
                FilledButton(
                  onPressed: (sending || resetting) ? null : submitReset,
                  child:
                      resetting
                          ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                          : Text(l10n.screensAccountResetPasswordAction),
                ),
              ],
            );
          },
        );
      },
    );
    if (reset != true || !mounted) return;
    setState(() {
      _registerMode = false;
      _error = null;
      _passwordController.clear();
    });
    _showAccountMessage(l10n.screensAccountResetSuccess);
  }

  String _formatDate(String? raw) {
    if (raw == null || raw.isEmpty) return '';
    return raw.length >= 10 ? raw.substring(0, 10) : raw;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.screensAccountTitle.toUpperCase())),
      body:
          _loading
              ? const Center(child: CircularProgressIndicator())
              : RefreshIndicator(
                onRefresh: _load,
                child: ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Text(l10n.screensAccountDescription),
                      ),
                    ),
                    const SizedBox(height: 12),
                    if (_state == null)
                      _buildAuthForm(l10n)
                    else
                      _buildSignedIn(l10n, _state!),
                    const SizedBox(height: 12),
                    Text(
                      l10n.screensAccountTermsNote,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: Theme.of(context).colorScheme.outline,
                      ),
                    ),
                  ],
                ),
              ),
    );
  }

  Widget _buildAuthForm(AppLocalizations l10n) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                _registerMode
                    ? l10n.screensAccountRegister
                    : l10n.screensAccountLogin,
                style: Theme.of(
                  context,
                ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _emailController,
                keyboardType: TextInputType.emailAddress,
                autofillHints: const [AutofillHints.email],
                validator: _validateEmail,
                decoration: InputDecoration(
                  labelText: l10n.screensAccountEmail,
                  prefixIcon: const Icon(AppIcons.mail),
                  border: const OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _passwordController,
                obscureText: _obscurePassword,
                autofillHints: [
                  _registerMode
                      ? AutofillHints.newPassword
                      : AutofillHints.password,
                ],
                validator: _validatePassword,
                onFieldSubmitted: (_) => _submit(),
                decoration: InputDecoration(
                  labelText: l10n.screensAccountPassword,
                  prefixIcon: const Icon(AppIcons.lock),
                  border: const OutlineInputBorder(),
                  suffixIcon: IconButton(
                    tooltip:
                        _obscurePassword
                            ? l10n.screensSettingsApiKeySettingsShowKey
                            : l10n.screensSettingsApiKeySettingsHideKey,
                    icon: Icon(
                      _obscurePassword ? AppIcons.eye : AppIcons.eyeOff,
                    ),
                    onPressed:
                        () => setState(
                          () => _obscurePassword = !_obscurePassword,
                        ),
                  ),
                ),
              ),
              if (_registerMode) ...[
                const SizedBox(height: 8),
                CheckboxListTile(
                  contentPadding: EdgeInsets.zero,
                  controlAffinity: ListTileControlAffinity.leading,
                  value: _termsAccepted,
                  onChanged:
                      _submitting
                          ? null
                          : (value) =>
                              setState(() => _termsAccepted = value ?? false),
                  title: Text(l10n.screensAccountTermsCheckbox),
                  subtitle: Align(
                    alignment: Alignment.centerLeft,
                    child: TextButton(
                      style: TextButton.styleFrom(
                        padding: EdgeInsets.zero,
                        minimumSize: const Size(48, 48),
                        tapTargetSize: MaterialTapTargetSize.padded,
                      ),
                      onPressed:
                          () =>
                              LinkHandler.openUrl(context, LegalLinks.termsUrl),
                      child: Text(l10n.screensAccountReadTerms),
                    ),
                  ),
                ),
                CheckboxListTile(
                  contentPadding: EdgeInsets.zero,
                  controlAffinity: ListTileControlAffinity.leading,
                  value: _ageConfirmed,
                  onChanged:
                      _submitting
                          ? null
                          : (value) =>
                              setState(() => _ageConfirmed = value ?? false),
                  title: Text(l10n.screensAccountAgeCheckbox),
                ),
              ],
              if (_error != null) ...[
                const SizedBox(height: 12),
                Text(
                  _error!,
                  style: TextStyle(color: Theme.of(context).colorScheme.error),
                ),
              ],
              const SizedBox(height: 16),
              FilledButton(
                onPressed: _submitting ? null : _submit,
                child:
                    _submitting
                        ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                        : Text(
                          _registerMode
                              ? l10n.screensAccountRegister
                              : l10n.screensAccountLogin,
                        ),
              ),
              const SizedBox(height: 8),
              TextButton(
                onPressed:
                    _submitting
                        ? null
                        : () => setState(() {
                          _registerMode = !_registerMode;
                          _error = null;
                        }),
                child: Text(
                  _registerMode
                      ? l10n.screensAccountSwitchToLogin
                      : l10n.screensAccountSwitchToRegister,
                ),
              ),
              TextButton(
                onPressed: _submitting ? null : _forgotPassword,
                child: Text(l10n.screensAccountForgotPassword),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSignedIn(AppLocalizations l10n, AccountState state) {
    final usage = state.usage;
    final theme = Theme.of(context);
    final limit = usage.limitUsd;
    final progress = limit > 0 ? usage.usedUsd / limit : 0.0;
    return Column(
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(
                      AppIcons.personCircle,
                      color: theme.colorScheme.primary,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        l10n.screensAccountLoggedInAs(state.session.email),
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    IconButton(
                      tooltip: l10n.screensAccountLogout,
                      icon: const Icon(AppIcons.logout),
                      onPressed: _logout,
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(l10n.screensAccountPlan(state.session.plan)),
                if (state.session.emailVerified == true)
                  Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: Row(
                      children: [
                        Icon(
                          AppIcons.verified,
                          size: 18,
                          color: theme.colorScheme.primary,
                        ),
                        const SizedBox(width: 6),
                        Text(l10n.screensAccountVerified),
                      ],
                    ),
                  ),
                if (state.session.needsEmailVerification)
                  _buildVerificationBanner(l10n, theme),
                const Divider(height: 24),
                Text(
                  l10n.screensSettingsManagedAiTitle,
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 8),
                ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: LinearProgressIndicator(
                    value: progress.clamp(0.0, 1.0).toDouble(),
                    minHeight: 8,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  l10n.screensSettingsManagedAiUsage(
                    '\$${usage.remainingUsd.toStringAsFixed(2)}',
                    '\$${usage.limitUsd.toStringAsFixed(2)}',
                  ),
                ),
                if (usage.resetsAt != null)
                  Text(
                    l10n.screensSettingsManagedAiResets(
                      _formatDate(usage.resetsAt),
                    ),
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.outline,
                    ),
                  ),
                if (usage.defaultModel.isNotEmpty)
                  Text(
                    l10n.screensSettingsManagedAiModel(usage.defaultModel),
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.outline,
                    ),
                  ),
                if (!usage.serviceAvailable)
                  Padding(
                    padding: const EdgeInsets.only(top: 6),
                    child: Text(
                      l10n.screensSettingsManagedAiUnavailable,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.error,
                      ),
                    ),
                  ),
                const SizedBox(height: 8),
                Align(
                  alignment: Alignment.centerLeft,
                  child: TextButton.icon(
                    onPressed: _loading ? null : _load,
                    icon: const Icon(AppIcons.refresh, size: 18),
                    label: Text(l10n.screensAccountRefresh),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        Card(
          child: ListTile(
            leading: const Icon(AppIcons.link),
            title: Text(l10n.screensPlatePalLinkRowTitle),
            subtitle: Text(l10n.screensPlatePalLinkRowSubtitle),
            trailing: const Icon(AppIcons.chevronRight),
            onTap: () => context.push('/settings/platepal'),
          ),
        ),
        const SizedBox(height: 12),
        Card(
          child: ListTile(
            leading: const Icon(AppIcons.cloud),
            title: Text(l10n.screensAccountCloudDishes),
            subtitle: Text(l10n.screensAccountCloudDishesSubtitle),
            trailing: const Icon(AppIcons.chevronRight),
            onTap: () async {
              await context.push('/settings/cloud-dishes');
              if (mounted) await _load();
            },
          ),
        ),
        const SizedBox(height: 12),
        Card(
          child: Column(
            children: [
              ListTile(
                leading: const Icon(AppIcons.password),
                title: Text(l10n.screensAccountChangePassword),
                subtitle: Text(l10n.screensAccountChangePasswordSubtitle),
                trailing: const Icon(AppIcons.chevronRight),
                onTap: _changePassword,
              ),
              const Divider(height: 1),
              ListTile(
                leading: const Icon(AppIcons.download),
                title: Text(l10n.screensAccountExport),
                subtitle: Text(l10n.screensAccountExportSubtitle),
                trailing:
                    _exporting
                        ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                        : const Icon(AppIcons.chevronRight),
                onTap: _exportAccountData,
              ),
              const Divider(height: 1),
              ListTile(
                leading: Icon(
                  AppIcons.trashForever,
                  color: theme.colorScheme.error,
                ),
                title: Text(
                  l10n.screensAccountDelete,
                  style: TextStyle(color: theme.colorScheme.error),
                ),
                subtitle: Text(l10n.screensAccountDeleteSubtitle),
                trailing: const Icon(AppIcons.chevronRight),
                onTap: _deleteAccount,
              ),
              const Divider(height: 1),
              ListTile(
                leading: const Icon(AppIcons.openExternal),
                title: Text(l10n.screensAccountDeleteWeb),
                subtitle: Text(l10n.screensAccountDeleteWebSubtitle),
                onTap:
                    () => LinkHandler.openUrl(
                      context,
                      LegalLinks.deleteAccountUrl,
                    ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
