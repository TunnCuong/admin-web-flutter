import 'dart:convert';
import 'package:flutter/material.dart';
import '../core/api_service.dart';
import '../core/app_theme.dart';

class QuestionsScreen extends StatefulWidget {
  const QuestionsScreen({super.key});

  @override
  State<QuestionsScreen> createState() => _QuestionsScreenState();
}

class _QuestionsScreenState extends State<QuestionsScreen> {
  List<dynamic> _questions = [];
  String _search = '';
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _fetchQuestions();
  }

  Future<void> _fetchQuestions() async {
    setState(() => _loading = true);
    try {
      final res = await ApiService.get('/questions');
      if (mounted && res['success'] == true) {
        setState(() {
          _questions = res['questions'] ?? [];
          _loading = false;
        });
      }
    } catch (e) {
      if (mounted) setState(() => _loading = false);
    }
  }

  void _openEditDialog(dynamic q) {
    final textCtrl = TextEditingController(text: q['text'] ?? '');
    final sectionCtrl = TextEditingController(
      text: q['section'] ?? 'personality',
    );
    final optionsRaw = q['options'] is String
        ? q['options']
        : jsonEncode(q['options'] ?? []);
    final optionsCtrl = TextEditingController(text: optionsRaw);

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(
          'Cập nhật câu hỏi ${q['id']}',
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        content: SizedBox(
          width: 520,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: sectionCtrl,
                decoration: AppTheme.inputDecoration(
                  hint: 'Phân mục (personality, holland...)',
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: textCtrl,
                maxLines: 3,
                decoration: AppTheme.inputDecoration(hint: 'Nội dung câu hỏi'),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: optionsCtrl,
                maxLines: 4,
                decoration: AppTheme.inputDecoration(
                  hint: 'Danh sách lựa chọn (JSON)',
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Hủy'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.orange,
              foregroundColor: Colors.white,
            ),
            onPressed: () async {
              dynamic parsedOptions;
              try {
                parsedOptions = jsonDecode(optionsCtrl.text);
              } catch (_) {
                parsedOptions = optionsCtrl.text;
              }
              await ApiService.put('/questions/${q['id']}', {
                'section': sectionCtrl.text,
                'text': textCtrl.text,
                'options': parsedOptions,
              });
              if (mounted) Navigator.pop(context);
              _fetchQuestions();
            },
            child: const Text('Lưu thay đổi'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final filtered = _questions.where((q) {
      final t = (q['text'] ?? '').toString().toLowerCase();
      final id = (q['id'] ?? '').toString().toLowerCase();
      return t.contains(_search.toLowerCase()) ||
          id.contains(_search.toLowerCase());
    }).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Quản lý Ngân hàng câu hỏi trắc nghiệm',
          style: TextStyle(
            fontSize: 28,
            fontWeight: FontWeight.bold,
            color: AppTheme.textMain,
          ),
        ),
        const SizedBox(height: 4),
        const Text(
          'Tra cứu và cập nhật nội dung các bộ câu hỏi đánh giá năng lực',
          style: TextStyle(fontSize: 14, color: AppTheme.textMuted),
        ),
        const SizedBox(height: 20),
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: AppTheme.borderColor),
          ),
          child: TextField(
            onChanged: (v) => setState(() => _search = v),
            decoration: AppTheme.inputDecoration(
              hint: 'Tìm theo mã câu hỏi hoặc nội dung...',
              prefixIcon: const Icon(Icons.search, color: Color(0xFF9CA3AF)),
            ),
          ),
        ),
        const SizedBox(height: 20),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: AppTheme.borderColor),
          ),
          child: _loading
              ? const Center(
                  child: Padding(
                    padding: EdgeInsets.all(30),
                    child: CircularProgressIndicator(color: AppTheme.orange),
                  ),
                )
              : DataTable(
                  headingRowColor: WidgetStateProperty.all(
                    const Color(0xFFF9FAFB),
                  ),
                  columns: const [
                    DataColumn(
                      label: Text(
                        'Mã CH',
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ),
                    DataColumn(
                      label: Text(
                        'Phân mục',
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ),
                    DataColumn(
                      label: Text(
                        'Nội dung câu hỏi',
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ),
                    DataColumn(
                      label: Text(
                        'Thao tác',
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ),
                  ],
                  rows: filtered.map((q) {
                    return DataRow(
                      cells: [
                        DataCell(
                          Text(
                            q['id'] ?? '',
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              color: AppTheme.textMuted,
                            ),
                          ),
                        ),
                        DataCell(
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: AppTheme.orangeLight,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Text(
                              q['section'] ?? '—',
                              style: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                                color: AppTheme.textBrown,
                              ),
                            ),
                          ),
                        ),
                        DataCell(
                          SizedBox(
                            width: 480,
                            child: Text(
                              q['text'] ?? '',
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ),
                        DataCell(
                          IconButton(
                            tooltip: 'Chỉnh sửa câu hỏi',
                            icon: const Icon(
                              Icons.edit_outlined,
                              size: 19,
                              color: AppTheme.orange,
                            ),
                            onPressed: () => _openEditDialog(q),
                          ),
                        ),
                      ],
                    );
                  }).toList(),
                ),
        ),
      ],
    );
  }
}
