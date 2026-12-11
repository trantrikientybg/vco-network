import 'package:flutter/material.dart';

import 'package:vco_network/core/state/app_state.dart';
import 'package:vco_network/core/theme/theme.dart';
import 'package:vco_network/core/utils/content_filter.dart';
import 'package:vco_network/models/organization.dart';

/// Biểu mẫu tạo mới hoặc cập nhật Hồ sơ tổ chức & thông tin đối chiếu xác minh.
class OrganizationFormPage extends StatefulWidget {
  const OrganizationFormPage({super.key, this.initial});

  final Organization? initial;

  @override
  State<OrganizationFormPage> createState() => _OrganizationFormPageState();
}

class _OrganizationFormPageState extends State<OrganizationFormPage> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _name;
  late final TextEditingController _description;
  late final TextEditingController _contact;
  bool _submitting = false;
  bool _initializedFromUser = false;

  @override
  void initState() {
    super.initState();
    _name = TextEditingController(text: widget.initial?.name ?? '');
    _description = TextEditingController(
      text: widget.initial?.description ?? '',
    );
    _contact = TextEditingController(text: widget.initial?.contact ?? '');
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_initializedFromUser || widget.initial != null) return;
    _initializedFromUser = true;
    final user = AppScope.of(context).currentUser;
    if (user != null) {
      if (_name.text.isEmpty && (user.organization?.isNotEmpty ?? false)) {
        _name.text = user.organization!;
      }
      if (_contact.text.isEmpty && user.email.isNotEmpty) {
        _contact.text = 'Email: ${user.email}';
      }
    }
  }

  @override
  void dispose() {
    _name.dispose();
    _description.dispose();
    _contact.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_submitting || !(_formKey.currentState?.validate() ?? false)) return;
    setState(() => _submitting = true);
    final state = AppScope.of(context);
    final initial = widget.initial;
    final error = initial == null
        ? await state.createOrganizationAsync(
            name: _name.text,
            description: _description.text,
            contact: _contact.text,
          )
        : await state.updateOrganizationAsync(
            id: initial.id,
            name: _name.text,
            description: _description.text,
            contact: _contact.text,
          );
    if (!mounted) return;
    setState(() => _submitting = false);

    if (error != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(error)),
      );
      return;
    }

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          initial == null
              ? 'Đã tạo hồ sơ tổ chức và gửi yêu cầu xác minh tới Admin.'
              : 'Đã cập nhật thông tin hồ sơ tổ chức.',
        ),
      ),
    );
    Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    final wide = MediaQuery.sizeOf(context).width >= kWide;
    final isEdit = widget.initial != null;

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        foregroundColor: kInk,
        title: Text(
          isEdit ? 'Cập nhật hồ sơ tổ chức' : 'Tạo hồ sơ tổ chức',
        ),
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.symmetric(horizontal: wide ? 32 : 16, vertical: 20),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 720),
            child: Form(
              key: _formKey,
              autovalidateMode: AutovalidateMode.onUserInteraction,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: kPale,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: kLine),
                    ),
                    child: const Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(Icons.verified_user_outlined, color: kInk, size: 20),
                        SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            'Hồ sơ tổ chức mới sẽ ở trạng thái "Chờ xác minh". Admin sẽ đối chiếu thông tin liên hệ trước khi cấp tích xanh xác minh.',
                            style: TextStyle(
                              fontSize: 12,
                              color: kInk,
                              height: 1.5,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 18),
                  TextFormField(
                    key: const Key('org-form-name'),
                    controller: _name,
                    decoration: const InputDecoration(
                      labelText: 'Tên tổ chức / CLB *',
                      prefixIcon: Icon(Icons.apartment_outlined),
                      border: OutlineInputBorder(),
                      errorMaxLines: 2,
                      errorStyle: TextStyle(
                        color: Color(0xFFB71C1C),
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    validator: (v) {
                      if ((v ?? '').trim().length < 2) {
                        return 'Vui lòng nhập tên tổ chức / CLB.';
                      }
                      return ContentFilter.validate(
                        v,
                        fieldLabel: 'Tên tổ chức',
                      );
                    },
                  ),
                  const SizedBox(height: 14),
                  TextFormField(
                    key: const Key('org-form-description'),
                    controller: _description,
                    minLines: 3,
                    maxLines: 6,
                    decoration: const InputDecoration(
                      labelText: 'Mô tả ngắn về tổ chức và lĩnh vực hoạt động *',
                      alignLabelWithHint: true,
                      border: OutlineInputBorder(),
                      errorMaxLines: 2,
                      errorStyle: TextStyle(
                        color: Color(0xFFB71C1C),
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    validator: (v) {
                      if ((v ?? '').trim().length < 10) {
                        return 'Vui lòng nhập mô tả ít nhất 10 ký tự.';
                      }
                      return ContentFilter.validate(
                        v,
                        fieldLabel: 'Mô tả tổ chức',
                      );
                    },
                  ),
                  const SizedBox(height: 14),
                  TextFormField(
                    key: const Key('org-form-contact'),
                    controller: _contact,
                    minLines: 3,
                    maxLines: 5,
                    decoration: const InputDecoration(
                      labelText: 'Thông tin liên hệ & đối chiếu xác minh *',
                      hintText:
                          'Ghi rõ Email chính thức, Link Fanpage Facebook/Website và SĐT/Zalo người đại diện để Admin đối chiếu',
                      alignLabelWithHint: true,
                      border: OutlineInputBorder(),
                      errorMaxLines: 2,
                      errorStyle: TextStyle(
                        color: Color(0xFFB71C1C),
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    validator: (v) {
                      if ((v ?? '').trim().length < 6) {
                        return 'Vui lòng nhập đầy đủ thông tin liên hệ để Admin đối chiếu.';
                      }
                      return ContentFilter.validate(
                        v,
                        fieldLabel: 'Thông tin liên hệ',
                      );
                    },
                  ),
                  const SizedBox(height: 22),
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
                        key: const Key('org-form-submit'),
                        onPressed: _submitting ? null : _submit,
                        icon: _submitting
                            ? const SizedBox(
                                width: 16,
                                height: 16,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: Colors.white,
                                ),
                              )
                            : const Icon(Icons.save_outlined, size: 18),
                        label: Text(
                          isEdit ? 'Lưu thông tin' : 'Tạo hồ sơ & gửi xác minh',
                        ),
                        style: FilledButton.styleFrom(backgroundColor: kInk),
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
}
