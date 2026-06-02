import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:prolab/presentation/widgets/cyber_background.dart';

class ComplexAnalysisSettingsScreen extends StatefulWidget {
  const ComplexAnalysisSettingsScreen({super.key});

  @override
  State<ComplexAnalysisSettingsScreen> createState() => _ComplexAnalysisSettingsScreenState();
}

class _ComplexAnalysisSettingsScreenState extends State<ComplexAnalysisSettingsScreen> with SingleTickerProviderStateMixin {
  bool _isLoading = false;

  final _priceCtrl = TextEditingController();
  final _primaryApiKeyCtrl = TextEditingController();
  final _backupApiKeyCtrl = TextEditingController();
  bool _isFree = false;

  String _primaryModel = 'Gemini 2.5 Flash';
  String _backupModel = 'Gemini 2.5 Flash';
  final List<String> _aiModels = [
    'Gemini 2.5 Flash-Lite',
    'Gemini 2.5 Flash',
    'Gemini 2.5 Pro',
    'GPT-4o',
    'GPT-4o-mini',
  ];

  final Map<String, TextEditingController> _prompts = {
    'uz': TextEditingController(),
    'ru': TextEditingController(),
    'en': TextEditingController(),
    'kaa': TextEditingController(),
  };
  String _selectedLang = 'uz';

  @override
  void initState() {
    super.initState();
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    setState(() => _isLoading = true);
    try {
      final doc = await FirebaseFirestore.instance.collection('app_config').doc('complex_analysis').get();
      if (doc.exists && doc.data() != null) {
        final data = doc.data()!;
        _priceCtrl.text = (data['price'] ?? 0).toString();
        _isFree = data['isFree'] ?? false;
        _primaryApiKeyCtrl.text = data['primaryApiKey'] ?? '';
        _backupApiKeyCtrl.text = data['backupApiKey'] ?? '';

        if (_aiModels.contains(data['primaryModel'])) _primaryModel = data['primaryModel'];
        if (_aiModels.contains(data['backupModel'])) _backupModel = data['backupModel'];

        final p = data['prompts'] as Map<String, dynamic>? ?? {};
        _prompts.forEach((key, ctrl) => ctrl.text = p[key] ?? '');
      }
    } catch (e) {
      debugPrint("Error loading settings: $e");
    } finally {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _saveSettings() async {
    await _forceCreateTestDoc(showMessage: false);

    setState(() => _isLoading = true);
    try {
      final double price = double.tryParse(_priceCtrl.text) ?? 0;
      Map<String, String> promptsToSave = {};
      _prompts.forEach((key, ctrl) => promptsToSave[key] = ctrl.text);

      await FirebaseFirestore.instance.collection('app_config').doc('complex_analysis').set({
        'price': price,
        'isFree': _isFree,
        'primaryApiKey': _primaryApiKeyCtrl.text,
        'backupApiKey': _backupApiKeyCtrl.text,
        'primaryModel': _primaryModel,
        'backupModel': _backupModel,
        'prompts': promptsToSave,
        'updatedAt': FieldValue.serverTimestamp(),
      });

      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("msg_settings_saved".tr())));
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("${'error_generic'.tr()} $e")));
    } finally {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _forceCreateTestDoc({bool showMessage = true}) async {
    setState(() => _isLoading = true);
    try {
      final double price = double.tryParse(_priceCtrl.text) ?? 0;

      await FirebaseFirestore.instance.collection('tests').doc('complex_analysis_v1').set({
        'title': {
          'uz': 'Kompleks AI Tahlil',
          'ru': 'Комплексный ИИ Анализ',
          'en': 'Complex AI Analysis',
          'kaa': 'Kompleks AI Tallaw'
        },
        'description': {
          'uz': 'Sun\'iy intellekt yordamida chuqur kasbiy tahlil',
          'ru': 'Глубокий профессиональный анализ с помощью ИИ'
        },
        'price': price,
        'isActive': true,
        'isFree': _isFree,
        'testType': 'complex_ai',
        'durationMinutes': 0,
        'tag': 'AI PREMIUM',
        'order': 0,
        'productId': 'complex_analysis_consumable',
        'updatedAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));

      if (showMessage && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text("msg_payme_fixed".tr()),
              backgroundColor: Colors.green,
            )
        );
      }
    } catch (e) {
      if (showMessage && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text("${'error_generic'.tr()} $e"),
              backgroundColor: Colors.red,
            )
        );
      }
    } finally {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: CyberBackground(
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
              color: Colors.black.withOpacity(0.5),
              child: Row(
                children: [
                  IconButton(onPressed: () => context.go('/dashboard'), icon: const Icon(Icons.arrow_back, color: Colors.white)),
                  const SizedBox(width: 16),
                  Text("settings_ai_title".tr(), style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold)),
                  const Spacer(),
                  ElevatedButton.icon(
                    onPressed: _isLoading ? null : () => _forceCreateTestDoc(showMessage: true),
                    icon: const Icon(Icons.build),
                    label: Text("settings_fix_payme".tr()),
                    style: ElevatedButton.styleFrom(backgroundColor: Colors.orange, foregroundColor: Colors.black),
                  ),
                  const SizedBox(width: 16),
                  ElevatedButton.icon(
                    onPressed: _isLoading ? null : _saveSettings,
                    icon: const Icon(Icons.save),
                    label: Text("btn_save".tr().toUpperCase()),
                    style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF00F0FF), foregroundColor: Colors.black),
                  )
                ],
              ),
            ),

            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(40),
                child: Center(
                  child: Container(
                    constraints: const BoxConstraints(maxWidth: 900),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text("settings_price_status".tr(), style: const TextStyle(color: Color(0xFF00F0FF), fontSize: 18, fontWeight: FontWeight.bold)),
                        const SizedBox(height: 16),
                        Row(
                          children: [
                            Expanded(child: _buildTextField("settings_price_label".tr(), _priceCtrl, isNumber: true)),
                            const SizedBox(width: 20),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                              decoration: BoxDecoration(color: Colors.white.withOpacity(0.05), borderRadius: BorderRadius.circular(10)),
                              child: Row(
                                children: [
                                  Text("settings_make_free".tr(), style: const TextStyle(color: Colors.white)),
                                  Switch(value: _isFree, onChanged: (v) => setState(() => _isFree = v), activeColor: const Color(0xFF00F0FF)),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 32),

                        Text("settings_ai_config".tr(), style: const TextStyle(color: Color(0xFF00F0FF), fontSize: 18, fontWeight: FontWeight.bold)),
                        const SizedBox(height: 16),
                        Row(
                          children: [
                            Expanded(child: _buildTextField("settings_primary_key".tr(), _primaryApiKeyCtrl)),
                            const SizedBox(width: 16),
                            Expanded(child: _buildDropdown("Primary Model", _primaryModel, (v) => setState(() => _primaryModel = v!))),
                          ],
                        ),
                        const SizedBox(height: 16),
                        Row(
                          children: [
                            Expanded(child: _buildTextField("settings_backup_key".tr(), _backupApiKeyCtrl)),
                            const SizedBox(width: 16),
                            Expanded(child: _buildDropdown("Backup Model", _backupModel, (v) => setState(() => _backupModel = v!))),
                          ],
                        ),
                        const SizedBox(height: 32),

                        Text("settings_prompt_template".tr(), style: const TextStyle(color: Color(0xFF00F0FF), fontSize: 18, fontWeight: FontWeight.bold)),
                        const SizedBox(height: 16),
                        Row(
                          children: ['uz', 'ru', 'en', 'kaa'].map((lang) {
                            final isSelected = _selectedLang == lang;
                            return InkWell(
                              onTap: () => setState(() => _selectedLang = lang),
                              child: Container(
                                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                                decoration: BoxDecoration(
                                  border: Border(bottom: BorderSide(color: isSelected ? const Color(0xFF00F0FF) : Colors.transparent, width: 2)),
                                ),
                                child: Text(lang.toUpperCase(), style: TextStyle(color: isSelected ? const Color(0xFF00F0FF) : Colors.grey, fontWeight: FontWeight.bold)),
                              ),
                            );
                          }).toList(),
                        ),
                        const SizedBox(height: 10),
                        Container(
                          height: 400,
                          decoration: BoxDecoration(color: Colors.white.withOpacity(0.05), borderRadius: BorderRadius.circular(10), border: Border.all(color: Colors.white10)),
                          child: TextField(
                            controller: _prompts[_selectedLang],
                            maxLines: null,
                            style: const TextStyle(color: Colors.white, fontFamily: 'monospace'),
                            decoration: InputDecoration(border: InputBorder.none, contentPadding: const EdgeInsets.all(20), hintText: "settings_prompt_hint".tr(), hintStyle: const TextStyle(color: Colors.white24)),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTextField(String label, TextEditingController ctrl, {bool isNumber = false}) {
    return TextField(
      controller: ctrl,
      keyboardType: isNumber ? TextInputType.number : TextInputType.text,
      style: const TextStyle(color: Colors.white),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: const TextStyle(color: Colors.white54),
        filled: true,
        fillColor: Colors.white.withOpacity(0.05),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
        focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: Color(0xFF00F0FF))),
      ),
    );
  }

  Widget _buildDropdown(String label, String value, Function(String?) onChanged) {
    if (!_aiModels.contains(value)) value = _aiModels.first;
    return DropdownButtonFormField<String>(
      value: value,
      dropdownColor: const Color(0xFF1E1E1E),
      style: const TextStyle(color: Colors.white),
      decoration: InputDecoration(labelText: label, labelStyle: const TextStyle(color: Colors.white54), filled: true, fillColor: Colors.white.withOpacity(0.05), border: OutlineInputBorder(borderRadius: BorderRadius.circular(10))),
      items: _aiModels.map((m) => DropdownMenuItem(value: m, child: Text(m))).toList(),
      onChanged: onChanged,
    );
  }
}