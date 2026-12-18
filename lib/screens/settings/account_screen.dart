import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:platepal_tracker/l10n/app_localizations.dart';

import '../../services/account/platepal_account_service.dart';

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
    final valid = RegExp(
      r"^[A-Za-z0-9.!#$%&'*+/=?^_`{|}~-]+@[A-Za-z0-9](?:[A-Za-z0-9-]{0,61}[A-Za-z0-9])?(?:\.[A-Za-z0-9](?:[A-Za-z0-9-]{0,61}[A-Za-z0-9])?)+$",
    ).hasMatch(email);
    return valid
        ? null
        : AppLocalizations.of(context).screensAccountEmailInvalid;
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
              )
              : await _service.login(
                _emailController.text.trim(),
                _passwordController.text,
              );
      if (!mounted) return;
      _passwordController.clear();
      setState(() {
        _state = state;
        _error = null;
      });
    } on PlatePalAccountException catch (error) {
      if (!mounted) return;
      final message =
          switch (error.code) {
            'platepal_invalid_credentials' =>
              l10n.screensAccountLoginFailed,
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
                child: Text(l10n.componentsChatBotProfileCustomizationDialogCancel),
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

  String _formatDate(String? raw) {
    if (raw == null || raw.isEmpty) return '';
    return raw.length >= 10 ? raw.substring(0, 10) : raw;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.screensAccountTitle.toUpperCase()),
      ),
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
                  prefixIcon: const Icon(Icons.email_outlined),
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
                  prefixIcon: const Icon(Icons.lock_outline),
                  border: const OutlineInputBorder(),
                  suffixIcon: IconButton(
                    tooltip:
                        _obscurePassword
                            ? l10n.screensSettingsApiKeySettingsShowKey
                            : l10n.screensSettingsApiKeySettingsHideKey,
                    icon: Icon(
                      _obscurePassword
                          ? Icons.visibility
                          : Icons.visibility_off,
                    ),
                    onPressed:
                        () => setState(
                          () => _obscurePassword = !_obscurePassword,
                        ),
                  ),
                ),
              ),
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
                    Icon(Icons.account_circle, color: theme.colorScheme.primary),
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
                      icon: const Icon(Icons.logout),
                      onPressed: _logout,
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(l10n.screensAccountPlan(state.session.plan)),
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
                    icon: const Icon(Icons.refresh, size: 18),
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
            leading: const Icon(Icons.cloud_outlined),
            title: Text(l10n.screensAccountCloudDishes),
            subtitle: Text(l10n.screensAccountCloudDishesSubtitle),
            trailing: const Icon(Icons.chevron_right),
            onTap: () async {
              await context.push('/settings/cloud-dishes');
              if (mounted) await _load();
            },
          ),
        ),
      ],
    );
  }
}
