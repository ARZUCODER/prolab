import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'dart:convert';

class JsonImportDialog extends StatefulWidget {
  final String title;
  final Function(List<dynamic>) onImport;

  const JsonImportDialog({super.key, required this.title, required this.onImport});

  @override
  State<JsonImportDialog> createState() => _JsonImportDialogState();
}

class _JsonImportDialogState extends State<JsonImportDialog> {
  final _controller = TextEditingController();
  String? _error;

  void _processJson() {
    setState(() => _error = null);
    try {
      String jsonString = _controller.text.trim();
      if (jsonString.isEmpty) return;

      if (jsonString.startsWith('{') && jsonString.endsWith('}')) {
        jsonString = "[$jsonString]";
      }

      final data = jsonDecode(jsonString);

      if (data is List) {
        widget.onImport(data);
        Navigator.pop(context);
      } else {
        setState(() => _error = "admin_import_error".tr());
      }
    } catch (e) {
      setState(() => _error = "${'admin_import_error'.tr()} $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: const Color(0xFF1E1E1E),
      title: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(widget.title, style: const TextStyle(color: Colors.white)),
          const Icon(Icons.code, color: Colors.blue),
        ],
      ),
      content: SizedBox(
        width: 600,
        height: 400,
        child: Column(
          children: [
            Expanded(
              child: TextField(
                controller: _controller,
                maxLines: null,
                expands: true,
                style: const TextStyle(color: Colors.white, fontFamily: 'monospace', fontSize: 12),
                decoration: InputDecoration(
                  hintText: "admin_json_hint".tr(),
                  hintStyle: TextStyle(color: Colors.grey[600]),
                  filled: true,
                  fillColor: Colors.black26,
                  border: const OutlineInputBorder(),
                ),
              ),
            ),
            if (_error != null)
              Padding(
                padding: const EdgeInsets.only(top: 8.0),
                child: Text(_error!, style: const TextStyle(color: Colors.red)),
              ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text("dialog_cancel".tr()),
        ),
        ElevatedButton(
          onPressed: _processJson,
          style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF00F0FF), foregroundColor: Colors.black),
          child: Text("admin_import_btn".tr()),
        ),
      ],
    );
  }
}