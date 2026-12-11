import 'package:flutter/material.dart';

import 'package:vco_network/core/state/app_state.dart';
import 'package:vco_network/core/theme/theme.dart';
import 'package:vco_network/core/utils/content_filter.dart';
import 'package:vco_network/models/activity.dart';
import 'package:vco_network/models/organization.dart';
import 'package:vco_network/screens/organization/organization_form_page.dart';

/// Biểu mẫu gửi cơ hội mới hoặc chỉnh sửa bài đăng đã có.
///
/// Bài của tổ chức luôn được đưa về trạng thái "Chờ duyệt" sau khi lưu để bảo
/// đảm mọi nội dung công khai đều đã qua kiểm duyệt. Quản trị viên có thể chọn
/// tổ chức và chọn công khai ngay.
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
  late final TextEditingController _registeredCount;
  late final TextEditingController _url;
  late final TextEditingController _imageUrl;
  late final TextEditingController _skills;

  late DateTime _startTime;
  late DateTime _endTime;
  late String _category;
  String? _selectedOrgId;
  bool _publishNow = false;
  bool _submitting = false;
  bool _initialized = false;
  String? _timeError;

  @override
  void initState() {
    super.initState();
    final initial = widget.initial;
    final defaultDay = DateTime.now().add(const Duration(days: 1));
    _startTime =
        initial?.startTime ??
        DateTime(defaultDay.year, defaultDay.month, defaultDay.day, 8, 0);
    _endTime =
        initial?.endTime ??
        DateTime(defaultDay.year, defaultDay.month, defaultDay.day, 11, 30);

    _title = TextEditingController(text: initial?.title ?? '');
    _description = TextEditingController(text: initial?.description ?? '');
    _org = TextEditingController(text: initial?.org ?? '');
    _city = TextEditingController(text: initial?.city ?? 'Hà Nội');
    _date = TextEditingController(
      text: initial?.dateText.isNotEmpty == true
          ? initial!.dateText
          : formatVietnameseDateRange(_startTime, _endTime),
    );
    _slots = TextEditingController(text: (initial?.slots ?? 10).toString());
    _registeredCount = TextEditingController(
      text: (initial?.registeredCount ?? 0).toString(),
    );
    _url = TextEditingController(text: initial?.registrationUrl ?? '');
    _imageUrl = TextEditingController(text: initial?.imageUrl ?? '');
    _skills = TextEditingController(text: initial?.skills.join(', ') ?? '');
    _category = initial?.category ?? kCategories[1];
    _selectedOrgId = initial?.organizationId.isNotEmpty == true
        ? initial!.organizationId
        : null;
    if (initial != null && initial.status == PostStatus.published) {
      _publishNow = true;
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_initialized) return;
    _initialized = true;
    final state = AppScope.of(context);
    final user = state.currentUser;
    final categories = _availableCategories(state);
    if (!categories.contains(_category) && categories.isNotEmpty) {
      _category = categories.first;
    }

    if (user?.role == UserRole.admin) {
      if (_selectedOrgId == null && state.organizationList.isNotEmpty) {
        _selectedOrgId = state.organizationList.first.id;
        _org.text = state.organizationList.first.name;
      }
    } else {
      final myOrg = state.myOrganization;
      if (myOrg != null) {
        _selectedOrgId = myOrg.id;
        if (_org.text.isEmpty) _org.text = myOrg.name;
      } else if (user != null && _org.text.isEmpty) {
        _org.text = user.organization ?? user.name;
      }
    }
  }

  List<String> _availableCategories(AppState state) {
    final list = state.categories.where((c) => c != 'Tất cả').toList();
    if (list.isEmpty) {
      return kCategories.where((c) => c != 'Tất cả').toList();
    }
    return list;
  }

  @override
  void dispose() {
    _title.dispose();
    _description.dispose();
    _org.dispose();
    _city.dispose();
    _date.dispose();
    _slots.dispose();
    _registeredCount.dispose();
    _url.dispose();
    _imageUrl.dispose();
    _skills.dispose();
    super.dispose();
  }

  Future<void> _pickDateTime({required bool isStart}) async {
    final current = isStart ? _startTime : _endTime;
    final pickedDate = await showDatePicker(
      context: context,
      initialDate: current,
      firstDate: DateTime(2024),
      lastDate: DateTime(2035),
    );
    if (pickedDate == null || !mounted) return;

    final pickedTime = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(current),
    );
    if (pickedTime == null || !mounted) return;

    final combined = DateTime(
      pickedDate.year,
      pickedDate.month,
      pickedDate.day,
      pickedTime.hour,
      pickedTime.minute,
    );

    setState(() {
      if (isStart) {
        _startTime = combined;
        if (!_endTime.isAfter(_startTime)) {
          _endTime = _startTime.add(const Duration(hours: 3));
        }
      } else {
        _endTime = combined;
      }
      _timeError = _endTime.isAfter(_startTime)
          ? null
          : 'Thời gian kết thúc phải sau thời gian bắt đầu.';
      _date.text = formatVietnameseDateRange(_startTime, _endTime);
    });
  }

  Future<void> _save() async {
    if (_submitting) return;
    if (!_endTime.isAfter(_startTime)) {
      setState(
        () => _timeError = 'Thời gian kết thúc phải sau thời gian bắt đầu.',
      );
      return;
    }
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
    String orgId = _selectedOrgId ?? '';
    String orgName = _org.text.trim();

    if (isAdmin) {
      Organization? selected;
      for (final o in state.organizationList) {
        if (o.id == _selectedOrgId) {
          selected = o;
          break;
        }
      }
      if (selected != null) {
        orgId = selected.id;
        orgName = selected.name;
      } else if (state.isSupabaseMode) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Vui lòng chọn một tổ chức trước khi lưu bài.'),
          ),
        );
        return;
      }
    } else {
      final myOrg = state.myOrganization;
      if (myOrg == null && state.isSupabaseMode) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Bạn cần tạo Hồ sơ tổ chức trước khi đăng hoạt động.',
            ),
          ),
        );
        return;
      }
      if (myOrg != null) {
        orgId = myOrg.id;
        orgName = myOrg.name;
      }
    }

    setState(() => _submitting = true);
    final error = await state.submitActivityAsync(
      existing: widget.initial,
      organizationId: orgId,
      organizationName: orgName,
      title: _title.text.trim(),
      description: _description.text.trim(),
      location: _city.text.trim(),
      startTime: _startTime,
      endTime: _endTime,
      dateText: _date.text.trim().isNotEmpty
          ? _date.text.trim()
          : formatVietnameseDateRange(_startTime, _endTime),
      category: _category,
      registrationUrl: _url.text.trim(),
      slots: int.parse(_slots.text.trim()),
      registeredCount: int.tryParse(_registeredCount.text.trim()) ?? 0,
      skills: _skills.text
          .split(',')
          .map((s) => s.trim())
          .where((s) => s.isNotEmpty)
          .toList(growable: false),
      imageUrl: _imageUrl.text.trim(),
      publishNow: isAdmin && _publishNow,
    );

    if (!mounted) return;
    setState(() => _submitting = false);

    if (error != null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(error)));
      return;
    }

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          isAdmin
              ? 'Đã lưu bài đăng.'
              : 'Đã gửi hoạt động, đang chờ Admin kiểm duyệt.',
        ),
      ),
    );
    Navigator.of(context).pop(true);
  }

  /// Sinh chuỗi thời gian dễ đọc kiểu tiếng Việt, VD:
  /// "Chủ Nhật, 20/12/2026 (08:00 - 11:30)" hoặc "18/12 - 30/12/2026".
  static String formatVietnameseDateRange(DateTime start, DateTime end) {
    String two(int n) => n.toString().padLeft(2, '0');
    const weekdays = {
      DateTime.monday: 'Thứ Hai',
      DateTime.tuesday: 'Thứ Ba',
      DateTime.wednesday: 'Thứ Tư',
      DateTime.thursday: 'Thứ Năm',
      DateTime.friday: 'Thứ Sáu',
      DateTime.saturday: 'Thứ Bảy',
      DateTime.sunday: 'Chủ Nhật',
    };
    final sameDay =
        start.year == end.year &&
        start.month == end.month &&
        start.day == end.day;
    final startTimeStr = '${two(start.hour)}:${two(start.minute)}';
    final endTimeStr = '${two(end.hour)}:${two(end.minute)}';
    if (sameDay) {
      final wd = weekdays[start.weekday] ?? '';
      return '$wd, ${two(start.day)}/${two(start.month)}/${start.year} ($startTimeStr - $endTimeStr)';
    }
    return '${two(start.day)}/${two(start.month)} - ${two(end.day)}/${two(end.month)}/${end.year} ($startTimeStr - $endTimeStr)';
  }

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final user = state.currentUser;
    final wide = MediaQuery.sizeOf(context).width >= kWide;
    final isAdmin = user?.role == UserRole.admin;
    final initial = widget.initial;
    final needsOrgProfile =
        user != null &&
        user.role == UserRole.organization &&
        state.myOrganization == null;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.white,
        foregroundColor: kInk,
        title: Text(initial == null ? 'Đăng hoạt động' : 'Chỉnh sửa bài đăng'),
        actions: [
          if (!needsOrgProfile)
            TextButton.icon(
              key: const Key('post-submit'),
              onPressed: _submitting ? null : _save,
              icon: _submitting
                  ? const SizedBox(
                      width: 14,
                      height: 14,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.send_outlined, size: 18),
              label: Text(isAdmin ? 'Lưu bài' : 'Gửi duyệt'),
              style: TextButton.styleFrom(foregroundColor: kInk),
            ),
          const SizedBox(width: 8),
        ],
      ),
      body: user == null
          ? const Center(child: Text('Vui lòng đăng nhập để đăng hoạt động.'))
          : needsOrgProfile
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 480),
                  child: Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: kPale,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: kLine),
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.add_business_outlined,
                          size: 44,
                          color: kInk,
                        ),
                        const SizedBox(height: 12),
                        const Text(
                          'Chưa có Hồ sơ tổ chức',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                            color: kInk,
                          ),
                        ),
                        const SizedBox(height: 8),
                        const Text(
                          'Tài khoản đại diện tổ chức cần tạo Hồ sơ tổ chức trước khi gửi hoạt động tình nguyện mới.',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 13,
                            color: kMute,
                            height: 1.5,
                          ),
                        ),
                        const SizedBox(height: 16),
                        FilledButton.icon(
                          key: const Key('post-create-org'),
                          onPressed: () async {
                            final created = await Navigator.of(context)
                                .push<bool>(
                                  MaterialPageRoute(
                                    builder: (_) =>
                                        const OrganizationFormPage(),
                                  ),
                                );
                            if (created == true && mounted) {
                              final myOrg = state.myOrganization;
                              setState(() {
                                if (myOrg != null) {
                                  _selectedOrgId = myOrg.id;
                                  _org.text = myOrg.name;
                                }
                              });
                            }
                          },
                          icon: const Icon(Icons.add_business_outlined),
                          label: const Text('Tạo hồ sơ tổ chức ngay'),
                          style: FilledButton.styleFrom(backgroundColor: kInk),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            )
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
                    autovalidateMode: AutovalidateMode.onUserInteraction,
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
                              'Trạng thái hiện tại: ${initial.effectiveStatus.label}'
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
                            errorMaxLines: 2,
                            errorStyle: TextStyle(
                              color: Color(0xFFB71C1C),
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          validator: (v) {
                            if ((v ?? '').trim().length < 5) {
                              return 'Tên hoạt động cần ít nhất 5 ký tự.';
                            }
                            return ContentFilter.validate(
                              v,
                              fieldLabel: 'Tên hoạt động',
                            );
                          },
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
                            errorMaxLines: 2,
                            errorStyle: TextStyle(
                              color: Color(0xFFB71C1C),
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          validator: (v) {
                            if ((v ?? '').trim().length < 20) {
                              return 'Mô tả cần ít nhất 20 ký tự.';
                            }
                            return ContentFilter.validate(
                              v,
                              fieldLabel: 'Mô tả hoạt động',
                            );
                          },
                        ),
                        const SizedBox(height: 12),
                        if (wide)
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(child: _orgField(state, isAdmin)),
                              const SizedBox(width: 12),
                              Expanded(child: _categoryField(state)),
                            ],
                          )
                        else ...[
                          _orgField(state, isAdmin),
                          const SizedBox(height: 12),
                          _categoryField(state),
                        ],
                        const SizedBox(height: 12),
                        if (wide)
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(child: _cityField()),
                              const SizedBox(width: 12),
                              Expanded(child: _slotsField()),
                              const SizedBox(width: 12),
                              Expanded(child: _registeredCountField()),
                            ],
                          )
                        else ...[
                          _cityField(),
                          const SizedBox(height: 12),
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(child: _slotsField()),
                              const SizedBox(width: 12),
                              Expanded(child: _registeredCountField()),
                            ],
                          ),
                        ],
                        const SizedBox(height: 12),
                        _dateTimePickers(wide),
                        if (_timeError != null) ...[
                          const SizedBox(height: 6),
                          Text(
                            _timeError!,
                            style: const TextStyle(
                              fontSize: 12,
                              color: Color(0xFFB71C1C),
                            ),
                          ),
                        ],
                        const SizedBox(height: 12),
                        _dateField(),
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
                          key: const Key('post-image-url'),
                          controller: _imageUrl,
                          keyboardType: TextInputType.url,
                          decoration: const InputDecoration(
                            labelText: 'Link ảnh bìa (tùy chọn)',
                            hintText: 'https://images.unsplash.com/...',
                            prefixIcon: Icon(Icons.image_outlined),
                            border: OutlineInputBorder(),
                          ),
                          validator: (v) {
                            final value = (v ?? '').trim();
                            if (value.isEmpty) return null;
                            final uri = Uri.tryParse(value);
                            if (uri == null ||
                                !(uri.scheme == 'http' ||
                                    uri.scheme == 'https') ||
                                uri.host.isEmpty) {
                              return 'Link ảnh phải bắt đầu bằng http:// hoặc https://';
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
                            errorMaxLines: 2,
                            errorStyle: TextStyle(
                              color: Color(0xFFB71C1C),
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          validator: (v) =>
                              ContentFilter.validate(v, fieldLabel: 'Kỹ năng'),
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
                              onPressed: _submitting
                                  ? null
                                  : () => Navigator.of(context).pop(false),
                              child: const Text('Hủy'),
                            ),
                            const SizedBox(width: 12),
                            FilledButton.icon(
                              key: const Key('post-submit-bottom'),
                              onPressed: _submitting ? null : _save,
                              icon: _submitting
                                  ? const SizedBox(
                                      width: 16,
                                      height: 16,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                        color: Colors.white,
                                      ),
                                    )
                                  : const Icon(Icons.send_outlined, size: 18),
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

  Widget _dateTimePickers(bool wide) {
    String fmt(DateTime dt) {
      String two(int n) => n.toString().padLeft(2, '0');
      return '${two(dt.day)}/${two(dt.month)}/${dt.year} · ${two(dt.hour)}:${two(dt.minute)}';
    }

    final startButton = OutlinedButton.icon(
      key: const Key('post-start-time'),
      onPressed: () => _pickDateTime(isStart: true),
      icon: const Icon(Icons.schedule_outlined, size: 18),
      label: Align(
        alignment: Alignment.centerLeft,
        child: Text('Bắt đầu: ${fmt(_startTime)}'),
      ),
      style: OutlinedButton.styleFrom(
        foregroundColor: kInk,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
      ),
    );

    final endButton = OutlinedButton.icon(
      key: const Key('post-end-time'),
      onPressed: () => _pickDateTime(isStart: false),
      icon: const Icon(Icons.event_available_outlined, size: 18),
      label: Align(
        alignment: Alignment.centerLeft,
        child: Text('Kết thúc: ${fmt(_endTime)}'),
      ),
      style: OutlinedButton.styleFrom(
        foregroundColor: kInk,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
      ),
    );

    if (wide) {
      return Row(
        children: [
          Expanded(child: startButton),
          const SizedBox(width: 12),
          Expanded(child: endButton),
        ],
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        startButton,
        const SizedBox(height: 10),
        endButton,
      ],
    );
  }

  Widget _orgField(AppState state, bool isAdmin) {
    if (isAdmin && state.organizationList.isNotEmpty) {
      final validSelected =
          state.organizationList.any((o) => o.id == _selectedOrgId)
          ? _selectedOrgId
          : state.organizationList.first.id;
      return DropdownButtonFormField<String>(
        key: const Key('post-org-select'),
        initialValue: validSelected,
        isExpanded: true,
        decoration: const InputDecoration(
          labelText: 'Tổ chức *',
          prefixIcon: Icon(Icons.apartment_outlined),
          border: OutlineInputBorder(),
        ),
        items: [
          for (final org in state.organizationList)
            DropdownMenuItem(value: org.id, child: Text(org.name)),
        ],
        onChanged: (value) {
          if (value == null) return;
          final matched = state.organizationList.firstWhere(
            (o) => o.id == value,
          );
          setState(() {
            _selectedOrgId = matched.id;
            _org.text = matched.name;
          });
        },
      );
    }

    return TextFormField(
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
  }

  Widget _categoryField(AppState state) {
    final categories = _availableCategories(state);
    final selected = categories.contains(_category)
        ? _category
        : categories.first;
    return DropdownButtonFormField<String>(
      key: const Key('post-category'),
      initialValue: selected,
      isExpanded: true,
      decoration: const InputDecoration(
        labelText: 'Lĩnh vực *',
        border: OutlineInputBorder(),
      ),
      items: [
        for (final category in categories)
          DropdownMenuItem(value: category, child: Text(category)),
      ],
      onChanged: (value) {
        if (value != null) setState(() => _category = value);
      },
    );
  }

  Widget _cityField() => TextFormField(
    key: const Key('post-city'),
    controller: _city,
    decoration: const InputDecoration(
      labelText: 'Địa điểm *',
      prefixIcon: Icon(Icons.location_on_outlined),
      border: OutlineInputBorder(),
      errorMaxLines: 2,
      errorStyle: TextStyle(
        color: Color(0xFFB71C1C),
        fontWeight: FontWeight.w600,
      ),
    ),
    validator: (v) {
      if ((v ?? '').trim().isEmpty) return 'Vui lòng nhập địa điểm.';
      return ContentFilter.validate(v, fieldLabel: 'Địa điểm');
    },
  );

  Widget _dateField() => TextFormField(
    key: const Key('post-date'),
    controller: _date,
    decoration: const InputDecoration(
      labelText: 'Hiển thị thời gian (tự sinh từ lịch chọn) *',
      hintText: 'Chủ Nhật, 20/12/2026 (08:00 - 11:30)',
      prefixIcon: Icon(Icons.event_outlined),
      border: OutlineInputBorder(),
      errorMaxLines: 2,
      errorStyle: TextStyle(
        color: Color(0xFFB71C1C),
        fontWeight: FontWeight.w600,
      ),
    ),
    validator: (v) {
      if ((v ?? '').trim().isEmpty) return 'Vui lòng nhập thời gian.';
      return ContentFilter.validate(v, fieldLabel: 'Thời gian');
    },
  );

  Widget _slotsField() => TextFormField(
    key: const Key('post-slots'),
    controller: _slots,
    keyboardType: TextInputType.number,
    decoration: const InputDecoration(
      labelText: 'Số lượng tối đa *',
      prefixIcon: Icon(Icons.groups_outlined),
      border: OutlineInputBorder(),
    ),
    validator: (v) {
      final slots = int.tryParse((v ?? '').trim());
      if (slots == null || slots <= 0) return 'Nhập số nguyên lớn hơn 0.';
      return null;
    },
  );

  Widget _registeredCountField() => TextFormField(
    key: const Key('post-registered-count'),
    controller: _registeredCount,
    keyboardType: TextInputType.number,
    decoration: const InputDecoration(
      labelText: 'Đã đăng ký (tùy chọn)',
      prefixIcon: Icon(Icons.how_to_reg_outlined),
      border: OutlineInputBorder(),
    ),
    validator: (v) {
      final raw = (v ?? '').trim();
      if (raw.isEmpty) return null;
      final count = int.tryParse(raw);
      if (count == null || count < 0) return 'Nhập số >= 0.';
      final maxSlots = int.tryParse(_slots.text.trim());
      if (maxSlots != null && count > maxSlots) {
        return 'Không vượt quá số tối đa ($maxSlots).';
      }
      return null;
    },
  );
}
