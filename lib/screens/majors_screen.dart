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
    final idCtrl = TextEditingController(
      text:
          major?['id'] ??
          'NG_${DateTime.now().millisecondsSinceEpoch.toString().substring(7)}',
    );
    final nameCtrl = TextEditingController(text: major?['name'] ?? '');
    final catCtrl = TextEditingController(text: major?['category'] ?? '');
    final descCtrl = TextEditingController(text: major?['description'] ?? '');

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(
          isEdit ? 'Cập nhật ngành đào tạo' : 'Thêm ngành đào tạo mới',
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        content: SizedBox(
          width: 480,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (!isEdit) ...[
                TextField(
                  controller: idCtrl,
                  decoration: AppTheme.inputDecoration(
                    hint: 'Mã ngành (VD: 7480103)',
                  ),
                ),
                const SizedBox(height: 12),
              ],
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
                  hint: 'Nhóm ngành (VD: Công nghệ)',
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: descCtrl,
                maxLines: 3,
                decoration: AppTheme.inputDecoration(
                  hint: 'Mô tả chi tiết ngành học',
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
              final body = <String, dynamic>{
                if (!isEdit) 'id': idCtrl.text.trim(),
                'name': nameCtrl.text.trim(),
                'category': catCtrl.text.trim(),
                'description': descCtrl.text.trim(),
              };
              if (isEdit) {
                await ApiService.put('/majors/${major['id']}', body);
              } else {
                await ApiService.post('/majors', body);
              }
              if (ctx.mounted) Navigator.pop(ctx);
              _fetchMajors();
            },
            child: Text(isEdit ? 'Cập nhật' : 'Thêm mới'),
          ),
        ],
      ),
    );
  }

  void _openProfileDialog(dynamic major) {
    final profile = major['Profile'] ?? {};
    final careersCtrl = TextEditingController(
      text: (profile['careerPaths'] as List?)?.join(', ') ?? '',
    );
    final skillsCtrl = TextEditingController(
      text: (profile['skillsRequired'] as List?)?.join(', ') ?? '',
    );
    final subjectsCtrl = TextEditingController(
      text: (profile['subjectRequirements'] as List?)?.join(', ') ?? '',
    );

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(
          'Dữ liệu nghề nghiệp: ${major['name']}',
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        content: SizedBox(
          width: 520,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: careersCtrl,
                maxLines: 2,
                decoration: AppTheme.inputDecoration(
                  hint: 'Vị trí nghề nghiệp (cách nhau bằng dấu phẩy)',
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: skillsCtrl,
                maxLines: 2,
                decoration: AppTheme.inputDecoration(
                  hint: 'Kỹ năng cần thiết (cách nhau bằng dấu phẩy)',
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: subjectsCtrl,
                decoration: AppTheme.inputDecoration(
                  hint: 'Tổ hợp môn xét tuyển (VD: A00, A01, D01)',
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
              List<String> splitList(String raw) => raw
                  .split(',')
                  .map((e) => e.trim())
                  .where((e) => e.isNotEmpty)
                  .toList();
              await ApiService.put('/majors/${major['id']}/profile', {
                'careerPaths': splitList(careersCtrl.text),
                'skillsRequired': splitList(skillsCtrl.text),
                'subjectRequirements': splitList(subjectsCtrl.text),
              });
              if (ctx.mounted) Navigator.pop(ctx);
              if (mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text(
                      'Đã cập nhật hồ sơ nghề nghiệp & kỹ năng cho ngành!',
                    ),
                  ),
                );
              }
              _fetchMajors();
            },
            child: const Text('Lưu hồ sơ nghề nghiệp'),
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
                  'Quản lý danh mục ngành đào tạo, vị trí nghề nghiệp và yêu cầu kỹ năng',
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
              hint: 'Tìm kiếm theo tên ngành hoặc nhóm ngành...',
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
                        'Nhóm ngành',
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ),
                    DataColumn(
                      label: Text(
                        'Nghề nghiệp liên quan',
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
                    final careersList =
                        (m['Profile']?['careerPaths'] as List?) ?? [];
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
                            width: 300,
                            child: Text(
                              careersList.isNotEmpty
                                  ? careersList.join(', ')
                                  : (m['description'] ?? 'Chưa cập nhật'),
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
                                tooltip:
                                    'Cập nhật vị trí nghề nghiệp & kỹ năng',
                                icon: const Icon(
                                  Icons.work_outline,
                                  size: 19,
                                  color: Color(0xFF16A34A),
                                ),
                                onPressed: () => _openProfileDialog(m),
                              ),
                              IconButton(
                                tooltip: 'Sửa thông tin ngành',
                                icon: const Icon(
                                  Icons.edit_outlined,
                                  size: 19,
                                  color: AppTheme.orange,
                                ),
                                onPressed: () => _openMajorDialog(m),
                              ),
                              IconButton(
                                tooltip: 'Xóa ngành',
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
