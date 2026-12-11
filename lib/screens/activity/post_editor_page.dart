import 'package:flutter/material.dart';

import 'package:vco_network/core/state/app_state.dart';
import 'package:vco_network/core/theme/theme.dart';
import 'package:vco_network/models/activity.dart';

/// Biểu mẫu gửi cơ hội mới hoặc chỉnh sửa bài đăng đã có.
///
/// Bài của tổ chức luôn được đưa về trạng thái "Chờ duyệt" sau khi lưu để bảo
/// đảm mọi nội dung công khai đều đã qua kiểm duyệt. Quản trị viên có thể chọn
/// công khai ngay.
class PostEditorPage extends StatefulWidget {
  const PostEditorPage({super.key, this.initial});

  final Activity? initial;

  @override
  State<PostEditorPage> createState() => _PostEditorPageState();
}

class _PostEditorPageState extends State<PostEditorPage> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _title;
  late final TextEditingController _description;
  late final TextEditingController _org;
  late final TextEditingController _city;
  late final TextEditingController _date;
  late final TextEditingController _slots;
  late final TextEditingController _url;
  late final TextEditingController _skills;
  late String _category;
  bool _publishNow = false;
  bool _orgInitialized = false;

  @override
  void initState() {
    super.initState();
    final initial = widget.initial;
    _title = TextEditingController(text: initial?.title ?? '');
    _description = TextEditingController(text: initial?.description ?? '');
    _org = TextEditingController(text: initial?.org ?? '');
    _city = TextEditingController(text: initial?.city ?? 'Hà Nội');
    _date = TextEditingController(text: initial?.dateText ?? '');
    _slots = TextEditingController(text: (initial?.slots ?? 10).toString());
    _url = TextEditingController(text: initial?.registrationUrl ?? '');
    _skills = TextEditingController(text: initial?.skills.join(', ') ?? '');
    _category = initial?.category ?? kCategories[1];
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_orgInitialized || widget.initial != null) return;
    _orgInitialized = true;
    final user = AppScope.of(context).currentUser;
    if (user != null && _org.text.isEmpty) {
      _org.text = user.organization ?? user.name;
    }
  }

  @override
  void dispose() {
    _title.dispose();
    _description.dispose();
    _org.dispose();
    _city.dispose();
    _date.dispose();
    _slots.dispose();
    _url.dispose();
    _skills.dispose();
    super.dispose();
  }

  void _save() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final state = AppScope.of(context);
    final user = state.currentUser;
    if (user == null) return;
    if (!state.canPost()) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Tài khoản của bạn không có quyền đăng hoạt động.'),
        ),
      );
      return;
    }
    final isAdmin = user.role == UserRole.admin;
    final activity = Activity(
      id: widget.initial?.id ?? state.nextActivityId(),
      title: _title.text.trim(),
      category: _category,
      org: _org.text.trim(),
      city: _city.text.trim(),
      dateText: _date.text.trim(),
      slots: int.parse(_slots.text.trim()),
      description: _description.text.trim(),
      ownerId: widget.initial?.ownerId ?? user.id,
      verified:
          widget.initial?.verified ??
          state.isOrganizationVerified(_org.text.trim()),
      registrationUrl: _url.text.trim(),
      skills: _skills.text
          .split(',')
          .map((s) => s.trim())
          .where((s) => s.isNotEmpty)
          .toList(growable: false),
      createdAt: widget.initial?.createdAt ?? _formatDate(DateTime.now()),
    );
    state.saveActivity(activity, publishNow: isAdmin && _publishNow);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          (isAdmin && _publishNow) || isAdmin
              ? 'Đã lưu bài đăng.'
              : 'Đã gửi bài đăng. Vui lòng chờ quản trị viên kiểm duyệt.',
        ),
      ),
    );
    Navigator.of(context).pop(true);
  }

  static String _formatDate(DateTime date) =>
      '${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}/${date.year}';

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final user = state.currentUser;
    final wide = MediaQuery.sizeOf(context).width >= kWide;
    final isAdmin = user?.role == UserRole.admin;
    final initial = widget.initial;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.white,
        foregroundColor: kInk,
        title: Text(initial == null ? 'Đăng hoạt động' : 'Chỉnh sửa bài đăng'),
        actions: [
          TextButton.icon(
            key: const Key('post-submit'),
            onPressed: _save,
            icon: const Icon(Icons.send_outlined, size: 18),
            label: Text(isAdmin ? 'Lưu bài' : 'Gửi duyệt'),
            style: TextButton.styleFrom(foregroundColor: kInk),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: user == null
          ? const Center(child: Text('Vui lòng đăng nhập để đăng hoạt động.'))
          : SingleChildScrollView(
              padding: EdgeInsets.symmetric(
                horizontal: wide ? 32 : 16,
                vertical: 20,
              ),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 900),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (initial != null) ...[
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: kPale,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Text(
                              'Trạng thái hiện tại: ${initial.status.label}'
                              '${initial.status == PostStatus.rejected ? ' — ${initial.rejectionReason ?? ''}' : ''}',
                              style: const TextStyle(fontSize: 12, color: kInk),
                            ),
                          ),
                          const SizedBox(height: 16),
                        ],
                        const Text(
                          'Thông tin hoạt động',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                            color: kInk,
                          ),
                        ),
                        const SizedBox(height: 12),
                        TextFormField(
                          key: const Key('post-title'),
                          controller: _title,
                          decoration: const InputDecoration(
                            labelText: 'Tên hoạt động *',
                            border: OutlineInputBorder(),
                          ),
                          validator: (v) => (v ?? '').trim().length < 5
                              ? 'Tên hoạt động cần ít nhất 5 ký tự.'
                              : null,
                        ),
                        const SizedBox(height: 12),
                        TextFormField(
                          key: const Key('post-description'),
                          controller: _description,
                          minLines: 4,
                          maxLines: 8,
                          decoration: const InputDecoration(
                            labelText: 'Mô tả hoạt động *',
                            alignLabelWithHint: true,
                            border: OutlineInputBorder(),
                          ),
                          validator: (v) => (v ?? '').trim().length < 20
                              ? 'Mô tả cần ít nhất 20 ký tự.'
                              : null,
                        ),
                        const SizedBox(height: 12),
                        if (wide)
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(child: _orgField(isAdmin)),
                              const SizedBox(width: 12),
                              Expanded(child: _categoryField()),
                            ],
                          )
                        else ...[
                          _orgField(isAdmin),
                          const SizedBox(height: 12),
                          _categoryField(),
                        ],
                        const SizedBox(height: 12),
                        if (wide)
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(child: _cityField()),
                              const SizedBox(width: 12),
                              Expanded(child: _dateField()),
                              const SizedBox(width: 12),
                              Expanded(child: _slotsField()),
                            ],
                          )
                        else ...[
                          _cityField(),
                          const SizedBox(height: 12),
                          _dateField(),
                          const SizedBox(height: 12),
                          _slotsField(),
                        ],
                        const SizedBox(height: 12),
                        TextFormField(
                          key: const Key('post-url'),
                          controller: _url,
                          keyboardType: TextInputType.url,
                          decoration: const InputDecoration(
                            labelText: 'Liên kết đăng ký chính thức *',
                            hintText: 'https://forms.gle/...',
                            prefixIcon: Icon(Icons.link),
                            border: OutlineInputBorder(),
                          ),
                          validator: (v) {
                            final value = (v ?? '').trim();
                            final uri = Uri.tryParse(value);
                            if (uri == null ||
                                !uri.hasScheme ||
                                !(uri.scheme == 'http' ||
                                    uri.scheme == 'https') ||
                                uri.host.isEmpty) {
                              return 'Nhập liên kết hợp lệ bắt đầu bằng http:// hoặc https://';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 12),
                        TextFormField(
                          key: const Key('post-skills'),
                          controller: _skills,
                          decoration: const InputDecoration(
                            labelText:
                                'Kỹ năng mong muốn (phân tách bằng dấu phẩy)',
                            hintText: 'Thiết kế, Truyền thông, Ngoại ngữ',
                            prefixIcon: Icon(Icons.auto_awesome_outlined),
                            border: OutlineInputBorder(),
                          ),
                        ),
                        if (isAdmin) ...[
                          const SizedBox(height: 12),
                          SwitchListTile(
                            key: const Key('post-publish-now'),
                            value: _publishNow,
                            onChanged: (value) =>
                                setState(() => _publishNow = value),
                            contentPadding: EdgeInsets.zero,
                            title: const Text(
                              'Công khai ngay',
                              style: TextStyle(
                                fontWeight: FontWeight.w600,
                                color: kInk,
                              ),
                            ),
                            subtitle: const Text(
                              'Bỏ chọn để đưa bài vào hàng chờ kiểm duyệt.',
                              style: TextStyle(fontSize: 11, color: kMute),
                            ),
                          ),
                        ],
                        const SizedBox(height: 8),
                        Text(
                          isAdmin
                              ? 'Quản trị viên có thể công khai ngay hoặc lưu vào hàng chờ.'
                              : 'Bài đăng sẽ được kiểm duyệt trước khi xuất hiện công khai.',
                          style: const TextStyle(fontSize: 11, color: kMute),
                        ),
                        const SizedBox(height: 20),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            OutlinedButton(
                              onPressed: () => Navigator.of(context).pop(false),
                              child: const Text('Hủy'),
                            ),
                            const SizedBox(width: 12),
                            FilledButton.icon(
                              key: const Key('post-submit-bottom'),
                              onPressed: _save,
                              icon: const Icon(Icons.send_outlined, size: 18),
                              label: Text(isAdmin ? 'Lưu bài' : 'Gửi duyệt'),
                              style: FilledButton.styleFrom(
                                backgroundColor: kInk,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
    );
  }

  Widget _orgField(bool isAdmin) => TextFormField(
    key: const Key('post-org'),
    controller: _org,
    readOnly: !isAdmin,
    decoration: InputDecoration(
      labelText: 'Tổ chức *',
      prefixIcon: const Icon(Icons.apartment_outlined),
      border: const OutlineInputBorder(),
      helperText: isAdmin ? null : 'Lấy từ hồ sơ tổ chức của bạn',
    ),
    validator: (v) =>
        (v ?? '').trim().isEmpty ? 'Vui lòng nhập tên tổ chức.' : null,
  );

  Widget _categoryField() => DropdownButtonFormField<String>(
    key: const Key('post-category'),
    initialValue: _category,
    isExpanded: true,
    decoration: const InputDecoration(
      labelText: 'Lĩnh vực *',
      border: OutlineInputBorder(),
    ),
    items: [
      for (final category in kCategories.where((c) => c != 'Tất cả'))
        DropdownMenuItem(value: category, child: Text(category)),
    ],
    onChanged: (value) {
      if (value != null) setState(() => _category = value);
    },
  );

  Widget _cityField() => TextFormField(
    key: const Key('post-city'),
    controller: _city,
    decoration: const InputDecoration(
      labelText: 'Địa điểm *',
      prefixIcon: Icon(Icons.location_on_outlined),
      border: OutlineInputBorder(),
    ),
    validator: (v) =>
        (v ?? '').trim().isEmpty ? 'Vui lòng nhập địa điểm.' : null,
  );

  Widget _dateField() => TextFormField(
    key: const Key('post-date'),
    controller: _date,
    decoration: const InputDecoration(
      labelText: 'Thời gian *',
      hintText: 'Thứ bảy, 20/06',
      prefixIcon: Icon(Icons.event_outlined),
      border: OutlineInputBorder(),
    ),
    validator: (v) =>
        (v ?? '').trim().isEmpty ? 'Vui lòng nhập thời gian.' : null,
  );

  Widget _slotsField() => TextFormField(
    key: const Key('post-slots'),
    controller: _slots,
    keyboardType: TextInputType.number,
    decoration: const InputDecoration(
      labelText: 'Số người cần *',
      prefixIcon: Icon(Icons.groups_outlined),
      border: OutlineInputBorder(),
    ),
    validator: (v) {
      final slots = int.tryParse((v ?? '').trim());
      if (slots == null || slots <= 0) return 'Nhập số nguyên lớn hơn 0.';
      return null;
    },
  );
}
