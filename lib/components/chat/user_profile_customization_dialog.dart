import 'dart:io';

import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path_provider/path_provider.dart';
import 'package:platepal_tracker/l10n/app_localizations.dart';
import 'package:platepal_tracker/themes/app_icons.dart';

import '../../models/chat_buddy.dart';
import '../../models/chat_profile.dart';
import '../../services/storage/chat_profile_service.dart';
import 'user_avatar.dart';

class UserProfileCustomizationDialog extends StatefulWidget {
  final ChatUserProfile initialProfile;
  final Function(ChatUserProfile) onProfileUpdated;

  const UserProfileCustomizationDialog({
    super.key,
    required this.initialProfile,
    required this.onProfileUpdated,
  });

  @override
  State<UserProfileCustomizationDialog> createState() =>
      _UserProfileCustomizationDialogState();
}

class _UserProfileCustomizationDialogState
    extends State<UserProfileCustomizationDialog> {
  late TextEditingController _usernameController;

  /// A buddy value, a stored picture path, or a freshly picked file's path.
  String? _avatarValue;

  /// Set while [_avatarValue] is a picker temp file that still has to be
  /// copied into app storage on save.
  bool _avatarIsNewPicture = false;
  bool _isLoading = false;
  final ImagePicker _imagePicker = ImagePicker();

  @override
  void initState() {
    super.initState();
    _usernameController = TextEditingController(
      text: widget.initialProfile.username,
    );
    _avatarValue = widget.initialProfile.avatarUrl;
  }

  @override
  void dispose() {
    _usernameController.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    final l10n = AppLocalizations.of(context);

    final source = await showModalBottomSheet<ImageSource>(
      context: context,
      builder:
          (context) => SafeArea(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                ListTile(
                  leading: const Icon(AppIcons.camera),
                  title: Text(
                    l10n.componentsChatBotProfileCustomizationDialogTakePhoto,
                  ),
                  onTap: () => Navigator.pop(context, ImageSource.camera),
                ),
                ListTile(
                  leading: const Icon(AppIcons.images),
                  title: Text(
                    l10n.componentsChatBotProfileCustomizationDialogChooseFromGallery,
                  ),
                  onTap: () => Navigator.pop(context, ImageSource.gallery),
                ),
              ],
            ),
          ),
    );

    if (source != null) {
      final pickedFile = await _imagePicker.pickImage(source: source);
      if (pickedFile != null && mounted) {
        setState(() {
          _avatarValue = pickedFile.path;
          _avatarIsNewPicture = true;
        });
      }
    }
  }

  void _pickBuddy(ChatBuddy buddy) {
    setState(() {
      _avatarValue = buddy.avatarValue;
      _avatarIsNewPicture = false;
    });
  }

  Future<void> _saveProfile() async {
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);

    if (_usernameController.text.trim().isEmpty) {
      messenger.showSnackBar(
        SnackBar(
          content: Text(
            l10n.componentsChatBotProfileCustomizationDialogRequiredField,
          ),
        ),
      );
      return;
    }

    setState(() {
      _isLoading = true;
    });

    var success = false;
    ChatUserProfile? updatedProfile;
    try {
      var avatarValue = _avatarValue;
      if (_avatarIsNewPicture && avatarValue != null) {
        avatarValue = await persistChatAvatar(
          File(avatarValue),
          documentsDirectory: await getApplicationDocumentsDirectory(),
        );
      }
      // Built directly: copyWith cannot replace a picture with "none".
      updatedProfile = ChatUserProfile(
        userId: widget.initialProfile.userId,
        username: _usernameController.text.trim(),
        avatarUrl: avatarValue,
        lastUpdated: DateTime.now(),
      );
      success = await ChatProfileService.saveUserProfile(updatedProfile);
    } catch (e) {
      success = false;
    }
    if (!mounted) return;
    setState(() {
      _isLoading = false;
    });
    if (success && updatedProfile != null) {
      widget.onProfileUpdated(updatedProfile);
      messenger.showSnackBar(
        SnackBar(
          content: Text(
            l10n.componentsChatBotProfileCustomizationDialogProfileSaved,
          ),
        ),
      );
      Navigator.of(context).pop();
    } else {
      messenger.showSnackBar(
        SnackBar(
          content: Text(
            l10n.componentsChatBotProfileCustomizationDialogProfileSaveFailed,
          ),
        ),
      );
    }
  }

  Widget _buildBuddyOption(ChatBuddy buddy, bool selected) {
    final theme = Theme.of(context);
    final label = chatBuddyLabel(AppLocalizations.of(context), buddy);
    return Semantics(
      button: true,
      selected: selected,
      label: label,
      onTap: () => _pickBuddy(buddy),
      excludeSemantics: true,
      child: Tooltip(
        message: label,
        child: InkWell(
          onTap: () => _pickBuddy(buddy),
          child: Container(
            width: 52,
            height: 52,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              border: Border.all(
                // The outline, not the pale primary, carries the selection
                // against light surfaces.
                color:
                    selected
                        ? theme.colorScheme.onSurface
                        : Colors.transparent,
                width: 2,
              ),
            ),
            child: UserAvatar(avatarValue: buddy.avatarValue, size: 44),
          ),
        ),
      ),
    );
  }

  Widget _buildAvatarSection() {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final selectedBuddy = ChatBuddy.fromAvatarValue(_avatarValue);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Semantics(
          image: true,
          label:
              selectedBuddy == null
                  ? l10n.componentsChatUserAvatarOwnPicture
                  : chatBuddyLabel(l10n, selectedBuddy),
          child: UserAvatar(avatarValue: _avatarValue, size: 88),
        ),
        const SizedBox(height: 16),
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: Text(
            l10n.componentsChatUserAvatarChoose.toUpperCase(),
            semanticsLabel: l10n.componentsChatUserAvatarChoose,
            style: theme.textTheme.labelSmall,
          ),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 2,
          runSpacing: 2,
          alignment: WrapAlignment.center,
          children: [
            for (final buddy in ChatBuddy.values)
              _buildBuddyOption(buddy, buddy == selectedBuddy),
          ],
        ),
        const SizedBox(height: 12),
        OutlinedButton.icon(
          onPressed: _isLoading ? null : _pickImage,
          icon: const Icon(AppIcons.camera, size: 18),
          label: Text(l10n.componentsChatUserAvatarUpload),
        ),
        const SizedBox(height: 6),
        Text(
          l10n.componentsChatUserAvatarLocalHint,
          textAlign: TextAlign.center,
          style: theme.textTheme.bodySmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);

    return AlertDialog(
      title: Text(l10n.componentsChatUserProfileCustomizationDialogEditUserProfile),
      content: SizedBox(
        width: 320,
        child: SingleChildScrollView(
          child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _buildAvatarSection(),
            const SizedBox(height: 24),
            TextFormField(
              controller: _usernameController,
              decoration: InputDecoration(
                labelText: l10n.componentsChatUserProfileCustomizationDialogUsername,
                border: const OutlineInputBorder(),
                prefixIcon: const Icon(AppIcons.person),
              ),
              textInputAction: TextInputAction.done,
              onFieldSubmitted: (_) => _saveProfile(),
            ),
          ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: _isLoading ? null : () => Navigator.of(context).pop(),
          child: Text(l10n.componentsChatBotProfileCustomizationDialogCancel),
        ),
        ElevatedButton(
          onPressed: _isLoading ? null : _saveProfile,
          child:
              _isLoading
                  ? SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      valueColor: AlwaysStoppedAnimation<Color>(
                        theme.colorScheme.onPrimary,
                      ),
                    ),
                  )
                  : Text(l10n.componentsChatBotProfileCustomizationDialogSave),
        ),
      ],
    );
  }
}
