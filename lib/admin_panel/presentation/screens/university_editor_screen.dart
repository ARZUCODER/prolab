import 'dart:typed_data';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:prolab/admin_panel/data/repositories/admin_content_repository.dart';
import 'package:prolab/features/more/data/models/university_model.dart';
import 'package:prolab/presentation/widgets/cyber_background.dart';

class UniversityEditorScreen extends StatefulWidget {
  final String uniId;
  final UniversityModel? existingUni;

  const UniversityEditorScreen({super.key, required this.uniId, this.existingUni});

  @override
  State<UniversityEditorScreen> createState() => _UniversityEditorScreenState();
}

class _UniversityEditorScreenState extends State<UniversityEditorScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final AdminContentRepository _repo = AdminContentRepository();

  final Map<String, TextEditingController> _nameCtrls = {
    'uz': TextEditingController(), 'ru': TextEditingController(),
    'en': TextEditingController(), 'kaa': TextEditingController()
  };
  final Map<String, TextEditingController> _descCtrls = {
    'uz': TextEditingController(), 'ru': TextEditingController(),
    'en': TextEditingController(), 'kaa': TextEditingController()
  };
  final Map<String, TextEditingController> _cityCtrls = {
    'uz': TextEditingController(), 'ru': TextEditingController(),
    'en': TextEditingController(), 'kaa': TextEditingController()
  };

  Uint8List? _webImage;
  String? _existingImageUrl;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
    if (widget.existingUni != null) {
      final u = widget.existingUni!;
      _nameCtrls.forEach((key, ctrl) => ctrl.text = u.name[key] ?? '');
      _descCtrls.forEach((key, ctrl) => ctrl.text = u.description[key] ?? '');
      _cityCtrls.forEach((key, ctrl) => ctrl.text = u.city[key] ?? '');
      _existingImageUrl = u.imageUrl;
    }
  }

  @override
  void dispose() {
    _tabController.dispose();
    _nameCtrls.forEach((_, c) => c.dispose());
    _descCtrls.forEach((_, c) => c.dispose());
    _cityCtrls.forEach((_, c) => c.dispose());
    super.dispose();
  }

  Future<void> _pickImage() async {
    final ImagePicker picker = ImagePicker();
    final XFile? image = await picker.pickImage(source: ImageSource.gallery);
    if (image != null) {
      final bytes = await image.readAsBytes();
      setState(() => _webImage = bytes);
    }
  }

  Future<void> _save() async {
    Map<String, String> names = {};
    Map<String, String> descriptions = {};
    Map<String, String> cities = {};

    _nameCtrls.forEach((key, ctrl) => names[key] = ctrl.text);
    _descCtrls.forEach((key, ctrl) => descriptions[key] = ctrl.text);
    _cityCtrls.forEach((key, ctrl) => cities[key] = ctrl.text);

    if (names['uz']!.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("error_title_uz_required".tr())));
      return;
    }

    setState(() => _isLoading = true);

    try {
      final uni = UniversityModel(
        id: widget.uniId == 'new' ? '' : widget.uniId,
        name: names,
        description: descriptions,
        city: cities,
        imageUrl: _existingImageUrl,
      );

      await _repo.saveUniversity(uni, _webImage);

      if (mounted) {
        if (context.canPop()) {
          context.pop();
        } else {
          context.go('/universities');
        }
      }
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("error_generic".tr())));
    } finally {
      if (mounted) setState(() => _isLoading = false);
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
                        context.go('/universities');
                      }
                    },
                    icon: const Icon(Icons.arrow_back, color: Colors.white),
                  ),
                  const SizedBox(width: 16),
                  Text(
                    widget.uniId == 'new' ? "btn_add".tr() : "btn_edit".tr(),
                    style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                  const Spacer(),
                  ElevatedButton.icon(
                    onPressed: _isLoading ? null : _save,
                    icon: const Icon(Icons.save),
                    label: _isLoading ? const CircularProgressIndicator(color: Colors.black) : Text("btn_save".tr()),
                    style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF00F0FF), foregroundColor: Colors.black),
                  ),
                ],
              ),
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(40),
                child: Center(
                  child: Container(
                    constraints: const BoxConstraints(maxWidth: 1000),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          flex: 3,
                          child: Column(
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
                                  controller: _tabController,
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
                              Container(
                                padding: const EdgeInsets.all(30),
                                height: 450,
                                decoration: _glassDecoration(),
                                child: TabBarView(
                                  controller: _tabController,
                                  children: ['uz', 'ru', 'en', 'kaa'].map((lang) {
                                    return Column(
                                      children: [
                                        _buildTextField("NAME (${lang.toUpperCase()})", _nameCtrls[lang]!),
                                        const SizedBox(height: 20),
                                        _buildTextField("label_city".tr(), _cityCtrls[lang]!),
                                        const SizedBox(height: 20),
                                        Expanded(child: _buildTextField("label_description".tr(), _descCtrls[lang]!, maxLines: 10)),
                                      ],
                                    );
                                  }).toList(),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 30),
                        Expanded(
                          flex: 2,
                          child: Container(
                            padding: const EdgeInsets.all(20),
                            decoration: _glassDecoration(),
                            child: GestureDetector(
                              onTap: _pickImage,
                              child: Container(
                                height: 300,
                                decoration: BoxDecoration(
                                  color: Colors.white.withOpacity(0.05),
                                  border: Border.all(color: Colors.white24),
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: _webImage != null
                                    ? ClipRRect(borderRadius: BorderRadius.circular(10), child: Image.memory(_webImage!, fit: BoxFit.cover))
                                    : _existingImageUrl != null
                                    ? ClipRRect(borderRadius: BorderRadius.circular(10), child: Image.network(_existingImageUrl!, fit: BoxFit.cover))
                                    : Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [const Icon(Icons.school_outlined, size: 50, color: Colors.grey), Text("btn_upload_image".tr(), style: const TextStyle(color: Colors.grey))],
                                ),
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
          ],
        ),
      ),
    );
  }

  BoxDecoration _glassDecoration() {
    return BoxDecoration(
      color: Colors.black.withOpacity(0.4),
      borderRadius: BorderRadius.circular(20),
      border: Border.all(color: Colors.white10),
    );
  }

  Widget _buildTextField(String label, TextEditingController ctrl, {int maxLines = 1}) {
    return TextFormField(
      controller: ctrl,
      style: const TextStyle(color: Colors.white),
      maxLines: maxLines,
      decoration: InputDecoration(
        labelText: label,
        labelStyle: const TextStyle(color: Colors.white54),
        filled: true,
        fillColor: Colors.white.withOpacity(0.05),
        enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide(color: Colors.white.withOpacity(0.1))),
        focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: Color(0xFF00F0FF))),
      ),
    );
  }
}