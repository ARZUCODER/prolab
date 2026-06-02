import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:prolab/features/authentication/presentation/bloc/auth_bloc.dart';
import 'package:prolab/features/user_profile/data/repositories/user_repository.dart';
import 'package:prolab/presentation/widgets/background_wrapper.dart';
import 'package:prolab/presentation/widgets/glassmorphic_card.dart';

class PhoneNumberFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
      TextEditingValue oldValue,
      TextEditingValue newValue,
      ) {
    String text = newValue.text;
    String digitsOnly = text.replaceAll(RegExp(r'[^0-9]'), '');

    if (digitsOnly.startsWith('998')) {
      digitsOnly = digitsOnly.substring(3);
    }

    if (digitsOnly.length > 9) {
      digitsOnly = digitsOnly.substring(0, 9);
    }

    final formattedText = StringBuffer('+998 ');
    if (digitsOnly.isNotEmpty) {
      formattedText.write('(');
      if (digitsOnly.length >= 2) {
        formattedText.write(digitsOnly.substring(0, 2));
      } else {
        formattedText.write(digitsOnly);
      }
    }

    if (digitsOnly.length > 2) {
      formattedText.write(') ');
      if (digitsOnly.length >= 5) {
        formattedText.write(digitsOnly.substring(2, 5));
      } else {
        formattedText.write(digitsOnly.substring(2));
      }
    }

    if (digitsOnly.length > 5) {
      formattedText.write('-');
      if (digitsOnly.length >= 7) {
        formattedText.write(digitsOnly.substring(5, 7));
      } else {
        formattedText.write(digitsOnly.substring(5));
      }
    }

    if (digitsOnly.length > 7) {
      formattedText.write('-');
      formattedText.write(digitsOnly.substring(7));
    }

    return TextEditingValue(
      text: formattedText.toString(),
      selection: TextSelection.collapsed(offset: formattedText.length),
    );
  }
}

class ProfileSetupWidget extends StatefulWidget {
  const ProfileSetupWidget({super.key});

  @override
  State<ProfileSetupWidget> createState() => _ProfileSetupWidgetState();
}

class _ProfileSetupWidgetState extends State<ProfileSetupWidget> {
  final _formKey = GlobalKey<FormState>();

  final _firstNameController = TextEditingController();
  final _lastNameController = TextEditingController();
  final _patronymicController = TextEditingController();
  final _phoneController = TextEditingController();
  final _dobController = TextEditingController();

  String? _selectedRegion;
  bool _isLoading = false;

  List<String> get _regions => [
    "region_tashkent_city".tr(),
    "region_tashkent_reg".tr(),
    "region_andijan".tr(),
    "region_bukhara".tr(),
    "region_fergana".tr(),
    "region_jizzakh".tr(),
    "region_khorezm".tr(),
    "region_namangan".tr(),
    "region_navoiy".tr(),
    "region_qashqadaryo".tr(),
    "region_qaraqalpaq".tr(),
    "region_samarkand".tr(),
    "region_sirdaryo".tr(),
    "region_surkhandarya".tr(),
  ];

  @override
  void initState() {
    super.initState();
    _prefillUserData();
    _phoneController.text = "+998 ";
  }

  @override
  void dispose() {
    _firstNameController.dispose();
    _lastNameController.dispose();
    _patronymicController.dispose();
    _phoneController.dispose();
    _dobController.dispose();
    super.dispose();
  }

  void _prefillUserData() {
    final user = context.read<AuthBloc>().state.user;
    if (user.isNotEmpty && user.name != null) {
      List<String> names = user.name!.split(' ');
      if (names.isNotEmpty) _firstNameController.text = names.first;
      if (names.length > 1) _lastNameController.text = names.last;
    }
  }

  Future<void> _selectDate(BuildContext context) async {
    DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime(2005),
      firstDate: DateTime(1950),
      lastDate: DateTime.now(),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.dark(
              primary: Color(0xFF00F0FF),
              onPrimary: Colors.black,
              surface: Color(0xFF1E1E1E),
              onSurface: Colors.white,
            ),
            dialogBackgroundColor: const Color(0xFF1E1E1E),
          ),
          child: child!,
        );
      },
    );
    if (picked != null) {
      setState(() {
        _dobController.text = DateFormat('dd.MM.yyyy').format(picked);
      });
    }
  }

  Future<void> _onSkipOrSave({bool isSkip = false}) async {
    if (_isLoading) return;

    if (!isSkip && !_formKey.currentState!.validate()) {
      return;
    }

    setState(() => _isLoading = true);

    try {
      final userId = context.read<AuthBloc>().state.user.id;
      final repo = context.read<UserRepository>();

      String? phoneNumber;
      if (!isSkip) {
        final digits = _phoneController.text.replaceAll(RegExp(r'[^0-9]'), '');
        if (digits.length == 12) {
          phoneNumber = _phoneController.text;
        }
      }

      await repo.completeUserProfile(
        userId: userId,
        firstName: isSkip ? null : _firstNameController.text.trim(),
        lastName: isSkip ? null : _lastNameController.text.trim(),
        patronymic: isSkip ? null : _patronymicController.text.trim(),
        region: isSkip ? null : _selectedRegion,
        dateOfBirth: isSkip ? null : _dobController.text.trim(),
        phoneNumber: phoneNumber,
      );

    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text("error_generic".tr()),
            backgroundColor: Colors.red,
          ),
        );
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthBloc>().state.user;
    if (user.isProfileComplete) {
      return const SizedBox.shrink();
    }

    return BackgroundWrapper(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          title: Text("profile_setup_title".tr(), style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
          centerTitle: true,
          backgroundColor: Colors.transparent,
          elevation: 0,
          automaticallyImplyLeading: false,
          actions: [
            TextButton(
              onPressed: _isLoading ? null : () => _onSkipOrSave(isSkip: true),
              child: Text(
                "profile_setup_skip".tr(),
                style: const TextStyle(
                  color: Color(0xFF00F0FF),
                  fontWeight: FontWeight.bold,
                ),
              ),
            )
          ],
        ),
        body: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: GlassmorphicCard(
              borderGradient: LinearGradient(
                colors: [const Color(0xFF00F0FF).withOpacity(0.3), Colors.transparent],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      "profile_setup_optional_hint".tr(),
                      textAlign: TextAlign.center,
                      style: const TextStyle(fontSize: 16, color: Colors.white70),
                    ),
                    const SizedBox(height: 24),
                    _buildInput(_firstNameController, "label_firstname".tr(), Icons.person_outline),
                    const SizedBox(height: 16),
                    _buildInput(_lastNameController, "label_lastname".tr(), Icons.person),
                    const SizedBox(height: 16),
                    _buildInput(_patronymicController, "label_patronymic".tr(), Icons.people_outline),
                    const SizedBox(height: 16),
                    DropdownButtonFormField<String>(
                      value: _selectedRegion,
                      isExpanded: true,
                      decoration: _inputDeco("label_region".tr(), Icons.location_on),
                      items: _regions.map((String value) {
                        return DropdownMenuItem<String>(
                          value: value,
                          child: Text(
                            value,
                            overflow: TextOverflow.ellipsis,
                            maxLines: 1,
                            style: const TextStyle(fontSize: 14),
                          ),
                        );
                      }).toList(),
                      onChanged: (val) => setState(() => _selectedRegion = val),
                      dropdownColor: const Color(0xFF1E1E1E),
                      style: const TextStyle(color: Colors.white),
                      menuMaxHeight: 300,
                      validator: (value) => value == null ? "error_select_region".tr() : null,
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _dobController,
                      readOnly: true,
                      onTap: () => _selectDate(context),
                      style: const TextStyle(color: Colors.white),
                      decoration: _inputDeco("label_birthdate".tr(), Icons.calendar_today),
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _phoneController,
                      keyboardType: TextInputType.phone,
                      style: const TextStyle(color: Colors.white),
                      decoration: _inputDeco("label_phone".tr(), Icons.phone),
                      inputFormatters: [PhoneNumberFormatter()],
                      validator: (value) {
                        final digits = value?.replaceAll(RegExp(r'[^0-9]'), '') ?? '';
                        if (digits.isNotEmpty && digits.length < 12) {
                          return 'error_enter_full_number'.tr();
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 32),
                    SizedBox(
                      height: 55,
                      child: ElevatedButton(
                        onPressed: _isLoading ? null : () => _onSkipOrSave(isSkip: false),
                        style: ElevatedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          backgroundColor: const Color(0xFF00F0FF),
                          foregroundColor: Colors.black,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(15),
                          ),
                          shadowColor: const Color(0xFF00F0FF).withOpacity(0.4),
                          elevation: 8,
                        ),
                        child: _isLoading
                            ? const SizedBox(
                          width: 24,
                          height: 24,
                          child: CircularProgressIndicator(
                            color: Colors.black,
                            strokeWidth: 2,
                          ),
                        )
                            : Text(
                          "profile_setup_save_button".tr(),
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildInput(TextEditingController ctrl, String label, IconData icon) {
    return TextFormField(
      controller: ctrl,
      textCapitalization: TextCapitalization.words,
      style: const TextStyle(color: Colors.white),
      decoration: _inputDeco(label, icon),
    );
  }

  InputDecoration _inputDeco(String label, IconData icon) {
    return InputDecoration(
      labelText: label,
      labelStyle: const TextStyle(color: Colors.white60),
      prefixIcon: Icon(icon, color: const Color(0xFF00F0FF)),
      filled: true,
      fillColor: Colors.black.withOpacity(0.3),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide.none,
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: Colors.white.withOpacity(0.1)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Color(0xFF00F0FF), width: 1.5),
      ),
      contentPadding: const EdgeInsets.symmetric(vertical: 16, horizontal: 12),
    );
  }
}