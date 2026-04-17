import 'package:flutter/material.dart';
import '../services/language_service.dart';
import '../main.dart';

class SettingsScreen extends StatefulWidget {
  final String languageCode;

  const SettingsScreen({super.key, required this.languageCode});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  late String selectedLanguage;

  static const Color primaryColor = Color(0xFF3949AB);
  static const Color bgColor = Color(0xFFF4F6FB);

  @override
  void initState() {
    super.initState();
    selectedLanguage = widget.languageCode;
  }

  Future<void> _changeLanguage(String code) async {
    setState(() {
      selectedLanguage = code;
    });

    await LanguageService.saveLanguage(code);

    if (!mounted) return;
    MyApp.setLocale(context, code);
  }

  @override
  Widget build(BuildContext context) {
    final isEnglish = selectedLanguage == 'en';

    return Scaffold(
      backgroundColor: bgColor,
      appBar: AppBar(
        backgroundColor: primaryColor,
        foregroundColor: Colors.white,
        elevation: 0,
        title: Text(isEnglish ? 'Settings' : 'সেটিংস'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _buildSectionTitle(isEnglish ? 'Preferences' : 'পছন্দসমূহ'),
          const SizedBox(height: 12),

          _buildCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(Icons.language, color: primaryColor),
                    const SizedBox(width: 10),
                    Text(
                      isEnglish ? 'Language' : 'ভাষা',
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                RadioListTile<String>(
                  value: 'en',
                  groupValue: selectedLanguage,
                  activeColor: primaryColor,
                  title: const Text('English'),
                  onChanged: (value) {
                    if (value != null) _changeLanguage(value);
                  },
                ),
                RadioListTile<String>(
                  value: 'bn',
                  groupValue: selectedLanguage,
                  activeColor: primaryColor,
                  title: const Text('বাংলা'),
                  onChanged: (value) {
                    if (value != null) _changeLanguage(value);
                  },
                ),
              ],
            ),
          ),

          const SizedBox(height: 20),
          _buildSectionTitle(isEnglish ? 'About App' : 'অ্যাপ সম্পর্কে'),
          const SizedBox(height: 12),

          _buildCard(
            child: Column(
              children: [
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const CircleAvatar(
                    backgroundColor: Color(0xFFE8EAF6),
                    child: Icon(Icons.info_outline, color: primaryColor),
                  ),
                  title: Text(
                    isEnglish
                        ? 'Meeting Silent Scheduler'
                        : 'মিটিং সাইলেন্ট শিডিউলার',
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                  subtitle: Text(
                    isEnglish
                        ? 'A smart app for managing meeting reminders.'
                        : 'মিটিং রিমাইন্ডার পরিচালনার জন্য একটি স্মার্ট অ্যাপ।',
                  ),
                ),
                const Divider(),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const CircleAvatar(
                    backgroundColor: Color(0xFFFFF3E0),
                    child: Icon(Icons.verified_outlined, color: Colors.orange),
                  ),
                  title: Text(isEnglish ? 'Version' : 'ভার্সন'),
                  subtitle: const Text('1.0.0'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(String text) {
    return Text(
      text,
      style: const TextStyle(
        fontSize: 18,
        fontWeight: FontWeight.w800,
        color: Colors.black87,
      ),
    );
  }

  Widget _buildCard({required Widget child}) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 12,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: child,
    );
  }
}