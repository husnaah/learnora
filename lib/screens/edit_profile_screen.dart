import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';

import '../core/constants/app_colors.dart';
import '../core/constants/app_constants.dart';
import '../core/theme/app_theme.dart';
import '../data/models/user_profile.dart';
import '../data/providers/learning_provider.dart';
import '../data/providers/learning_scope.dart';
import '../features/lessons/widgets/bouncy_tap.dart';
import '../widgets/learnora_avatar.dart';
import 'login_screen.dart';

/// Compact, tactile Edit Profile screen supporting live name/bio/email updates,
/// daily video goal configuration (`1–3 videos/day`), and gallery/camera/preset
/// profile picture selection.
class EditProfileScreen extends StatefulWidget {
  /// Creates an [EditProfileScreen].
  const EditProfileScreen({
    super.key,
    this.imagePicker,
  });

  /// Optional [ImagePicker] override for testing.
  final ImagePicker? imagePicker;

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  late final TextEditingController _fullNameController;
  late final TextEditingController _bioController;
  late final TextEditingController _emailController;
  late final ImagePicker _picker;

  late UserProfile _initialProfile;
  late int _selectedDailyGoal;
  late String _selectedAvatarUrl;
  String? _selectedAvatarFilePath;
  bool _initialized = false;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _picker = widget.imagePicker ?? ImagePicker();
    _fullNameController = TextEditingController();
    _bioController = TextEditingController();
    _emailController = TextEditingController();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_initialized) {
      _initialized = true;
      _initialProfile = LearningScope.read(context).userProfile;
      _fullNameController.text = _initialProfile.fullName;
      _bioController.text = _initialProfile.bio;
      _emailController.text = _initialProfile.email;
      _selectedDailyGoal = _initialProfile.dailyGoalVideos;
      _selectedAvatarUrl = _initialProfile.avatarUrl;
      _selectedAvatarFilePath = _initialProfile.avatarFilePath;

      _fullNameController.addListener(_onFieldChanged);
      _bioController.addListener(_onFieldChanged);
      _emailController.addListener(_onFieldChanged);
    }
  }

  void _onFieldChanged() {
    if (mounted) {
      setState(() {});
    }
  }

  @override
  void dispose() {
    _fullNameController.removeListener(_onFieldChanged);
    _bioController.removeListener(_onFieldChanged);
    _emailController.removeListener(_onFieldChanged);
    _fullNameController.dispose();
    _bioController.dispose();
    _emailController.dispose();
    super.dispose();
  }

  UserProfile get _draftProfile => UserProfile(
        fullName: _fullNameController.text.trim().isEmpty
            ? _initialProfile.fullName
            : _fullNameController.text.trim(),
        bio: _bioController.text.trim().isEmpty
            ? _initialProfile.bio
            : _bioController.text.trim(),
        email: _emailController.text.trim().isEmpty
            ? _initialProfile.email
            : _emailController.text.trim(),
        dailyGoalVideos: _selectedDailyGoal,
        avatarUrl: _selectedAvatarUrl,
        avatarFilePath: _selectedAvatarFilePath,
      );

  bool get _hasUnsavedChanges {
    return _fullNameController.text.trim() != _initialProfile.fullName ||
        _bioController.text.trim() != _initialProfile.bio ||
        _emailController.text.trim() != _initialProfile.email ||
        _selectedDailyGoal != _initialProfile.dailyGoalVideos ||
        _selectedAvatarUrl != _initialProfile.avatarUrl ||
        _selectedAvatarFilePath != _initialProfile.avatarFilePath;
  }

  Future<void> _pickImage(ImageSource source) async {
    Navigator.of(context).pop();
    try {
      final XFile? file = await _picker.pickImage(
        source: source,
        maxWidth: 720,
        maxHeight: 720,
        imageQuality: 85,
      );
      if (!mounted || file == null) return;
      setState(() {
        _selectedAvatarFilePath = file.path;
      });
    } on PlatformException catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(
            content: Text(
              'Unable to access photos right now. Try a studio avatar preset below.',
            ),
          ),
        );
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(
            content: Text(
              'Photo selection unavailable on this device. Choose a preset avatar instead.',
            ),
          ),
        );
    }
  }

  void _openPhotoPickerSheet() {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (BuildContext sheetContext) {
        final TextTheme textTheme = Theme.of(sheetContext).textTheme;

        return SafeArea(
          top: false,
          child: Container(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
            decoration: const BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Center(
                  child: Container(
                    width: 36,
                    height: 4,
                    decoration: BoxDecoration(
                      color: const Color(0xFFE2E8F0),
                      borderRadius: BorderRadius.circular(100),
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                Text(
                  'Choose Photo or Preset',
                  style: textTheme.titleMedium?.copyWith(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: AppColors.midnightNavy,
                  ),
                ),
                const SizedBox(height: 12),
                _PhotoOptionRow(
                  icon: Icons.photo_library_rounded,
                  iconBg: const Color(0xFFEFF6FF),
                  iconColor: AppColors.royalBlue,
                  title: 'Choose from Gallery',
                  onTap: () => _pickImage(ImageSource.gallery),
                ),
                const SizedBox(height: 8),
                _PhotoOptionRow(
                  icon: Icons.photo_camera_rounded,
                  iconBg: const Color(0xFFF0FDF4),
                  iconColor: const Color(0xFF059669),
                  title: 'Take a Photo',
                  onTap: () => _pickImage(ImageSource.camera),
                ),
                const SizedBox(height: 16),
                Text(
                  'Quick Studio Avatars',
                  style: AppTheme.metadataTextStyle.copyWith(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: const Color(0xFF64748B),
                  ),
                ),
                const SizedBox(height: 10),
                SizedBox(
                  height: 58,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: UserProfile.studioAvatarPresets.length,
                    separatorBuilder: (BuildContext _, int _) =>
                        const SizedBox(width: 12),
                    itemBuilder: (BuildContext context, int index) {
                      final String presetUrl =
                          UserProfile.studioAvatarPresets[index];
                      final bool isSelected =
                          _selectedAvatarFilePath == null &&
                              _selectedAvatarUrl == presetUrl;

                      return BouncyTap(
                        onTap: () {
                          setState(() {
                            _selectedAvatarFilePath = null;
                            _selectedAvatarUrl = presetUrl;
                          });
                          Navigator.of(sheetContext).pop();
                        },
                        child: LearnoraAvatar(
                          size: 54,
                          avatarUrl: presetUrl,
                          initials: 'ML',
                          borderColor: isSelected
                              ? AppColors.royalBlue
                              : AppColors.slateBorder,
                          borderWidth: isSelected ? 2 : 1.5,
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Future<void> _saveProfile() async {
    if (!_hasUnsavedChanges || _isSaving) return;
    if (!(_formKey.currentState?.validate() ?? false)) return;

    setState(() => _isSaving = true);
    final LearningProvider provider = LearningScope.read(context);
    final bool saved = await provider.updateUserProfile(_draftProfile);
    if (!mounted) return;

    setState(() => _isSaving = false);

    if (saved) {
      Navigator.of(context).pop(true);
    } else {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(
              provider.errorMessage ?? 'Could not save profile changes.',
            ),
            backgroundColor: AppColors.error,
          ),
        );
    }
  }

  Future<void> _handleSignOut() async {
    if (_isSaving) return;
    final LearningProvider provider = LearningScope.read(context);
    await provider.signOut();
    if (!mounted) return;

    Navigator.of(context).pushAndRemoveUntil(
      LoginScreen.fadeRoute(),
      (Route<dynamic> _) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final TextTheme textTheme = Theme.of(context).textTheme;
    final bool isGuestMode = LearningScope.of(context).isGuestMode;
    final bool canSave = _hasUnsavedChanges && !_isSaving;
    final UserProfile preview = _draftProfile;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: <Widget>[
            // Compact App Bar
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppConstants.screenHorizontalPadding,
                AppConstants.space12,
                AppConstants.screenHorizontalPadding,
                AppConstants.space12,
              ),
              child: Row(
                children: <Widget>[
                  BouncyTap(
                    onTap: () => Navigator.of(context).maybePop(),
                    child: Container(
                      width: 40,
                      height: 40,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: AppColors.surface,
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: AppColors.slateBorder,
                          width: 1,
                        ),
                      ),
                      child: const Icon(
                        Icons.arrow_back_rounded,
                        size: 20,
                        color: AppColors.midnightNavy,
                      ),
                    ),
                  ),
                  const SizedBox(width: AppConstants.space12),
                  Expanded(
                    child: Text(
                      'Edit Profile',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: textTheme.titleLarge?.copyWith(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        color: AppColors.midnightNavy,
                      ),
                    ),
                  ),
                  BouncyTap(
                    onTap: canSave ? _saveProfile : null,
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      curve: Curves.easeOutCubic,
                      height: 36,
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: canSave
                            ? AppColors.royalBlue
                            : const Color(0xFFE2E8F0),
                        borderRadius: BorderRadius.circular(100),
                      ),
                      child: _isSaving
                          ? const SizedBox(
                              width: 16,
                              height: 16,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                          : Text(
                              'Save',
                              style: AppTheme.metadataTextStyle.copyWith(
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
                                color: canSave
                                    ? Colors.white
                                    : const Color(0xFF94A3B8),
                              ),
                            ),
                    ),
                  ),
                ],
              ),
            ),

            // Scrollable Form Content
            Expanded(
              child: SingleChildScrollView(
                keyboardDismissBehavior:
                    ScrollViewKeyboardDismissBehavior.onDrag,
                padding: const EdgeInsets.fromLTRB(
                  AppConstants.screenHorizontalPadding,
                  4,
                  AppConstants.screenHorizontalPadding,
                  AppConstants.space24,
                ),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: <Widget>[
                      // 1. Centered Hero Avatar Card
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 18,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.surface,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: AppColors.slateBorder,
                            width: 1,
                          ),
                          boxShadow: AppConstants.cardShadow,
                        ),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: <Widget>[
                            BouncyTap(
                              onTap: _openPhotoPickerSheet,
                              child: Stack(
                                clipBehavior: Clip.none,
                                children: <Widget>[
                                  LearnoraAvatar(
                                    size: 84,
                                    avatarUrl: _selectedAvatarUrl,
                                    avatarFilePath: _selectedAvatarFilePath,
                                    initials: preview.initials,
                                    borderColor: AppColors.royalBlue,
                                    borderWidth: 2,
                                  ),
                                  Positioned(
                                    right: -2,
                                    bottom: -2,
                                    child: Container(
                                      width: 28,
                                      height: 28,
                                      alignment: Alignment.center,
                                      decoration: BoxDecoration(
                                        color: AppColors.royalBlue,
                                        shape: BoxShape.circle,
                                        border: Border.all(
                                          color: AppColors.surface,
                                          width: 2,
                                        ),
                                      ),
                                      child: const Icon(
                                        Icons.camera_alt_rounded,
                                        size: 14,
                                        color: Colors.white,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 10),
                            BouncyTap(
                              onTap: _openPhotoPickerSheet,
                              child: Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 4,
                                ),
                                child: Text(
                                  'Change profile photo',
                                  style: AppTheme.metadataTextStyle.copyWith(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w600,
                                    color: AppColors.royalBlue,
                                  ),
                                ),
                              ),
                            ),
                            if (isGuestMode) ...<Widget>[
                              const SizedBox(height: 8),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFEEF2FF),
                                  borderRadius: BorderRadius.circular(100),
                                ),
                                child: Text(
                                  'Guest Demo Session',
                                  style: AppTheme.metadataTextStyle.copyWith(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.royalBlue,
                                  ),
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),

                      const SizedBox(height: 14),

                      // 2. Grouped Form Fields Card
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: AppColors.surface,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: AppColors.slateBorder,
                            width: 1,
                          ),
                          boxShadow: AppConstants.cardShadow,
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            _ProfileInputField(
                              label: 'Full Name',
                              controller: _fullNameController,
                              hintText: 'Enter your full name',
                              textCapitalization: TextCapitalization.words,
                              validator: (String? value) {
                                if (value == null || value.trim().isEmpty) {
                                  return 'Please enter your name.';
                                }
                                return null;
                              },
                            ),
                            const SizedBox(height: 12),
                            _ProfileInputField(
                              label: 'Headline / Role',
                              controller: _bioController,
                              hintText: 'e.g. UI/UX & Flutter Enthusiast',
                              textCapitalization: TextCapitalization.sentences,
                              validator: (String? value) {
                                if (value == null || value.trim().isEmpty) {
                                  return 'Please enter a short headline.';
                                }
                                return null;
                              },
                            ),
                            const SizedBox(height: 12),
                            _ProfileInputField(
                              label: 'Email Address',
                              controller: _emailController,
                              hintText: 'you@example.com',
                              keyboardType: TextInputType.emailAddress,
                              validator: (String? value) {
                                final String trimmed = (value ?? '').trim();
                                if (trimmed.isEmpty ||
                                    !trimmed.contains('@') ||
                                    !trimmed.contains('.')) {
                                  return 'Enter a valid email address.';
                                }
                                return null;
                              },
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 14),

                      // 3. Compact Daily Learning Goal Card
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: AppColors.surface,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: AppColors.slateBorder,
                            width: 1,
                          ),
                          boxShadow: AppConstants.cardShadow,
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Text(
                              'Daily Learning Goal',
                              style: textTheme.titleSmall?.copyWith(
                                fontSize: 14.5,
                                fontWeight: FontWeight.w700,
                                color: AppColors.midnightNavy,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              'Syncs directly with your daily streak target.',
                              style: textTheme.bodySmall?.copyWith(
                                fontSize: 12,
                                color: const Color(0xFF64748B),
                              ),
                            ),
                            const SizedBox(height: 12),
                            Row(
                              children: <int>[1, 2, 3].map((int goalCount) {
                                final bool isSelected =
                                    _selectedDailyGoal == goalCount;
                                final String label =
                                    '$goalCount ${goalCount == 1 ? 'video' : 'videos'}/day';

                                return Expanded(
                                  child: Padding(
                                    padding: EdgeInsets.only(
                                      right: goalCount == 3 ? 0 : 8,
                                    ),
                                    child: BouncyTap(
                                      onTap: () {
                                        setState(() {
                                          _selectedDailyGoal = goalCount;
                                        });
                                      },
                                      child: AnimatedContainer(
                                        duration:
                                            const Duration(milliseconds: 180),
                                        curve: Curves.easeOutCubic,
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 6,
                                          vertical: 10,
                                        ),
                                        alignment: Alignment.center,
                                        decoration: BoxDecoration(
                                          color: isSelected
                                              ? AppColors.royalBlue
                                              : const Color(0xFFF8FAFC),
                                          borderRadius:
                                              BorderRadius.circular(12),
                                          border: Border.all(
                                            color: isSelected
                                                ? AppColors.royalBlue
                                                : AppColors.slateBorder,
                                            width: 1,
                                          ),
                                        ),
                                        child: FittedBox(
                                          fit: BoxFit.scaleDown,
                                          child: Text(
                                            label,
                                            maxLines: 1,
                                            style: AppTheme.metadataTextStyle
                                                .copyWith(
                                              fontSize: 12,
                                              fontWeight: FontWeight.w700,
                                              color: isSelected
                                                  ? Colors.white
                                                  : AppColors.slate700,
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                );
                              }).toList(),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 16),

                      // 4. Subtle Sign Out Button
                      Center(
                        child: BouncyTap(
                          onTap: _handleSignOut,
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 10,
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: <Widget>[
                                const Icon(
                                  Icons.logout_rounded,
                                  size: 16,
                                  color: Color(0xFFEF4444),
                                ),
                                const SizedBox(width: 6),
                                Text(
                                  isGuestMode ? 'Exit Guest Mode' : 'Sign Out',
                                  style: AppTheme.metadataTextStyle.copyWith(
                                    fontSize: 13.5,
                                    fontWeight: FontWeight.w600,
                                    color: const Color(0xFFEF4444),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ProfileInputField extends StatelessWidget {
  const _ProfileInputField({
    required this.label,
    required this.controller,
    required this.hintText,
    required this.validator,
    this.keyboardType = TextInputType.text,
    this.textCapitalization = TextCapitalization.none,
  });

  final String label;
  final TextEditingController controller;
  final String hintText;
  final FormFieldValidator<String> validator;
  final TextInputType keyboardType;
  final TextCapitalization textCapitalization;

  @override
  Widget build(BuildContext context) {
    final TextTheme textTheme = Theme.of(context).textTheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(
          label,
          style: AppTheme.metadataTextStyle.copyWith(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: const Color(0xFF475569),
          ),
        ),
        const SizedBox(height: 6),
        TextFormField(
          controller: controller,
          keyboardType: keyboardType,
          textCapitalization: textCapitalization,
          validator: validator,
          style: textTheme.bodyMedium?.copyWith(
            fontSize: 14,
            fontWeight: FontWeight.w500,
            color: AppColors.midnightNavy,
          ),
          decoration: InputDecoration(
            isDense: true,
            filled: true,
            fillColor: const Color(0xFFF8FAFC),
            hintText: hintText,
            hintStyle: textTheme.bodyMedium?.copyWith(
              fontSize: 14,
              color: const Color(0xFF94A3B8),
            ),
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 14,
              vertical: 12,
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(
                color: AppColors.slateBorder,
                width: 1,
              ),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(
                color: AppColors.slateBorder,
                width: 1,
              ),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(
                color: AppColors.royalBlue,
                width: 1.5,
              ),
            ),
            errorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(
                color: AppColors.error,
                width: 1,
              ),
            ),
            focusedErrorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(
                color: AppColors.error,
                width: 1.5,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _PhotoOptionRow extends StatelessWidget {
  const _PhotoOptionRow({
    required this.icon,
    required this.iconBg,
    required this.iconColor,
    required this.title,
    required this.onTap,
  });

  final IconData icon;
  final Color iconBg;
  final Color iconColor;
  final String title;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final TextTheme textTheme = Theme.of(context).textTheme;

    return BouncyTap(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: const Color(0xFFF8FAFC),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppColors.slateBorder, width: 1),
        ),
        child: Row(
          children: <Widget>[
            Container(
              width: 36,
              height: 36,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: iconBg,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, size: 19, color: iconColor),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                title,
                style: textTheme.titleSmall?.copyWith(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: AppColors.midnightNavy,
                ),
              ),
            ),
            const Icon(
              Icons.chevron_right_rounded,
              size: 18,
              color: Color(0xFF94A3B8),
            ),
          ],
        ),
      ),
    );
  }
}
