import 'dart:typed_data';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:prolab/admin_panel/data/repositories/admin_content_repository.dart';
import 'package:prolab/data/models/news_model.dart';
import 'package:prolab/presentation/widgets/cyber_background.dart';

class NewsEditorScreen extends StatefulWidget {
  final String newsId;
  final NewsModel? existingNews;

  const NewsEditorScreen({super.key, required this.newsId, this.existingNews});

  @override
  State<NewsEditorScreen> createState() => _NewsEditorScreenState();
}

class _NewsEditorScreenState extends State<NewsEditorScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final AdminContentRepository _repo = AdminContentRepository();

  final Map<String, TextEditingController> _titleCtrls = {
    'uz': TextEditingController(), 'ru': TextEditingController(),
    'en': TextEditingController(), 'kaa': TextEditingController()
  };
  final Map<String, TextEditingController> _contentCtrls = {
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
    if (widget.existingNews != null) {
      final n = widget.existingNews!;
      _titleCtrls.forEach((key, ctrl) => ctrl.text = n.title[key] ?? '');
      _contentCtrls.forEach((key, ctrl) => ctrl.text = n.content[key] ?? '');
      _existingImageUrl = n.imageUrl;
    }
  }

  @override
  void dispose() {
    _tabController.dispose();
    _titleCtrls.forEach((_, c) => c.dispose());
    _contentCtrls.forEach((_, c) => c.dispose());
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
    Map<String, String> titles = {};
    Map<String, String> contents = {};

    _titleCtrls.forEach((key, ctrl) => titles[key] = ctrl.text);
    _contentCtrls.forEach((key, ctrl) => contents[key] = ctrl.text);

    if (titles['uz']!.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("error_title_uz_required".tr())));
      return;
    }

    setState(() => _isLoading = true);

    try {
      final news = NewsModel(
        id: widget.newsId == 'new' ? '' : widget.newsId,
        title: titles,
        content: contents,
        imageUrl: _existingImageUrl,
        createdAt: widget.existingNews?.createdAt ?? Timestamp.now(),
      );

      await _repo.saveNews(news, _webImage);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("msg_successful_save".tr())));
        if (context.canPop()) {
          context.pop();
        } else {
          context.go('/news');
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
                        context.go('/news');
                      }
                    },
                    icon: const Icon(Icons.arrow_back, color: Colors.white),
                  ),
                  const SizedBox(width: 16),
                  Text(
                    widget.newsId == 'new' ? "btn_add".tr() : "btn_edit".tr(),
                    style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                  const Spacer(),
                  ElevatedButton.icon(
                    onPressed: _isLoading ? null : _save,
                    icon: const Icon(Icons.save),
                    label: _isLoading ? const CircularProgressIndicator(color: Colors.black) : Text("btn_add".tr()),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF00F0FF),
                      foregroundColor: Colors.black,
                      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                    ),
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
                                height: 500,
                                padding: const EdgeInsets.all(30),
                                decoration: _glassDecoration(),
                                child: TabBarView(
                                  controller: _tabController,
                                  children: ['uz', 'ru', 'en', 'kaa'].map((lang) {
                                    return Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        _buildTextField("TITLE (${lang.toUpperCase()})", _titleCtrls[lang]!),
                                        const SizedBox(height: 20),
                                        Expanded(child: _buildTextField("CONTENT (${lang.toUpperCase()})", _contentCtrls[lang]!, maxLines: 15)),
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
                            child: Column(
                              children: [
                                GestureDetector(
                                  onTap: _pickImage,
                                  child: Container(
                                    height: 300,
                                    width: double.infinity,
                                    decoration: BoxDecoration(
                                      color: Colors.white.withOpacity(0.05),
                                      border: Border.all(color: Colors.white24, style: BorderStyle.solid),
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                    child: _webImage != null
                                        ? ClipRRect(borderRadius: BorderRadius.circular(10), child: Image.memory(_webImage!, fit: BoxFit.cover))
                                        : _existingImageUrl != null
                                        ? ClipRRect(borderRadius: BorderRadius.circular(10), child: Image.network(_existingImageUrl!, fit: BoxFit.cover))
                                        : Column(
                                      mainAxisAlignment: MainAxisAlignment.center,
                                      children: [
                                        const Icon(Icons.add_photo_alternate, size: 50, color: Colors.grey),
                                        const SizedBox(height: 10),
                                        Text("btn_upload_image".tr(), style: TextStyle(color: Colors.grey[400])),
                                      ],
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        )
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
        alignLabelWithHint: true,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide.none),
        enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide(color: Colors.white.withOpacity(0.1))),
        focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: Color(0xFF00F0FF))),
      ),
    );
  }
}