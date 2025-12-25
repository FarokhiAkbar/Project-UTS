// screens/phone_verification_screen.dart
import 'package:flutter/material.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import '../constants/colors.dart';
import '../constants/api_config.dart';
import '../widgets/custom_button.dart';
import '../widgets/graduation_cap_painter.dart';
import 'home_screen.dart';
import 'login_screen.dart';

class PhoneVerificationScreen extends StatefulWidget {
  const PhoneVerificationScreen({Key? key}) : super(key: key);

  @override
  State<PhoneVerificationScreen> createState() =>
      _PhoneVerificationScreenState();
}

class _PhoneVerificationScreenState extends State<PhoneVerificationScreen> {
  String _selectedCountryCode = '+62';
  final TextEditingController _phoneController = TextEditingController();
  final List<TextEditingController> _otpControllers =
      List.generate(6, (index) => TextEditingController());
  final List<FocusNode> _otpFocusNodes =
      List.generate(6, (index) => FocusNode());
  bool _isCodeSent = false;
  bool _isLoading = false;
  String? _phoneNumber;
  String _errorMessage = '';
  DateTime? _codeSentTime;

  @override
  void initState() {
    super.initState();
    _loadPhoneNumber();
  }

  @override
  void dispose() {
    _phoneController.dispose();
    for (var controller in _otpControllers) {
      controller.dispose();
    }
    for (var node in _otpFocusNodes) {
      node.dispose();
    }
    super.dispose();
  }

  Future<void> _loadPhoneNumber() async {
    final prefs = await SharedPreferences.getInstance();
    final phone = prefs.getString('user_phone');
    final codeSentTime = prefs.getString('code_sent_time');
    
    if (phone != null) {
      setState(() {
        _phoneController.text = phone.substring(_selectedCountryCode.length);
        _phoneNumber = phone;
      });
    }
    
    if (codeSentTime != null) {
      _codeSentTime = DateTime.parse(codeSentTime);
      // Cek apakah kode masih valid (masa berlaku 10 menit)
      if (_codeSentTime!.add(const Duration(minutes: 10)).isAfter(DateTime.now())) {
        setState(() {
          _isCodeSent = true;
        });
      }
    }
  }

  Future<void> _sendCode() async {
    if (_phoneController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter your phone number')),
      );
      return;
    }

    // Validasi format nomor telepon sederhana
    final phoneRegex = RegExp(r'^\d{8,13}$');
    if (!phoneRegex.hasMatch(_phoneController.text.trim())) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Invalid phone number format. Enter 8-13 digits.')),
      );
      return;
    }

    setState(() {
      _isLoading = true;
      _errorMessage = '';
    });

    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('jwt_token');

      if (token == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Authentication failed, please login again')),
        );
        return;
      }

      // Gabungkan kode negara dengan nomor telepon
      _phoneNumber = _selectedCountryCode + _phoneController.text.trim();
      await prefs.setString('user_phone', _phoneNumber!);
      
      // Simpan waktu pengiriman kode
      _codeSentTime = DateTime.now();
      await prefs.setString('code_sent_time', _codeSentTime!.toIso8601String());

      final response = await http.post(
        Uri.parse('$BASE_URL/auth/send-verification'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: json.encode({
          'phone': _phoneNumber,
        }),
      );

      if (response.statusCode == 200) {
        setState(() {
          _isCodeSent = true;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Verification code sent successfully!')),
        );
      } else {
        final errorData = json.decode(response.body);
        setState(() {
          _errorMessage = errorData['message'] ?? 'Failed to send verification code';
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(_errorMessage)),
        );
      }
    } catch (e) {
      setState(() {
        _errorMessage = 'Connection error: $e';
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(_errorMessage), backgroundColor: Colors.red),
      );
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  Future<void> _verifyCode() async {
    String otp = _otpControllers.map((c) => c.text.trim()).join();
    if (otp.length < 6) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please enter the complete 6-digit code.'),
          backgroundColor: AppColors.orange,
        ),
      );
      return;
    }

    // Periksa masa berlaku kode (10 menit)
    if (_codeSentTime != null && 
        _codeSentTime!.add(const Duration(minutes: 10)).isBefore(DateTime.now())) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Verification code has expired. Please request a new one.'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    setState(() {
      _isLoading = true;
      _errorMessage = '';
    });

    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('jwt_token');

      if (token == null || _phoneNumber == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Authentication failed, please login again')),
        );
        return;
      }

      final response = await http.post(
        Uri.parse('$BASE_URL/auth/verify-phone'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: json.encode({
          'phone': _phoneNumber,
          'code': otp,
        }),
      );

      if (response.statusCode == 200) {
        // Simpan status verifikasi
        await prefs.setBool('phone_verified', true);
        await prefs.remove('code_sent_time'); // Hapus data waktu kode
        
        // Navigasi ke halaman home
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(builder: (context) => const HomeScreen()),
        );
      } else {
        final errorData = json.decode(response.body);
        setState(() {
          _errorMessage = errorData['message'] ?? 'Invalid verification code';
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(_errorMessage)),
        );
      }
    } catch (e) {
      setState(() {
        _errorMessage = 'Connection error: $e';
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(_errorMessage), backgroundColor: Colors.red),
      );
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.white,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 20),
              // Logo dan Judul- Centered
              Center(
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    SizedBox(
                      width: 48,
                      height: 48,
                      child: CustomPaint(
                        painter: GraduationCapPainter(
                          color: AppColors.primaryBlue,
                          accentColor: AppColors.orange,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    const Text(
                      'Ajari',
                      style: TextStyle(
                        fontSize: 32,
                        fontWeight: FontWeight.bold,
                        color: AppColors.primaryBlue,
                        letterSpacing: 1,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 48),
              Text(
                _isCodeSent ? 'Verify Phone' : 'Phone Verification',
                style: const TextStyle(
                  fontSize: 32,
                  fontWeight: FontWeight.bold,
                  color: Colors.black87,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                _isCodeSent
                    ? 'We have sent a 6-digit code to ${_selectedCountryCode}${_phoneController.text}.'
                    : 'Enter your phone number to receive verification code',
                style: const TextStyle(
                  fontSize: 14,
                  color: AppColors.grey,
                  height: 1.5,
                ),
              ),
              if (_errorMessage.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(top: 16.0),
                  child: Text(
                    _errorMessage,
                    style: const TextStyle(
                      color: Colors.red,
                      fontSize: 14,
                    ),
                  ),
                ),
              if (_isCodeSent && _codeSentTime != null)
                Padding(
                  padding: const EdgeInsets.only(top: 8.0),
                  child: Text(
                    'Code expires in: ${_getRemainingTime()}',
                    style: TextStyle(
                      color: Colors.grey[600],
                      fontSize: 13,
                    ),
                  ),
                ),
              const SizedBox(height: 40),
              if (!_isCodeSent) _buildPhoneNumberInput(),
              if (_isCodeSent) ...[
                _buildOtpInput(),
                const SizedBox(height: 30),
                Center(
                  child: GestureDetector(
                    onTap: _isLoading
                        ? null
                        : () {
                            for (var c in _otpControllers) {
                              c.clear();
                            }
                            _otpFocusNodes[0].requestFocus();
                            // Resend code functionality
                            _sendCode();
                          },
                    child: RichText(
                      text: const TextSpan(
                        text: "Didn't receive the code? ",
                        style: TextStyle(
                          color: AppColors.grey,
                          fontSize: 14,
                        ),
                        children: [
                          TextSpan(
                            text: 'Resend Code',
                            style: TextStyle(
                              color: AppColors.primaryBlue,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
              const SizedBox(height: 40),
              CustomButton(
                text: _isLoading
                    ? 'LOADING...'
                    : (_isCodeSent ? 'VERIFY' : 'SEND CODE'),
                onPressed: _isLoading ? null : (_isCodeSent ? _verifyCode : _sendCode),
                backgroundColor: AppColors.primaryBlue,
              ),
              const SizedBox(height: 24),
              if (!_isCodeSent) ...[
                Center(
                  child: RichText(
                    textAlign: TextAlign.center,
                    text: const TextSpan(
                      text: 'By tapping Sign up you accept all our ',
                      style: TextStyle(
                        color: AppColors.grey,
                        fontSize: 13,
                        height: 1.5,
                      ),
                      children: [
                        TextSpan(
                          text: 'terms',
                          style: TextStyle(
                            color: AppColors.primaryBlue,
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const TextSpan(text: ' and '),
                        TextSpan(
                          text: 'condition',
                          style: TextStyle(
                            color: AppColors.primaryBlue,
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 60),
                const Center(
                  child: Text(
                    'Already have an account?',
                    style: TextStyle(
                      color: AppColors.grey,
                      fontSize: 14,
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                CustomButton(
                  text: 'SIGN IN',
                  onPressed: () {
                    Navigator.of(context).pushReplacement(
                      MaterialPageRoute(
                        builder: (context) => const LoginScreen(),
                      ),
                    );
                  },
                  isOutlined: true,
                  textColor: AppColors.primaryBlue,
                ),
              ],
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }

  String _getRemainingTime() {
    if (_codeSentTime == null) return '00:00';
    
    final expirationTime = _codeSentTime!.add(const Duration(minutes: 10));
    final remainingSeconds = expirationTime.difference(DateTime.now()).inSeconds;
    
    if (remainingSeconds <= 0) {
      return '00:00';
    }
    
    final minutes = remainingSeconds ~/ 60;
    final seconds = remainingSeconds % 60;
    
    return '${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
  }

  Widget _buildPhoneNumberInput() {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(4),
        border: Border.all(
          color: AppColors.orange,
          width: 1.5,
        ),
        color: Colors.white,
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10),
            decoration: const BoxDecoration(
              border: Border(
                right: BorderSide(color: Color(0xFFE0E0E0), width: 1.0),
              ),
            ),
            child: DropdownButtonHideUnderline(
              child: DropdownButton<String>(
                value: _selectedCountryCode,
                icon: const Icon(Icons.keyboard_arrow_down,
                    color: Colors.black87),
                style: const TextStyle(color: Colors.black87, fontSize: 16),
                items: ['+62', '+1', '+44', '+81'].map((String value) {
                  return DropdownMenuItem<String>(
                    value: value,
                    child: Text(value),
                  );
                }).toList(),
                onChanged: (value) {
                  setState(() {
                    _selectedCountryCode = value!;
                  });
                },
              ),
            ),
          ),
          Expanded(
            child: TextField(
              controller: _phoneController,
              keyboardType: TextInputType.phone,
              decoration: const InputDecoration(
                hintText: 'Type your phone number',
                hintStyle: TextStyle(
                  color: AppColors.grey,
                  fontSize: 15,
                ),
                filled: true,
                fillColor: Colors.white,
                contentPadding:
                    EdgeInsets.symmetric(horizontal: 15, vertical: 18),
                border: InputBorder.none,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildOtpInput() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: List.generate(6, (index) {
        return SizedBox(
          width: 40,
          child: TextFormField(
            controller: _otpControllers[index],
            focusNode: _otpFocusNodes[index],
            keyboardType: TextInputType.number,
            textAlign: TextAlign.center,
            maxLength: 1,
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: AppColors.primaryBlue,
            ),
            decoration: const InputDecoration(
              counterText: "",
              contentPadding: EdgeInsets.symmetric(vertical: 8),
              enabledBorder: UnderlineInputBorder(
                borderSide: BorderSide(color: Color(0xFFE0E0E0), width: 1.5),
              ),
              focusedBorder: UnderlineInputBorder(
                borderSide: BorderSide(color: AppColors.primaryBlue, width: 2),
              ),
            ),
            onChanged: (value) {
              if (value.isNotEmpty) {
                if (index < 5) {
                  _otpFocusNodes[index + 1].requestFocus();
                } else {
                  _otpFocusNodes[index].unfocus();
                  if (value.length == 1) {
                    _verifyCode();
                  }
                }
              } else if (index > 0) {
                _otpFocusNodes[index - 1].requestFocus();
              }
            },
            onFieldSubmitted: (value) {
              if (index == 5 && value.length == 1) {
                _verifyCode();
              }
            },
          ),
        );
      }),
    );
  }
}