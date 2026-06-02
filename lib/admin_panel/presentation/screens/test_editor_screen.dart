import 'dart:convert';
import 'dart:ui';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:prolab/admin_panel/data/repositories/admin_test_repository.dart';
import 'package:prolab/data/models/option_model.dart';
import 'package:prolab/data/models/question_model.dart';
import 'package:prolab/data/models/test_model.dart';
import 'package:prolab/data/repositories/test_repository.dart';
import 'package:prolab/presentation/widgets/cyber_background.dart';

class TestEditorScreen extends StatefulWidget {
  final String testId;
  final TestModel? existingTest;

  const TestEditorScreen({super.key, required this.testId, this.existingTest});

  @override
  State<TestEditorScreen> createState() => _TestEditorScreenState();
}

class _TestEditorScreenState extends State<TestEditorScreen> with TickerProviderStateMixin {
  late TabController _mainTabController;
  late TabController _langTabController;
  final _formKey = GlobalKey<FormState>();

  final AdminTestRepository _repo = AdminTestRepository();
  final TestRepository _publicRepo = TestRepository();

  final Map<String, TextEditingController> _titleCtrls = {
    'uz': TextEditingController(), 'ru': TextEditingController(),
    'en': TextEditingController(), 'kaa': TextEditingController()
  };
  final Map<String, TextEditingController> _descCtrls = {
    'uz': TextEditingController(), 'ru': TextEditingController(),
    'en': TextEditingController(), 'kaa': TextEditingController()
  };

  final _priceCtrl = TextEditingController();
  final _durationCtrl = TextEditingController();
  final _tagCtrl = TextEditingController();
  final _productIdCtrl = TextEditingController();
  final _orderCtrl = TextEditingController();

  String _testType = 'riasec';
  bool _isFree = true;
  bool _isActive = true;

  final _primaryApiKeyCtrl = TextEditingController();
  final _backupApiKeyCtrl = TextEditingController();
  String _primaryModel = 'Gemini 2.5 Flash-Lite';
  String _backupModel = 'Gemini 2.5 Flash';

  final Map<String, TextEditingController> _promptControllers = {
    'uz': TextEditingController(),
    'ru': TextEditingController(),
    'en': TextEditingController(),
    'kaa': TextEditingController(),
  };
  String _selectedPromptLang = 'uz';

  List<QuestionModel> _questions = [];
  bool _isLoading = false;

  final List<String> _aiModels = [
    'Gemini 2.5 Flash-Lite',
    'Gemini Flash-Lite Latest',
    'Gemini Flash Latest',
    'Gemini 2.5 Flash',
    'Gemini 2.5 Pro',
    'GPT-4o',
    'GPT-4o-mini',
    'gemini-2.5-flash-lite',
  ];

  @override
  void initState() {
    super.initState();
    _mainTabController = TabController(length: 4, vsync: this);
    _langTabController = TabController(length: 4, vsync: this);

    if (widget.existingTest != null) {
      _initExistingData();
    } else {
      _loadDefaultAIConfig();
    }
  }

  @override
  void dispose() {
    _mainTabController.dispose();
    _langTabController.dispose();
    _titleCtrls.forEach((_, c) => c.dispose());
    _descCtrls.forEach((_, c) => c.dispose());
    _priceCtrl.dispose();
    _durationCtrl.dispose();
    _tagCtrl.dispose();
    _productIdCtrl.dispose();
    _orderCtrl.dispose();
    _primaryApiKeyCtrl.dispose();
    _backupApiKeyCtrl.dispose();
    for (var ctrl in _promptControllers.values) {
      ctrl.dispose();
    }
    super.dispose();
  }

  Future<void> _loadDefaultAIConfig() async {
    try {
      final doc = await FirebaseFirestore.instance.collection('app_config').doc('ai_settings').get();
      if (doc.exists && doc.data() != null) {
        final data = doc.data()!;
        setState(() {
          _primaryApiKeyCtrl.text = data['defaultApiKey'] ?? '';
          _primaryModel = data['defaultModel'] ?? 'Gemini 2.5 Flash';

          if (data['defaultPrompts'] != null) {
            final prompts = data['defaultPrompts'];
            _promptControllers['uz']?.text = prompts['uz'] ?? '';
            _promptControllers['ru']?.text = prompts['ru'] ?? '';
            _promptControllers['en']?.text = prompts['en'] ?? '';
            _promptControllers['kaa']?.text = prompts['kaa'] ?? '';
          }
        });
      }
    } catch (e) {
      debugPrint("Default AI Config Error: $e");
    }
  }

  Future<void> _initExistingData() async {
    final t = widget.existingTest!;

    _titleCtrls.forEach((key, ctrl) => ctrl.text = t.title[key] ?? '');
    _descCtrls.forEach((key, ctrl) => ctrl.text = t.description[key] ?? '');

    _priceCtrl.text = t.price.toString();
    _durationCtrl.text = t.durationMinutes.toString();
    _tagCtrl.text = t.tag;
    _testType = t.testType;
    _isFree = t.isFree;
    _isActive = true;
    _productIdCtrl.text = t.productId ?? '';
    _orderCtrl.text = t.order.toString();

    if (t.aiConfig != null) {
      _primaryApiKeyCtrl.text = t.aiConfig!['primaryApiKey'] ?? '';
      _backupApiKeyCtrl.text = t.aiConfig!['backupApiKey'] ?? '';

      String loadedPrimary = t.aiConfig!['primaryModel'] ?? _aiModels.first;
      if (_aiModels.contains(loadedPrimary)) {
        _primaryModel = loadedPrimary;
      } else {
        _primaryModel = _aiModels.first;
      }

      String loadedBackup = t.aiConfig!['backupModel'] ?? _aiModels.last;
      if (_aiModels.contains(loadedBackup)) {
        _backupModel = loadedBackup;
      } else {
        _backupModel = _aiModels.length > 1 ? _aiModels[1] : _aiModels.first;
      }

      final prompts = Map<String, dynamic>.from(t.aiConfig!['prompts'] ?? {});
      _promptControllers['uz']?.text = prompts['uz'] ?? '';
      _promptControllers['ru']?.text = prompts['ru'] ?? '';
      _promptControllers['en']?.text = prompts['en'] ?? '';
      _promptControllers['kaa']?.text = prompts['kaa'] ?? '';
    }

    setState(() => _isLoading = true);
    try {
      final qs = await _publicRepo.getQuestionsForTest(t.id);
      setState(() {
        _questions = qs;
        _isLoading = false;
      });
    } catch (e) {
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
                  IconButton(
                    onPressed: () {
                      if (context.canPop()) {
                        context.pop();
                      } else {
                        context.go('/tests');
                      }
                    },
                    icon: const Icon(Icons.arrow_back, color: Colors.white),
                  ),
                  const SizedBox(width: 16),
                  Text(
                    widget.testId == 'new' ? "btn_add".tr() : "btn_edit".tr(),
                    style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                  const Spacer(),
                  ElevatedButton.icon(
                    onPressed: _isLoading ? null : _saveTest,
                    icon: const Icon(Icons.save),
                    label: Text("btn_save".tr()),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF00F0FF),
                      foregroundColor: Colors.black,
                    ),
                  )
                ],
              ),
            ),
            Container(
              color: Colors.black.withOpacity(0.5),
              child: TabBar(
                controller: _mainTabController,
                indicatorColor: const Color(0xFF00F0FF),
                labelColor: const Color(0xFF00F0FF),
                unselectedLabelColor: Colors.grey,
                tabs: [
                  Tab(text: "tab_general".tr()),
                  Tab(text: "tab_ai_settings".tr()),
                  Tab(text: "tab_questions".tr()),
                  Tab(text: "tab_json".tr()),
                ],
              ),
            ),
            Expanded(
              child: _isLoading
                  ? const Center(child: CircularProgressIndicator(color: Color(0xFF00F0FF)))
                  : ClipRRect(
                child: BackdropFilter(
                  filter: ImageFilter.blur(sigmaX: 5, sigmaY: 5),
                  child: Container(
                    color: Colors.black.withOpacity(0.2),
                    child: TabBarView(
                      controller: _mainTabController,
                      children: [
                        _buildGeneralInfoTab(),
                        _buildAiSettingsTab(),
                        _buildQuestionsTab(),
                        _buildJsonTab(),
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

  Widget _buildGeneralInfoTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(40),
      child: Center(
        child: Container(
          constraints: const BoxConstraints(maxWidth: 900),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  height: 45,
                  margin: const EdgeInsets.only(bottom: 20),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.05),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: Colors.white10),
                  ),
                  child: TabBar(
                    controller: _langTabController,
                    indicator: BoxDecoration(
                      color: const Color(0xFF00F0FF).withOpacity(0.2),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: const Color(0xFF00F0FF)),
                    ),
                    labelColor: const Color(0xFF00F0FF),
                    unselectedLabelColor: Colors.grey,
                    tabs: const [
                      Tab(text: "O'ZBEKCHA"),
                      Tab(text: "РУССКИЙ"),
                      Tab(text: "ENGLISH"),
                      Tab(text: "QARAQALPAQSHA"),
                    ],
                  ),
                ),

                SizedBox(
                  height: 250,
                  child: TabBarView(
                    controller: _langTabController,
                    children: ['uz', 'ru', 'en', 'kaa'].map((lang) {
                      return Column(
                        children: [
                          _buildTextField("${'label_title'.tr()} (${lang.toUpperCase()})", _titleCtrls[lang]!),
                          const SizedBox(height: 16),
                          _buildTextField("label_description".tr(), _descCtrls[lang]!, maxLines: 3),
                        ],
                      );
                    }).toList(),
                  ),
                ),

                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: DropdownButtonFormField<String>(
                        value: _testType,
                        dropdownColor: const Color(0xFF1E1E1E),
                        style: const TextStyle(color: Colors.white),
                        decoration: _inputDeco("TYPE"),
                        items: [
                          DropdownMenuItem(value: 'riasec', child: Text("RIASEC (${'more_professions'.tr()})")),
                          const DropdownMenuItem(value: 'eysenck', child: Text("Eysenck")),
                          const DropdownMenuItem(value: 'iq', child: Text("IQ")),
                        ],
                        onChanged: (v) => setState(() => _testType = v!),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(child: _buildTextField("label_tag".tr(), _tagCtrl)),
                  ],
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(child: _buildTextField("label_duration".tr(), _durationCtrl, isNumber: true)),
                    const SizedBox(width: 16),
                    Expanded(child: _buildTextField("label_salary".tr(), _priceCtrl, isNumber: true)),
                  ],
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(child: _buildTextField("label_order".tr(), _orderCtrl, isNumber: true)),
                    const SizedBox(width: 16),
                    Expanded(child: _buildTextField("label_product_id".tr(), _productIdCtrl)),
                  ],
                ),
                const SizedBox(height: 24),
                Row(
                  children: [
                    Switch(
                      value: _isFree,
                      onChanged: (v) => setState(() => _isFree = v),
                      activeColor: const Color(0xFF00F0FF),
                    ),
                    Text("settings_make_free".tr(), style: const TextStyle(color: Colors.white)),
                    const SizedBox(width: 32),
                    Switch(
                      value: _isActive,
                      onChanged: (v) => setState(() => _isActive = v),
                      activeColor: Colors.blueAccent,
                    ),
                    Text("label_active".tr(), style: const TextStyle(color: Colors.white)),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildAiSettingsTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(40),
      child: Center(
        child: Container(
          constraints: const BoxConstraints(maxWidth: 900),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text("settings_ai_config".tr(), style: const TextStyle(color: Color(0xFF00F0FF), fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 16),
              _buildTextField("settings_primary_key".tr(), _primaryApiKeyCtrl),
              const SizedBox(height: 16),
              _buildDropdown("MODEL (Primary)", _primaryModel, (val) => setState(() => _primaryModel = val!)),

              const SizedBox(height: 32),

              _buildTextField("settings_backup_key".tr(), _backupApiKeyCtrl),
              const SizedBox(height: 16),
              _buildDropdown("MODEL (Backup)", _backupModel, (val) => setState(() => _backupModel = val!)),

              const SizedBox(height: 40),

              Row(
                children: [
                  _langTabButton("O'ZBEKCHA", 'uz'),
                  _langTabButton("РУССКИЙ", 'ru'),
                  _langTabButton("ENGLISH", 'en'),
                  _langTabButton("QARAQALPAQSHA", 'kaa'),
                ],
              ),
              const Divider(color: Colors.white24),
              const SizedBox(height: 16),

              Text("${'settings_prompt_template'.tr()} (${_selectedPromptLang.toUpperCase()})", style: const TextStyle(color: Colors.white70)),
              const SizedBox(height: 8),
              Container(
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.05),
                  border: Border.all(color: Colors.white24),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: TextField(
                  controller: _promptControllers[_selectedPromptLang],
                  style: const TextStyle(color: Colors.white, fontSize: 14, fontFamily: 'Courier'),
                  maxLines: 20,
                  decoration: InputDecoration(
                    border: InputBorder.none,
                    contentPadding: const EdgeInsets.all(16),
                    hintText: "settings_prompt_hint".tr(),
                    hintStyle: const TextStyle(color: Colors.white24),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildQuestionsTab() {
    return Center(
      child: Container(
        constraints: const BoxConstraints(maxWidth: 900),
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            Align(
              alignment: Alignment.centerRight,
              child: ElevatedButton.icon(
                onPressed: _addQuestion,
                icon: const Icon(Icons.add),
                label: Text("btn_add_question".tr()),
                style: ElevatedButton.styleFrom(backgroundColor: Colors.white24),
              ),
            ),
            const SizedBox(height: 10),
            Expanded(
              child: ListView.builder(
                itemCount: _questions.length,
                itemBuilder: (context, index) {
                  final q = _questions[index];
                  return Container(
                    margin: const EdgeInsets.only(bottom: 8),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.05),
                      border: Border.all(color: Colors.white10),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: ListTile(
                      title: Text(q.text['uz'] ?? '-', style: const TextStyle(color: Colors.white)),
                      subtitle: Text(
                          "ID: ${q.id} • ${q.options.length} options",
                          style: const TextStyle(color: Colors.white54)
                      ),
                      trailing: IconButton(
                        icon: const Icon(Icons.delete, color: Colors.redAccent),
                        onPressed: () => setState(() => _questions.removeAt(index)),
                      ),
                      onTap: () => _editQuestion(index),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildJsonTab() {
    Map<String, String> titles = {};
    Map<String, String> descriptions = {};
    _titleCtrls.forEach((key, ctrl) => titles[key] = ctrl.text);
    _descCtrls.forEach((key, ctrl) => descriptions[key] = ctrl.text);

    final currentData = {
      "title": titles,
      "description": descriptions,
      "price": double.tryParse(_priceCtrl.text) ?? 0,
      "questions": _questions.map((q) => {
        "text": q.text,
        "options": q.options.map((o) => {
          "text": o.text,
          "value": o.value,
          "style": o.style
        }).toList(),
        "scale": q.scale
      }).toList(),
      "aiConfig": {
        "primaryModel": _primaryModel,
        "prompts": {
          "uz": _promptControllers['uz']?.text,
          "ru": _promptControllers['ru']?.text,
          "en": _promptControllers['en']?.text,
          "kaa": _promptControllers['kaa']?.text,
        }
      }
    };

    final jsonString = const JsonEncoder.withIndent('  ').convert(currentData);
    final jsonCtrl = TextEditingController(text: jsonString);

    return Padding(
      padding: const EdgeInsets.all(20.0),
      child: Column(
        children: [
          Text("label_copy_readonly".tr(), style: const TextStyle(color: Colors.orange)),
          const SizedBox(height: 10),
          Expanded(
            child: Container(
              padding: const EdgeInsets.all(10),
              color: Colors.black.withOpacity(0.5),
              child: TextField(
                controller: jsonCtrl,
                maxLines: null,
                readOnly: true,
                style: const TextStyle(fontFamily: 'monospace', color: Colors.greenAccent),
                decoration: const InputDecoration(border: InputBorder.none),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _langTabButton(String title, String code) {
    final bool isSelected = _selectedPromptLang == code;
    return InkWell(
      onTap: () => setState(() => _selectedPromptLang = code),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
        decoration: BoxDecoration(
          border: Border(bottom: BorderSide(
              color: isSelected ? const Color(0xFF00F0FF) : Colors.transparent,
              width: 2
          )),
        ),
        child: Text(
          title,
          style: TextStyle(
              color: isSelected ? const Color(0xFF00F0FF) : Colors.grey,
              fontWeight: FontWeight.bold
          ),
        ),
      ),
    );
  }

  Widget _buildDropdown(String label, String value, Function(String?) onChanged) {
    if (!_aiModels.contains(value)) {
      value = _aiModels.first;
    }
    return DropdownButtonFormField<String>(
      value: value,
      dropdownColor: const Color(0xFF1E1E1E),
      style: const TextStyle(color: Colors.white),
      decoration: _inputDeco(label),
      items: _aiModels.map((m) => DropdownMenuItem(value: m, child: Text(m))).toList(),
      onChanged: onChanged,
    );
  }

  Widget _buildTextField(String label, TextEditingController ctrl, {bool isNumber = false, int maxLines = 1}) {
    return TextFormField(
      controller: ctrl,
      style: const TextStyle(color: Colors.white),
      keyboardType: isNumber ? TextInputType.number : TextInputType.text,
      maxLines: maxLines,
      decoration: _inputDeco(label),
      validator: (v) {
        return null;
      },
    );
  }

  InputDecoration _inputDeco(String label) {
    return InputDecoration(
      labelText: label,
      labelStyle: const TextStyle(color: Colors.white54),
      filled: true,
      fillColor: Colors.white.withOpacity(0.05),
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(4), borderSide: BorderSide(color: Colors.white.withOpacity(0.1))),
      enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(4), borderSide: BorderSide(color: Colors.white.withOpacity(0.1))),
      focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(4), borderSide: const BorderSide(color: Color(0xFF00F0FF))),
    );
  }

  void _addQuestion() {
    final newQ = QuestionModel(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      text: {'uz': ''},
      displayType: 'vertical_buttons',
      options: [
        const OptionModel(text: {'uz': 'Ha'}, value: 'Yes'),
        const OptionModel(text: {'uz': 'Yo\'q'}, value: 'No'),
      ],
    );
    setState(() => _questions.add(newQ));
    _editQuestion(_questions.length - 1);
  }

  void _editQuestion(int index) {
    final q = _questions[index];
    final ctrl = TextEditingController(text: q.text['uz']);
    final scaleCtrl = TextEditingController(text: q.scale);

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF1E1E1E),
        title: Text("btn_edit_question".tr(), style: const TextStyle(color: Colors.white)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(controller: ctrl, style: const TextStyle(color: Colors.white), decoration: _inputDeco("label_question_text".tr())),
            const SizedBox(height: 10),
            TextField(controller: scaleCtrl, style: const TextStyle(color: Colors.white), decoration: _inputDeco("label_scale".tr())),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: Text("dialog_cancel".tr())),
          ElevatedButton(
            onPressed: () {
              setState(() {
                _questions[index] = QuestionModel(
                  id: q.id,
                  text: {'uz': ctrl.text},
                  displayType: q.displayType,
                  options: q.options,
                  scale: scaleCtrl.text,
                );
              });
              Navigator.pop(ctx);
            },
            child: Text("btn_save".tr()),
          ),
        ],
      ),
    );
  }

  Future<void> _saveTest() async {
    Map<String, String> titles = {};
    Map<String, String> descriptions = {};

    _titleCtrls.forEach((key, ctrl) => titles[key] = ctrl.text);
    _descCtrls.forEach((key, ctrl) => descriptions[key] = ctrl.text);

    if (titles['uz']!.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("error_title_uz_required".tr())));
      return;
    }

    final aiConfig = {
      'primaryApiKey': _primaryApiKeyCtrl.text,
      'primaryModel': _primaryModel,
      'backupApiKey': _backupApiKeyCtrl.text,
      'backupModel': _backupModel,
      'prompts': {
        'uz': _promptControllers['uz']?.text,
        'ru': _promptControllers['ru']?.text,
        'en': _promptControllers['en']?.text,
        'kaa': _promptControllers['kaa']?.text,
      }
    };

    setState(() => _isLoading = true);
    try {
      final newTest = TestModel(
        id: widget.testId == 'new' ? '' : widget.testId,
        title: titles,
        description: descriptions,
        durationMinutes: int.tryParse(_durationCtrl.text) ?? 0,
        price: double.tryParse(_priceCtrl.text) ?? 0.0,
        isFree: _isFree,
        tag: _tagCtrl.text,
        testType: _testType,
        productId: _productIdCtrl.text,
        order: int.tryParse(_orderCtrl.text) ?? 999,
        aiConfig: aiConfig,
      );

      await _repo.saveTest(test: newTest, questions: _questions, isNew: widget.testId == 'new');

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("msg_successful_save".tr())));
        if (context.canPop()) {
          context.pop();
        } else {
          context.go('/tests');
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("error_generic".tr())));
        setState(() => _isLoading = false);
      }
    }
  }
}