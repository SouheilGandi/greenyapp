import 'dart:io' as io;
import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:greenyapp/apps/web_admin/features/users/presentation/widgets/create_user/infos/greeny_textfield.dart';
import 'package:greenyapp/apps/web_admin/features/users/presentation/widgets/create_user/infos/phone_field.dart';

class UserInfoForm extends StatefulWidget {
  final void Function({
    required String email,
    required String password, // ignored in edit mode
    String? firstName,
    String? lastName,
    String? phoneNumber,
    String? avatar,
  })
  onChanged;

  final String? initialEmail;
  final String? initialFirstName;
  final String? initialLastName;
  final String? initialPhoneNumber;
  final String? initialAvatar;

  final bool showPasswordField; // used in CREATE mode
  final bool emailReadOnly; // lock email in EDIT mode
  final bool editMode; // when true, show "Change password" section
  final void Function(String? newPassword)? onNewPasswordChanged;

  final void Function(Uint8List bytes, String filename)? onAvatarFileSelected;

  const UserInfoForm({
    super.key,
    required this.onChanged,
    this.initialEmail,
    this.initialFirstName,
    this.initialLastName,
    this.initialPhoneNumber,
    this.initialAvatar,
    this.showPasswordField = true,
    this.emailReadOnly = false,
    this.onAvatarFileSelected,
    this.editMode = false,
    this.onNewPasswordChanged,
  });

  @override
  State<UserInfoForm> createState() => _UserInfoFormState();
}

class _UserInfoFormState extends State<UserInfoForm> {
  // Controllers
  final _email = TextEditingController();
  final _pwd =
      TextEditingController(); // create: current password; edit: NEW password
  final _pwdConfirm = TextEditingController(); // edit/create: confirm
  final _first = TextEditingController();
  final _last = TextEditingController();

  // Phone as E.164
  String? _phone;

  // Avatar bytes (device-only)
  Uint8List? _avatarBytes;

  // UI state
  bool _obscure = true;
  bool _obscureConfirm = true;
  bool _showChangePwd = false; // EDIT mode only

  // keep same listener ref for remove in dispose
  VoidCallback? _onFieldChanged;

  // Create-mode confirm error
  String? get _pwdError {
    if (!widget.showPasswordField) return null;
    if (_pwdConfirm.text.isEmpty) return null;
    return _pwd.text == _pwdConfirm.text ? null : "Passwords don't match";
  }

  void _emit() {
    // In EDIT mode: only report a new password when both fields match & non-empty
    String? newPwd;
    if (widget.editMode) {
      final a = _pwd.text.trim();
      final b = _pwdConfirm.text.trim();
      newPwd = (a.isNotEmpty && a == b) ? a : null;
      widget.onNewPasswordChanged?.call(newPwd);
    }

    widget.onChanged(
      email: _email.text.trim(),
      password: widget.editMode ? '' : _pwd.text.trim(), // edit ignores this
      firstName: _first.text.trim().isEmpty ? null : _first.text.trim(),
      lastName: _last.text.trim().isEmpty ? null : _last.text.trim(),
      phoneNumber: (_phone == null || _phone!.isEmpty) ? null : _phone,
      avatar:
          null, // device-only avatar; provide bytes via onAvatarFileSelected
    );
  }

  @override
  void initState() {
    super.initState();

    if (widget.initialEmail != null) _email.text = widget.initialEmail!;
    if (widget.initialFirstName != null) _first.text = widget.initialFirstName!;
    if (widget.initialLastName != null) _last.text = widget.initialLastName!;
    if (widget.initialPhoneNumber != null &&
        widget.initialPhoneNumber!.startsWith('+')) {
      _phone = widget.initialPhoneNumber!;
    }

    _onFieldChanged = () {
      if (!mounted) return;
      setState(() {}); // refresh error states/icons
      _emit();
    };

    for (final c in [_email, _pwd, _first, _last, _pwdConfirm]) {
      c.addListener(_onFieldChanged!);
    }

    // BUG FIX: Removed auto-emit on init - was sending empty values to bloc
    // and corrupting state on wizard reopen. Form now only emits on user input.
  }

  @override
  void dispose() {
    if (_onFieldChanged != null) {
      for (final c in [_email, _pwd, _first, _last, _pwdConfirm]) {
        c.removeListener(_onFieldChanged!);
      }
    }
    for (final c in [_email, _pwd, _first, _last, _pwdConfirm]) {
      c.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Container(
      decoration: BoxDecoration(
        color: scheme.surface,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          // Gradient header with avatar
          Container(
            padding: const EdgeInsets.fromLTRB(32, 32, 32, 24),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  scheme.primary.withValues(alpha: 0.08),
                  scheme.primary.withValues(alpha: 0.03),
                ],
              ),
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(20),
              ),
            ),
            child: Column(
              children: [
                // Avatar with animated container
                AnimatedContainer(
                  duration: const Duration(milliseconds: 300),
                  curve: Curves.easeInOut,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: scheme.primary.withValues(alpha: 0.2),
                        blurRadius: 20,
                        spreadRadius: 2,
                      ),
                    ],
                  ),
                  child: CircleAvatar(
                    radius: 50,
                    backgroundColor: scheme.surfaceContainerHighest,
                    backgroundImage: _avatarImage(),
                    child:
                        _avatarImage() == null
                            ? Icon(
                              Icons.person_rounded,
                              size: 48,
                              color: scheme.primary,
                            )
                            : null,
                  ),
                ),
                const SizedBox(height: 12),
                TextButton.icon(
                  onPressed: _editAvatar,
                  icon: const Icon(Icons.edit_outlined, size: 18),
                  label: const Text('Edit Photo'),
                  style: TextButton.styleFrom(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 12,
                    ),
                  ),
                ),
              ],
            ),
          ),

          // Form fields
          Padding(
            padding: const EdgeInsets.all(32),
            child: Column(
              children: [
                // Fields grid
                Wrap(
                  spacing: 16,
                  runSpacing: 16,
                  children: [
                    SizedBox(
                      width: 360,
                      child: GreenyField(
                        controller: _first,
                        label: 'First Name',
                        prefixIcon: Icons.badge_outlined,
                      ),
                    ),
                    SizedBox(
                      width: 360,
                      child: GreenyField(
                        controller: _last,
                        label: 'Last name',
                        prefixIcon: Icons.badge_outlined,
                      ),
                    ),
                    SizedBox(
                      width: 360,
                      child: GreenyField(
                        controller: _email,
                        label: 'Email *',
                        prefixIcon: Icons.mail_outline,
                        readOnly: widget.emailReadOnly,
                        forceGreyWhenReadOnly: true,
                        keyboardType: TextInputType.emailAddress,
                      ),
                    ),
                    SizedBox(
                      width: 360,
                      child: PhoneField(
                        initialE164: widget.initialPhoneNumber,
                        onChangedE164: (e164) {
                          _phone = e164;
                          _emit();
                        },
                      ),
                    ),

                    // CREATE mode password fields
                    if (widget.showPasswordField && !widget.editMode) ...[
                      SizedBox(
                        width: 360,
                        child: GreenyField(
                          controller: _pwd,
                          label: 'Password *',
                          prefixIcon: Icons.lock_outline,
                          obscureText: _obscure,
                          suffix: IconButton(
                            onPressed:
                                () => setState(() => _obscure = !_obscure),
                            icon: Icon(
                              _obscure
                                  ? Icons.visibility_off
                                  : Icons.visibility,
                            ),
                            tooltip: _obscure ? 'Show' : 'Hide',
                          ),
                        ),
                      ),
                      SizedBox(
                        width: 360,
                        child: GreenyField(
                          controller: _pwdConfirm,
                          label: 'Confirm password *',
                          prefixIcon: Icons.lock_outline,
                          obscureText: _obscureConfirm,
                          errorText: _pwdError,
                          suffix: IconButton(
                            onPressed:
                                () => setState(
                                  () => _obscureConfirm = !_obscureConfirm,
                                ),
                            icon: Icon(
                              _obscureConfirm
                                  ? Icons.visibility_off
                                  : Icons.visibility,
                            ),
                            tooltip: _obscureConfirm ? 'Show' : 'Hide',
                          ),
                        ),
                      ),
                    ],
                  ],
                ),

                // EDIT mode: Change password section
                if (widget.editMode) ...[
                  const SizedBox(height: 24),
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: scheme.surfaceContainerHighest.withValues(
                        alpha: 0.3,
                      ),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: scheme.outlineVariant.withValues(alpha: 0.5),
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(
                              Icons.lock_outline,
                              size: 20,
                              color: scheme.primary,
                            ),
                            const SizedBox(width: 8),
                            Text(
                              'Password Settings',
                              style: Theme.of(
                                context,
                              ).textTheme.titleSmall?.copyWith(
                                fontWeight: FontWeight.w600,
                                color: scheme.primary,
                              ),
                            ),
                            const Spacer(),
                            Switch(
                              value: _showChangePwd,
                              onChanged: (v) {
                                setState(() {
                                  _showChangePwd = v;
                                  if (!v) {
                                    _pwd.clear();
                                    _pwdConfirm.clear();
                                    _emit();
                                  }
                                });
                              },
                            ),
                          ],
                        ),
                        AnimatedSize(
                          duration: const Duration(milliseconds: 300),
                          curve: Curves.easeInOut,
                          child:
                              _showChangePwd
                                  ? Column(
                                    children: [
                                      const SizedBox(height: 16),
                                      Wrap(
                                        spacing: 16,
                                        runSpacing: 16,
                                        children: [
                                          SizedBox(
                                            width: 360,
                                            child: GreenyField(
                                              controller: _pwd, // new password
                                              label: 'New password',
                                              prefixIcon: Icons.lock_outline,
                                              obscureText: _obscure,
                                              suffix: IconButton(
                                                onPressed:
                                                    () => setState(
                                                      () =>
                                                          _obscure = !_obscure,
                                                    ),
                                                icon: Icon(
                                                  _obscure
                                                      ? Icons.visibility_off
                                                      : Icons.visibility,
                                                ),
                                              ),
                                            ),
                                          ),
                                          SizedBox(
                                            width: 360,
                                            child: GreenyField(
                                              controller: _pwdConfirm,
                                              label: 'Confirm new password',
                                              prefixIcon: Icons.lock_outline,
                                              obscureText: _obscureConfirm,
                                              errorText:
                                                  _pwd.text.isEmpty &&
                                                          _pwdConfirm
                                                              .text
                                                              .isEmpty
                                                      ? null
                                                      : (_pwd.text ==
                                                              _pwdConfirm.text
                                                          ? null
                                                          : "Passwords don't match"),
                                              suffix: IconButton(
                                                onPressed:
                                                    () => setState(
                                                      () =>
                                                          _obscureConfirm =
                                                              !_obscureConfirm,
                                                    ),
                                                icon: Icon(
                                                  _obscureConfirm
                                                      ? Icons.visibility_off
                                                      : Icons.visibility,
                                                ),
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ],
                                  )
                                  : const SizedBox.shrink(),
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

  // ------------------------- AVATAR -------------------------

  ImageProvider? _avatarImage() {
    if (_avatarBytes != null) return MemoryImage(_avatarBytes!);
    return null;
  }

  Future<void> _pickAvatarFromFiles() async {
    try {
      final res = await FilePicker.platform.pickFiles(
        allowMultiple: false,
        withData: true,
        type: FileType.custom,
        allowedExtensions: const ['png', 'jpg', 'jpeg', 'webp'],
      );
      if (res == null || res.files.isEmpty) return;

      final picked = res.files.first;
      Uint8List? bytes = picked.bytes;

      if (bytes == null && picked.path != null && !kIsWeb) {
        bytes = await io.File(picked.path!).readAsBytes();
      }
      if (bytes == null) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Could not read the selected image.')),
        );
        return;
      }

      setState(() => _avatarBytes = bytes);
      _emit();
      widget.onAvatarFileSelected?.call(bytes, picked.name);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Failed to pick image: $e')));
    }
  }

  Future<void> _editAvatar() async {
    await showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      backgroundColor: Theme.of(context).colorScheme.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) {
        return Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  Text(
                    'Edit Photo',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const Spacer(),
                ],
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  icon: const Icon(Icons.upload),
                  onPressed: () async {
                    await _pickAvatarFromFiles();
                    if (ctx.mounted) Navigator.pop(ctx);
                  },
                  label: const Text('Upload from device'),
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  OutlinedButton(
                    onPressed: () {
                      setState(() => _avatarBytes = null);
                      _emit();
                      Navigator.pop(ctx);
                    },
                    child: const Text('Remove'),
                  ),
                  const Spacer(),
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}
