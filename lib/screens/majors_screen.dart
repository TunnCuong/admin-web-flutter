import 'package:flutter/material.dart';
import '../core/api_service.dart';
import '../core/app_theme.dart';

class MajorsScreen extends StatefulWidget {
  const MajorsScreen({super.key});

  @override
  State<MajorsScreen> createState() => _MajorsScreenState();
}

class _MajorsScreenState extends State<MajorsScreen> {
  List<dynamic> _majors = [];
  String _search = '';
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _fetchMajors();
  }

  Future<void> _fetchMajors() async {
    setState(() => _loading = true);
    try {
      final res = await ApiService.get('/majors');
      if (mounted && res['success'] == true) {
        setState(() {
          _majors = res['majors'] ?? [];
          _loading = false;
        });
      }
    } catch (e) {
      if (mounted) setState(() => _loading = false);
    }
  }

  void _openMajorDialog([dynamic major]) {
    final isEdit = major != null;
    final nameCtrl = TextEditingController(text: major?['name'] ?? '');
    final catCtrl = TextEditingController(text: major?['category'] ?? '');
    final descCtrl = TextEditingController(text: major?['description'] ?? '');

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(
          isEdit ? 'Cập nhật ngành đào tạo' : 'Thêm ngành đào tạo mới',
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        content: SizedBox(
          width: 480,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nameCtrl,
                decoration: AppTheme.inputDecoration(
                  hint: 'Tên ngành (VD: Kỹ thuật phần mềm)',
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: catCtrl,
                decoration: AppTheme.inputDecoration(
                  hint: 'Khối ngành (VD: Công nghệ)',
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: descCtrl,
                maxLines: 3,
                decoration: AppTheme.inputDecoration(
                  hint: 'Mô tả chi tiết ngành nghề',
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
              final body = {
                'tenNganh': nameCtrl.text.trim(),
                'truong': catCtrl.text.trim(),
                'link': descCtrl.text.trim(),
              };
              if (isEdit) {
                await ApiService.put('/majors/${major['id']}', body);
              } else {
                await ApiService.post('/majors', body);
              }
              if (mounted) Navigator.pop(context);
              _fetchMajors();
            },
            child: Text(isEdit ? 'Cập nhật' : 'Thêm mới'),
          ),
        ],
      ),
    );
  }

  Future<void> _deleteMajor(String id) async {
    await ApiService.delete('/majors/$id');
    _fetchMajors();
  }

  @override
  Widget build(BuildContext context) {
    final filtered = _majors.where((m) {
      final n = (m['name'] ?? '').toString().toLowerCase();
      final c = (m['category'] ?? '').toString().toLowerCase();
      return n.contains(_search.toLowerCase()) ||
          c.contains(_search.toLowerCase());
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
                  'Kho dữ liệu Ngành nghề',
                  style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                    color: AppTheme.textMain,
                  ),
                ),
                SizedBox(height: 4),
                Text(
                  'Quản lý danh mục ngành đào tạo và mô tả định hướng nghề nghiệp',
                  style: TextStyle(fontSize: 14, color: AppTheme.textMuted),
                ),
              ],
            ),
            ElevatedButton.icon(
              onPressed: () => _openMajorDialog(),
              icon: const Icon(Icons.add, size: 18),
              label: const Text(
                'Thêm ngành mới',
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
              hint: 'Tìm kiếm theo tên ngành hoặc khối ngành...',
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
                        'Mã ngành',
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ),
                    DataColumn(
                      label: Text(
                        'Tên ngành',
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ),
                    DataColumn(
                      label: Text(
                        'Khối ngành',
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ),
                    DataColumn(
                      label: Text(
                        'Mô tả',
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
                  rows: filtered.map((m) {
                    return DataRow(
                      cells: [
                        DataCell(
                          Text(
                            m['id'] ?? '',
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              color: AppTheme.textMuted,
                            ),
                          ),
                        ),
                        DataCell(
                          Text(
                            m['name'] ?? '',
                            style: const TextStyle(fontWeight: FontWeight.w600),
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
                              m['category'] ?? '—',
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
                            width: 340,
                            child: Text(
                              m['description'] ?? '—',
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
                                icon: const Icon(
                                  Icons.edit_outlined,
                                  size: 19,
                                  color: AppTheme.orange,
                                ),
                                onPressed: () => _openMajorDialog(m),
                              ),
                              IconButton(
                                icon: const Icon(
                                  Icons.delete_outline,
                                  size: 19,
                                  color: Color(0xFFDC2626),
                                ),
                                onPressed: () =>
                                    _deleteMajor(m['id'].toString()),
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
