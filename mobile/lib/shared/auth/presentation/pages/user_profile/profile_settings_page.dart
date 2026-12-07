import 'dart:io';
import 'package:flutter/material.dart';

import 'package:greenyapp/apps/mobile_user/widgets/app_bar/app_bar.dart';
import 'package:greenyapp/shared/auth/presentation/widgets/user_profile/avatar_selector.dart';
import 'package:greenyapp/shared/auth/presentation/widgets/user_profile/custom_text_field.dart';
import 'package:greenyapp/shared/auth/presentation/widgets/user_profile/primary_button.dart';
import 'package:image_picker/image_picker.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:greenyapp/shared/auth/presentation/bloc/auth/auth_bloc.dart';
import 'package:greenyapp/shared/auth/presentation/bloc/auth/auth_state.dart';
import 'package:greenyapp/shared/core/di/service_locator.dart';
import 'package:greenyapp/shared/auth/domain/repositories/auth_repository.dart';
import 'package:greenyapp/shared/auth/presentation/bloc/auth/auth_event.dart';

class ProfileSettingsScreen extends StatefulWidget {
  const ProfileSettingsScreen({super.key});

  @override
  State<ProfileSettingsScreen> createState() => _ProfileSettingsScreenState();
}

class _ProfileSettingsScreenState extends State<ProfileSettingsScreen> {
  final _formKey = GlobalKey<FormState>();
  final _firstCtl = TextEditingController();
  final _lastCtl = TextEditingController();
  final _phoneCtl = TextEditingController();
  File? _pickedImage;
  bool _loading = false;
  double _progress = 0.0;
  final _picker = ImagePicker();
  // ignore: prefer_typing_uninitialized_variables
  var _initialUser; // will hold the user model

  @override
  void initState() {
    super.initState();
    final st = context.read<AuthBloc>().state;
    if (st is AuthAuthenticated) {
      _initialUser = st.user;
      _firstCtl.text = st.user.firstName ?? '';
      _lastCtl.text = st.user.lastName ?? '';
      _phoneCtl.text = st.user.phoneNumber ?? '';
    }
  }

  @override
  void dispose() {
    _firstCtl.dispose();
    _lastCtl.dispose();
    _phoneCtl.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    final XFile? file = await _picker.pickImage(
      source: ImageSource.gallery,
      maxWidth: 1024,
      maxHeight: 1024,
      imageQuality: 85,
    );
    if (file == null) return;
    setState(() => _pickedImage = File(file.path));
  }

  void _cancel() {
    setState(() {
      _pickedImage = null;
      _firstCtl.text = _initialUser?.firstName ?? '';
      _lastCtl.text = _initialUser?.lastName ?? '';
      _phoneCtl.text = _initialUser?.phoneNumber ?? '';
    });
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() {
      _loading = true;
      _progress = 0.0;
    });

    try {
      final repo = sl<AuthRepository>();
      final updatedUser = await repo.updateProfile(
        firstName: _firstCtl.text.trim(),
        lastName: _lastCtl.text.trim(),
        phoneNumber: _phoneCtl.text.trim(),
        imagePath: _pickedImage?.path,
      );

      // update bloc/UI
      if (!mounted) return;
      context.read<AuthBloc>().add(ProfileUpdatedEvent(user: updatedUser));

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Profile updated'),
          backgroundColor: Colors.green,
        ),
      );
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Update failed: ${e.toString()}')),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _loading = false;
          _progress = 0.0;
        });
      }
    }
  }

  String _initials(user) {
    final fn = user?.firstName ?? '';
    final ln = user?.lastName ?? '';
    var initials = '';
    if (fn.isNotEmpty) initials += fn[0].toUpperCase();
    if (ln.isNotEmpty) initials += ln[0].toUpperCase();
    if (initials.isEmpty && (user?.email ?? '').isNotEmpty) {
      initials = user.email[0].toUpperCase();
    }
    return initials;
  }

  @override
  Widget build(BuildContext context) {
    final user = _initialUser;
    return Scaffold(
      appBar: customAppBar('Settings'),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 8),
            const Text(
              'Profile',
              style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 20),
            Center(
              child: AvatarSelector(
                pickedImage: _pickedImage,
                imageUrl: user?.imageUrl,
                initials: _initials(user),
                onPick: _pickImage,
              ),
            ),
            const SizedBox(height: 8),
            const Center(
              child: Text('Select image', style: TextStyle(color: Colors.grey)),
            ),
            const SizedBox(height: 20),

            Form(
              key: _formKey,
              child: Column(
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: CustomTextField(
                          controller: _firstCtl,
                          label: 'First name',
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: CustomTextField(
                          controller: _lastCtl,
                          label: 'Last name',
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  CustomTextField(
                    label: 'Email',
                    initialValue: user?.email ?? '',
                    readOnly: true,
                  ),
                  const SizedBox(height: 12),
                  CustomTextField(
                    label: 'Id',
                    initialValue: '@${user?.id ?? ''}',
                    readOnly: true,
                  ),
                  const SizedBox(height: 12),
                  /* IntlPhoneField(
                    decoration: InputDecoration(
                      labelText: 'Phone Number',
                      border: OutlineInputBorder(borderSide: BorderSide()),
                    ),
                    initialCountryCode: 'TN',
                    onChanged: (phone) {
                      print(phone.completeNumber);
                    },
                  ),*/
                  CustomTextField(
                    controller: _phoneCtl,
                    label: 'Phone number',
                    keyboardType: TextInputType.phone,
                  ),
                  const SizedBox(height: 24),
                  if (_loading) LinearProgressIndicator(value: _progress),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: PrimaryButton(
                          label: 'Save Changes',
                          onPressed: _save,
                          backgroundColor: const Color.fromRGBO(19, 148, 70, 1),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: PrimaryButton(
                          label: 'Cancel',
                          onPressed: _cancel,
                          backgroundColor: Colors.red,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }
}
