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

  void _openQuestionDialog([dynamic q]) {
    final isEdit = q != null;
    final idCtrl = TextEditingController(
      text:
          q?['id'] ??
          'CH_${DateTime.now().millisecondsSinceEpoch.toString().substring(7)}',
    );
    final textCtrl = TextEditingController(text: q?['text'] ?? '');
    final sectionCtrl = TextEditingController(
      text: q?['section'] ?? 'personality',
    );
    final optionsRaw = q != null
        ? (q['options'] is String
              ? q['options']
              : jsonEncode(q['options'] ?? []))
        : '["Rất không đồng ý", "Không đồng ý", "Trung lập", "Đồng ý", "Rất đồng ý"]';
    final optionsCtrl = TextEditingController(text: optionsRaw);

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(
          isEdit
              ? 'Cập nhật câu hỏi ${q['id']}'
              : 'Thêm câu hỏi trắc nghiệm mới',
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        content: SizedBox(
          width: 520,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (!isEdit) ...[
                TextField(
                  controller: idCtrl,
                  decoration: AppTheme.inputDecoration(
                    hint: 'Mã câu hỏi (VD: PER_01, HOL_01)',
                  ),
                ),
                const SizedBox(height: 12),
              ],
              TextField(
                controller: sectionCtrl,
                decoration: AppTheme.inputDecoration(
                  hint: 'Phân mục (personality, holland, language...)',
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
            onPressed: () => Navigator.pop(ctx),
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
              final body = <String, dynamic>{
                if (!isEdit) 'id': idCtrl.text.trim(),
                'section': sectionCtrl.text.trim(),
                'text': textCtrl.text.trim(),
                'options': parsedOptions,
              };
              if (isEdit) {
                await ApiService.put('/questions/${q['id']}', body);
              } else {
                await ApiService.post('/questions', body);
              }
              if (ctx.mounted) Navigator.pop(ctx);
              _fetchQuestions();
            },
            child: Text(isEdit ? 'Lưu thay đổi' : 'Thêm câu hỏi'),
          ),
        ],
      ),
    );
  }

  Future<void> _deleteQuestion(String id) async {
    await ApiService.delete('/questions/$id');
    _fetchQuestions();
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
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Quản lý Ngân hàng câu hỏi trắc nghiệm',
                  style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                    color: AppTheme.textMain,
                  ),
                ),
                SizedBox(height: 4),
                Text(
                  'Thêm mới, tra cứu và cập nhật nội dung các bộ câu hỏi đánh giá năng lực',
                  style: TextStyle(fontSize: 14, color: AppTheme.textMuted),
                ),
              ],
            ),
            ElevatedButton.icon(
              onPressed: () => _openQuestionDialog(),
              icon: const Icon(Icons.add, size: 18),
              label: const Text(
                'Thêm câu hỏi',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.orange,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(
                  horizontal: 18,
                  vertical: 14,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
            ),
          ],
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
                            width: 460,
                            child: Text(
                              q['text'] ?? '',
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ),
                        DataCell(
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              IconButton(
                                tooltip: 'Chỉnh sửa câu hỏi',
                                icon: const Icon(
                                  Icons.edit_outlined,
                                  size: 19,
                                  color: AppTheme.orange,
                                ),
                                onPressed: () => _openQuestionDialog(q),
                              ),
                              IconButton(
                                tooltip: 'Xóa câu hỏi',
                                icon: const Icon(
                                  Icons.delete_outline,
                                  size: 19,
                                  color: Color(0xFFDC2626),
                                ),
                                onPressed: () =>
                                    _deleteQuestion(q['id'].toString()),
                              ),
                            ],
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
