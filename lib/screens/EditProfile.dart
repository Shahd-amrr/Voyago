import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../database/auth_provider.dart';

class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({super.key});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  late String _firstName;
  late String _lastName;
  late String _email;
  late String _mobileNumber;
  late String _country;

  @override
  void initState() {
    super.initState();
    final user = Provider.of<AuthProvider>(context, listen: false).user;
    _firstName = user?.name.split(' ').first ?? '';
    _lastName = user?.name.split(' ').skip(1).join(' ') ?? '';
    _email = user?.email ?? '';
    _mobileNumber = user?.mobileNumber ?? '';
    _country = user?.address ?? '';
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: BackButton(color: Colors.black),
        title: const Text(
          'Edit Profile',
          style: TextStyle(
            color: Colors.black,
            fontWeight: FontWeight.bold,
            fontSize: 32,
          ),
        ),
        centerTitle: true,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
          child: Column(
            children: [
              const SizedBox(height: 16),
              CircleAvatar(
                radius: 70,
                backgroundColor: Colors.grey[200],
                child: Icon(Icons.person, size: 80, color: Colors.grey[400]),
              ),
              const SizedBox(height: 32),
              Form(
                key: _formKey,
                child: Column(
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: _buildTextField(
                            label: 'First name',
                            initialValue: _firstName,
                            onChanged: (val) => _firstName = val,
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: _buildTextField(
                            label: 'Last name',
                            initialValue: _lastName,
                            onChanged: (val) => _lastName = val,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    _buildTextField(
                      label: 'Email',
                      initialValue: _email,
                      onChanged: (val) => _email = val,
                      keyboardType: TextInputType.emailAddress,
                    ),
                    const SizedBox(height: 16),
                    _buildTextField(
                      label: 'Mobile number',
                      initialValue: _mobileNumber,
                      onChanged: (val) => _mobileNumber = val,
                      keyboardType: TextInputType.phone,
                      suffixIcon: const Icon(Icons.phone, color: Colors.purple),
                    ),
                    const SizedBox(height: 16),
                    _buildTextField(
                      label: 'Country',
                      initialValue: _country,
                      onChanged: (val) => _country = val,
                      suffixIcon: const Icon(
                        Icons.language,
                        color: Colors.purple,
                      ),
                    ),
                    const SizedBox(height: 32),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.purple,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(32),
                          ),
                          padding: const EdgeInsets.symmetric(vertical: 16),
                        ),
                        onPressed: () async {
                          if (_formKey.currentState!.validate()) {
                            final name = '$_firstName $_lastName'.trim();
                            await authProvider.updateProfile(
                              name: name,
                              mobileNumber: _mobileNumber,
                              address: _country,
                              // Add email if your updateProfile supports it
                            );
                            if (authProvider.error == null) {
                              Navigator.of(context).pop();
                            } else {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(content: Text(authProvider.error!)),
                              );
                            }
                          }
                        },
                        child:
                            authProvider.isLoading
                                ? const CircularProgressIndicator(
                                  color: Colors.white,
                                )
                                : const Text(
                                  'Save',
                                  style: TextStyle(
                                    fontSize: 18,
                                    color: Colors.white,
                                  ),
                                ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTextField({
    required String label,
    required String initialValue,
    required ValueChanged<String> onChanged,
    TextInputType keyboardType = TextInputType.text,
    Widget? suffixIcon,
  }) {
    return TextFormField(
      initialValue: initialValue,
      decoration: InputDecoration(
        labelText: label,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: Colors.purple),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: Colors.purple),
        ),
        suffixIcon: suffixIcon,
      ),
      keyboardType: keyboardType,
      onChanged: onChanged,
      validator: (val) => (val == null || val.isEmpty) ? 'Required' : null,
    );
  }
}
