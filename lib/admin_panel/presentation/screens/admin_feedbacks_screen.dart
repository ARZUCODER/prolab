import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:data_table_2/data_table_2.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';

class AdminFeedbacksScreen extends StatelessWidget {
  const AdminFeedbacksScreen({super.key});

  // --- YANGI: To'liq xabarni ko'rsatuvchi funksiya ---
  void _showFullMessageDialog(BuildContext context, String userName, String message, String date) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF1E1E1E),
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(15),
            side: const BorderSide(color: Colors.white10)
        ),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text("Xabar: $userName", style: const TextStyle(color: Colors.white, fontSize: 18)),
            const SizedBox(height: 4),
            Text(date, style: const TextStyle(color: Colors.grey, fontSize: 12)),
          ],
        ),
        content: Container(
          width: 500, // Oyna kengligi
          constraints: const BoxConstraints(maxHeight: 400), // Maksimal balandlik
          child: SingleChildScrollView(
            child: SelectableText( // Nusxa olish imkoniyati uchun
              message,
              style: const TextStyle(color: Colors.white, fontSize: 16, height: 1.5),
            ),
          ),
        ),
        actions: [
          TextButton.icon(
            onPressed: () {
              Clipboard.setData(ClipboardData(text: message));
              ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Nusxalandi!"), duration: Duration(milliseconds: 500)));
            },
            icon: const Icon(Icons.copy, size: 18),
            label: const Text("Nusxalash"),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx),
            style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF00F0FF), foregroundColor: Colors.black),
            child: const Text("Yopish"),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(24.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            "admin_feedback_menu".tr(),
            style: const TextStyle(
                color: Colors.white,
                fontSize: 32,
                fontWeight: FontWeight.bold,
                shadows: [Shadow(color: Color(0xFF00F0FF), blurRadius: 10)]
            ),
          ),
          const SizedBox(height: 20),
          Expanded(
            child: Container(
              decoration: BoxDecoration(
                color: const Color(0xFF1E1E1E),
                borderRadius: BorderRadius.circular(15),
                border: Border.all(color: Colors.white10),
              ),
              child: StreamBuilder<QuerySnapshot>(
                stream: FirebaseFirestore.instance
                    .collection('feedbacks')
                    .orderBy('createdAt', descending: true)
                    .snapshots(),
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator(color: Color(0xFF00F0FF)));
                  }
                  if (snapshot.hasError) {
                    return Center(child: Text("Xatolik: ${snapshot.error}", style: const TextStyle(color: Colors.red)));
                  }

                  final docs = snapshot.data?.docs ?? [];

                  if (docs.isEmpty) {
                    return Center(child: Text("more_data_not_found".tr(), style: const TextStyle(color: Colors.grey)));
                  }

                  return Theme(
                    data: Theme.of(context).copyWith(
                        dividerColor: Colors.white10,
                        iconTheme: const IconThemeData(color: Colors.white)
                    ),
                    child: DataTable2(
                      columnSpacing: 12,
                      horizontalMargin: 12,
                      minWidth: 900,
                      headingRowColor: WidgetStateProperty.all(Colors.black26),
                      dataRowHeight: 70,
                      columns: [
                        DataColumn2(label: Text('SANA', style: _headerStyle), fixedWidth: 120),
                        DataColumn2(label: Text('FOYDALANUVCHI', style: _headerStyle), size: ColumnSize.M),
                        DataColumn2(label: Text('ALOQA (TEL)', style: _headerStyle), fixedWidth: 180),
                        DataColumn2(label: Text('XABAR (Toliq o\'qish uchun bosing)', style: _headerStyle), size: ColumnSize.L), // Sarlavha o'zgardi
                        DataColumn2(label: Text('AMAL', style: _headerStyle), fixedWidth: 80),
                      ],
                      rows: docs.map((doc) {
                        final data = doc.data() as Map<String, dynamic>;
                        final isRead = data['isRead'] ?? false;
                        final dateObj = (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now();
                        final dateStr = DateFormat('dd.MM.yyyy\nHH:mm').format(dateObj);

                        String? contactInfo = data['contactInfo']?.toString();
                        if (contactInfo == null || contactInfo.isEmpty) contactInfo = data['contact']?.toString();
                        if (contactInfo == null || contactInfo.isEmpty) contactInfo = data['phone']?.toString();

                        final messageText = data['message'] ?? '';
                        final userName = data['userName'] ?? 'Noma\'lum';

                        return DataRow(
                          color: WidgetStateProperty.resolveWith((states) {
                            return isRead ? Colors.transparent : const Color(0xFF00F0FF).withOpacity(0.05);
                          }),
                          cells: [
                            DataCell(Text(dateStr, style: const TextStyle(color: Colors.grey, fontSize: 12))),
                            DataCell(Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(userName, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold), maxLines: 1, overflow: TextOverflow.ellipsis),
                                Text(data['userEmail'] ?? '', style: const TextStyle(color: Colors.white54, fontSize: 11), maxLines: 1, overflow: TextOverflow.ellipsis),
                              ],
                            )),
                            DataCell(_ClickableContactWidget(contactInfo: contactInfo)),

                            // --- O'ZGARTIRILGAN QISM: XABAR KATAKCHASI ---
                            DataCell(
                              InkWell(
                                onTap: () {
                                  // Bosganda to'liq oyna ochiladi
                                  _showFullMessageDialog(context, userName, messageText, dateStr);
                                },
                                borderRadius: BorderRadius.circular(4),
                                child: Container(
                                  width: double.infinity,
                                  padding: const EdgeInsets.symmetric(vertical: 8),
                                  child: Text(
                                    messageText,
                                    maxLines: 2, // Faqat 2 qator ko'rsatadi
                                    overflow: TextOverflow.ellipsis, // Sig'masa ... qo'yadi
                                    style: const TextStyle(color: Colors.white70),
                                  ),
                                ),
                              ),
                            ),
                            // ----------------------------------------------

                            DataCell(IconButton(
                              icon: Icon(isRead ? Icons.mark_email_read : Icons.mark_email_unread, color: isRead ? Colors.grey : const Color(0xFF00F0FF)),
                              onPressed: () {
                                FirebaseFirestore.instance.collection('feedbacks').doc(doc.id).update({'isRead': !isRead});
                              },
                            )),
                          ],
                        );
                      }).toList(),
                    ),
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }

  TextStyle get _headerStyle => const TextStyle(color: Colors.grey, fontWeight: FontWeight.bold, fontSize: 12);
}

class _ClickableContactWidget extends StatefulWidget {
  final String? contactInfo;
  const _ClickableContactWidget({required this.contactInfo});
  @override
  State<_ClickableContactWidget> createState() => _ClickableContactWidgetState();
}

class _ClickableContactWidgetState extends State<_ClickableContactWidget> {
  bool _isVisible = false;
  @override
  Widget build(BuildContext context) {
    final contact = widget.contactInfo;
    if (contact == null || contact.trim().isEmpty) return const Text("Kiritilmagan", style: TextStyle(color: Colors.grey, fontSize: 12, fontStyle: FontStyle.italic));
    if (_isVisible) {
      return Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          SelectableText(contact, style: const TextStyle(color: Colors.greenAccent, fontWeight: FontWeight.bold, fontSize: 13)),
          const SizedBox(width: 4),
          IconButton(
            icon: const Icon(Icons.visibility_off, size: 16, color: Colors.grey),
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(),
            onPressed: () => setState(() => _isVisible = false),
          ),
        ],
      );
    }
    return InkWell(
      onTap: () => setState(() => _isVisible = true),
      borderRadius: BorderRadius.circular(5),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(color: const Color(0xFF00F0FF).withOpacity(0.1), border: Border.all(color: const Color(0xFF00F0FF).withOpacity(0.5)), borderRadius: BorderRadius.circular(5)),
        child: const Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.visibility, size: 16, color: Color(0xFF00F0FF)),
            SizedBox(width: 8),
            Text("Ko'rish", style: TextStyle(color: Color(0xFF00F0FF), fontWeight: FontWeight.bold, fontSize: 12)),
          ],
        ),
      ),
    );
  }
}