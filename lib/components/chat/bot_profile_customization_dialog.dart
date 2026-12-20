import 'package:material_ui/material_ui.dart';
import 'package:image_picker/image_picker.dart';
import 'package:platepal_tracker/l10n/app_localizations.dart';
import 'dart:io';
import '../../models/chat_profile.dart';
import '../../services/storage/chat_profile_service.dart';
import 'package:platepal_tracker/themes/app_icons.dart';

class BotProfileCustomizationDialog extends StatefulWidget {
  final ChatBotProfile initialProfile;
  final Function(ChatBotProfile) onProfileUpdated;

  const BotProfileCustomizationDialog({
    super.key,
    required this.initialProfile,
    required this.onProfileUpdated,
  });

  @override
  State<BotProfileCustomizationDialog> createState() =>
      _BotProfileCustomizationDialogState();
}

class _BotProfileCustomizationDialogState
    extends State<BotProfileCustomizationDialog> {
  late TextEditingController _nameController;
  String? _avatarUrl;
  late BotPersonalityType _selectedPersonality;
  bool _isLoading = false;
  final ImagePicker _imagePicker = ImagePicker();

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.initialProfile.name);
    _avatarUrl = widget.initialProfile.avatarUrl;
    _selectedPersonality = BotPersonalityType.fromString(
      widget.initialProfile.personalityType,
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    final l10n = AppLocalizations.of(context);

    final source = await showModalBottomSheet<ImageSource>(
      context: context,
      builder:
          (context) => Column(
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
    );

    if (source != null) {
      final pickedFile = await _imagePicker.pickImage(source: source);
      if (pickedFile != null) {
        setState(() {
          _avatarUrl = pickedFile.path;
        });
      }
    }
  }

  void _removeAvatar() {
    setState(() {
      _avatarUrl = null;
    });
  }

  Future<void> _saveProfile() async {
    final l10n = AppLocalizations.of(context);

    if (_nameController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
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

    try {
      final updatedProfile = widget.initialProfile.copyWith(
        name: _nameController.text.trim(),
        avatarUrl: _avatarUrl,
        personalityType: _selectedPersonality.value,
        lastUpdated: DateTime.now(),
      );

      final success = await ChatProfileService.saveBotProfile(updatedProfile);

      if (success && mounted) {
        widget.onProfileUpdated(updatedProfile);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              l10n.componentsChatBotProfileCustomizationDialogProfileSaved,
            ),
          ),
        );
        Navigator.of(context).pop();
      } else if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              l10n.componentsChatBotProfileCustomizationDialogProfileSaveFailed,
            ),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              l10n.componentsChatBotProfileCustomizationDialogProfileSaveFailed,
            ),
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  Widget _buildAvatarSection() {
    final l10n = AppLocalizations.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Semantics(
          button: true,
          label: l10n.componentsChatBotProfileCustomizationDialogChangeAvatar,
          onTap: _pickImage,
          excludeSemantics: true,
          child: GestureDetector(
            onTap: _pickImage,
            child: Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Theme.of(context).colorScheme.surfaceContainerHighest,
                border: Border.all(
                  color: Theme.of(context).colorScheme.outline,
                  width: 2,
                ),
              ),
              child:
                  _avatarUrl != null
                      ? ClipOval(
                        child:
                            _avatarUrl!.startsWith('http')
                                ? Image.network(
                                  _avatarUrl!,
                                  fit: BoxFit.cover,
                                  errorBuilder:
                                      (context, error, stackTrace) =>
                                          _buildDefaultAvatar(),
                                )
                                : Image.file(
                                  File(_avatarUrl!),
                                  fit: BoxFit.cover,
                                  errorBuilder:
                                      (context, error, stackTrace) =>
                                          _buildDefaultAvatar(),
                                ),
                      )
                      : _buildDefaultAvatar(),
            ),
          ),
        ),
        const SizedBox(height: 12),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            TextButton.icon(
              onPressed: _pickImage,
              icon: const Icon(AppIcons.camera, size: 18),
              label: Text(
                l10n.componentsChatBotProfileCustomizationDialogChangeAvatar,
              ),
            ),
            if (_avatarUrl != null) ...[
              const SizedBox(width: 8),
              TextButton.icon(
                onPressed: _removeAvatar,
                icon: const Icon(AppIcons.trash, size: 18),
                label: Text(
                  l10n.componentsChatBotProfileCustomizationDialogRemoveAvatar,
                ),
                style: TextButton.styleFrom(
                  foregroundColor: Theme.of(context).colorScheme.error,
                ),
              ),
            ],
          ],
        ),
      ],
    );
  }

  Widget _buildDefaultAvatar() {
    return Icon(
      AppIcons.robot,
      size: 40,
      color: Theme.of(context).colorScheme.onSurfaceVariant,
    );
  }

  String _getPersonalityDisplayName(BotPersonalityType personality) {
    final l10n = AppLocalizations.of(context);

    switch (personality) {
      case BotPersonalityType.nutritionist:
        return l10n
            .componentsChatBotProfileCustomizationDialogProfessionalNutritionist;
      case BotPersonalityType.casualGymbro:
        return l10n.componentsChatBotProfileCustomizationDialogCasualGymBro;
      case BotPersonalityType.angryGreg:
        return l10n.componentsChatBotProfileCustomizationDialogAngryGreg;
      case BotPersonalityType.veryAngryBro:
        return l10n.componentsChatBotProfileCustomizationDialogVeryAngryBro;
      case BotPersonalityType.fitnessCoach:
        return l10n.componentsChatBotProfileCustomizationDialogFitnessCoach;
      case BotPersonalityType.nice:
        return l10n.componentsChatBotProfileCustomizationDialogNiceAndFriendly;
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);

    return AlertDialog(
      title: Text(
        l10n.componentsChatBotProfileCustomizationDialogEditBotProfile,
      ),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _buildAvatarSection(),
            const SizedBox(height: 24),
            TextFormField(
              controller: _nameController,
              decoration: InputDecoration(
                labelText:
                    l10n.componentsChatBotProfileCustomizationDialogBotName,
                border: const OutlineInputBorder(),
                prefixIcon: const Icon(AppIcons.robot),
              ),
              textInputAction: TextInputAction.next,
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<BotPersonalityType>(
              initialValue: _selectedPersonality,
              decoration: InputDecoration(
                labelText:
                    l10n.componentsChatBotProfileCustomizationDialogPersonality,
                border: const OutlineInputBorder(),
                prefixIcon: const Icon(AppIcons.thought),
              ),
              items:
                  BotPersonalityType.values.map((personality) {
                    return DropdownMenuItem(
                      value: personality,
                      child: Text(_getPersonalityDisplayName(personality)),
                    );
                  }).toList(),
              onChanged: (value) {
                if (value != null) {
                  setState(() {
                    _selectedPersonality = value;
                  });
                }
              },
            ),
          ],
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
