import 'package:flutter/material.dart';
import '../core/api_service.dart';
import '../core/app_theme.dart';

class AccountsScreen extends StatefulWidget {
  const AccountsScreen({super.key});

  @override
  State<AccountsScreen> createState() => _AccountsScreenState();
}

class _AccountsScreenState extends State<AccountsScreen> {
  List<dynamic> _accounts = [];
  String _search = '';
  String _roleFilter = '';
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _fetchAccounts();
  }

  Future<void> _fetchAccounts() async {
    setState(() => _loading = true);
    try {
      final res = await ApiService.get('/accounts');
      if (mounted && res['success'] == true) {
        setState(() {
          _accounts = res['accounts'] ?? [];
          _loading = false;
        });
      }
    } catch (e) {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _toggleStatus(dynamic acc) async {
    final currentStatus = acc['trangThai'];
    final isCurrentlyActive =
        currentStatus == 1 ||
        currentStatus == true ||
        currentStatus == 'active';
    final nextStatus = isCurrentlyActive ? 0 : 1;
    await ApiService.patch('/accounts/${acc['id'] ?? acc['maTK']}/status', {
      'trangThai': nextStatus,
    });
    _fetchAccounts();
  }

  Future<void> _changeRole(dynamic acc, String newRole) async {
    await ApiService.put('/accounts/${acc['id'] ?? acc['maTK']}', {
      'vaiTro': newRole,
    });
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Đã đổi quyền ${acc['hoTen']} thành ${newRole.toUpperCase()}',
          ),
        ),
      );
    }
    _fetchAccounts();
  }

  Future<void> _deleteAccount(String id) async {
    await ApiService.delete('/accounts/$id');
    _fetchAccounts();
  }

  @override
  Widget build(BuildContext context) {
    final filtered = _accounts.where((a) {
      final matchSearch =
          (a['hoTen'] ?? '').toString().toLowerCase().contains(
            _search.toLowerCase(),
          ) ||
          (a['email'] ?? '').toString().toLowerCase().contains(
            _search.toLowerCase(),
          );
      final role = (a['vaiTro'] ?? '').toString().toLowerCase();
      final matchRole = _roleFilter.isEmpty || role == _roleFilter;
      return matchSearch && matchRole;
    }).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Quản lý Tài khoản & Phân quyền',
          style: TextStyle(
            fontSize: 28,
            fontWeight: FontWeight.bold,
            color: AppTheme.textMain,
          ),
        ),
        const SizedBox(height: 4),
        const Text(
          'Phân quyền Admin/User, cấp lượt sử dụng AI và quản lý trạng thái tài khoản',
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
          child: Row(
            children: [
              Expanded(
                flex: 3,
                child: TextField(
                  onChanged: (v) => setState(() => _search = v),
                  decoration: AppTheme.inputDecoration(
                    hint: 'Tìm theo tên hoặc email...',
                    prefixIcon: const Icon(
                      Icons.search,
                      color: Color(0xFF9CA3AF),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                flex: 1,
                child: DropdownButtonFormField<String>(
                  initialValue: _roleFilter,
                  decoration: AppTheme.inputDecoration(),
                  items: const [
                    DropdownMenuItem(value: '', child: Text('Tất cả vai trò')),
                    DropdownMenuItem(value: 'admin', child: Text('Admin')),
                    DropdownMenuItem(value: 'user', child: Text('User')),
                  ],
                  onChanged: (v) => setState(() => _roleFilter = v ?? ''),
                ),
              ),
            ],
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
                        'Họ tên',
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ),
                    DataColumn(
                      label: Text(
                        'Email',
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ),
                    DataColumn(
                      label: Text(
                        'Phân quyền',
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ),
                    DataColumn(
                      label: Text(
                        'Token',
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ),
                    DataColumn(
                      label: Text(
                        'Trạng thái',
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
                  rows: filtered.map((acc) {
                    final st = acc['trangThai'];
                    final isActive = st == 1 || st == true || st == 'active';
                    final currentRole =
                        (acc['vaiTro'] ?? 'user').toString().toLowerCase() ==
                            'admin'
                        ? 'admin'
                        : 'user';
                    final accId = (acc['id'] ?? acc['maTK']).toString();

                    return DataRow(
                      cells: [
                        DataCell(
                          Text(
                            acc['hoTen'] ?? '—',
                            style: const TextStyle(fontWeight: FontWeight.w600),
                          ),
                        ),
                        DataCell(
                          Text(
                            acc['email'] ?? '—',
                            style: const TextStyle(color: AppTheme.textMuted),
                          ),
                        ),
                        DataCell(
                          DropdownButton<String>(
                            value: currentRole,
                            underline: const SizedBox(),
                            items: const [
                              DropdownMenuItem(
                                value: 'admin',
                                child: Text(
                                  'Admin',
                                  style: TextStyle(
                                    color: Color(0xFF92400E),
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                              DropdownMenuItem(
                                value: 'user',
                                child: Text('User'),
                              ),
                            ],
                            onChanged: (val) {
                              if (val != null && val != currentRole) {
                                _changeRole(acc, val);
                              }
                            },
                          ),
                        ),
                        DataCell(
                          Text('${acc['token'] ?? acc['tokenTest'] ?? 0}'),
                        ),
                        DataCell(
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: isActive
                                  ? const Color(0xFFDCFCE7)
                                  : const Color(0xFFFEE2E2),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Text(
                              isActive ? 'Hoạt động' : 'Đã khóa',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                                color: isActive
                                    ? const Color(0xFF15803D)
                                    : const Color(0xFFB91C1C),
                              ),
                            ),
                          ),
                        ),
                        DataCell(
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              IconButton(
                                tooltip: isActive
                                    ? 'Khóa tài khoản'
                                    : 'Mở khóa',
                                icon: Icon(
                                  isActive
                                      ? Icons.lock_outline
                                      : Icons.lock_open,
                                  size: 19,
                                  color: AppTheme.orange,
                                ),
                                onPressed: () => _toggleStatus(acc),
                              ),
                              IconButton(
                                tooltip: 'Xóa tài khoản',
                                icon: const Icon(
                                  Icons.delete_outline,
                                  size: 19,
                                  color: Color(0xFFDC2626),
                                ),
                                onPressed: () => _deleteAccount(accId),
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
