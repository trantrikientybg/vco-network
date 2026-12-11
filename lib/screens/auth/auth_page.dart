import 'package:flutter/material.dart';

import 'package:vco_network/core/state/app_state.dart';
import 'package:vco_network/core/theme/theme.dart';
import 'package:vco_network/core/utils/content_filter.dart';

/// Mở trang đăng nhập nếu cần và trả về true khi người dùng đã đăng nhập.
Future<bool> ensureSignedIn(BuildContext context) async {
  final state = AppScope.of(context);
  if (state.isLoggedIn) return true;
  final ok = await Navigator.of(
    context,
  ).push<bool>(MaterialPageRoute(builder: (_) => const AuthPage()));
  return ok == true;
}

/// Kiểm tra đăng nhập + quyền. Hiển thị thông báo nếu không đủ quyền.
Future<bool> ensurePermission(
  BuildContext context, {
  bool canPost = false,
  bool canModerate = false,
}) async {
  final signedIn = await ensureSignedIn(context);
  if (!signedIn || !context.mounted) return false;
  final state = AppScope.of(context);
  final user = state.currentUser;
  if (canModerate && user?.role != UserRole.admin) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Chỉ quản trị viên mới được thực hiện thao tác này.'),
      ),
    );
    return false;
  }
  if (canPost && !(user?.role.canPost ?? false)) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text(
          'Chỉ tài khoản tổ chức hoặc quản trị viên mới được đăng hoạt động.',
        ),
      ),
    );
    return false;
  }
  return true;
}

class AuthPage extends StatefulWidget {
  const AuthPage({super.key, this.startInRegisterMode = false});

  final bool startInRegisterMode;

  @override
  State<AuthPage> createState() => _AuthPageState();
}

class _AuthPageState extends State<AuthPage> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _organization = TextEditingController();

  late bool _register = widget.startInRegisterMode;
  bool _obscure = true;
  bool _submitting = false;
  UserRole _role = UserRole.volunteer;
  String? _error;

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _password.dispose();
    _organization.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_submitting || !(_formKey.currentState?.validate() ?? false)) return;
    setState(() {
      _submitting = true;
      _error = null;
    });
    final state = AppScope.of(context);
    final error = _register
        ? await state.registerAsync(
            name: _name.text,
            email: _email.text,
            password: _password.text,
            role: _role,
            organization: _organization.text,
          )
        : await state.loginAsync(email: _email.text, password: _password.text);
    if (!mounted) return;
    if (error != null) {
      setState(() {
        _submitting = false;
        _error = error;
      });
      return;
    }
    setState(() {
      _submitting = false;
      _error = null;
    });
    Navigator.of(context).pop(true);
  }

  void _fillDemo(String email) {
    setState(() {
      _register = false;
      _error = null;
      _email.text = email;
      _password.text = '123456';
    });
  }

  @override
  Widget build(BuildContext context) {
    final wide = MediaQuery.sizeOf(context).width >= kWide;
    return Scaffold(
      backgroundColor: kPale,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        foregroundColor: kInk,
        title: const Text('Tài khoản Volunteer Connect'),
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.symmetric(horizontal: wide ? 32 : 16, vertical: 20),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 520),
            child: Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: kLine),
              ),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        Image.asset('assets/Image/logo.png', height: 38),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            _register ? 'Tạo tài khoản mới' : 'Đăng nhập',
                            style: const TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.w700,
                              color: kInk,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      _register
                          ? 'Tham gia cộng đồng tình nguyện và kết nối với các tổ chức.'
                          : 'Đăng nhập để lưu hoạt động, bình chọn và quản lý bài đăng.',
                      style: const TextStyle(
                        fontSize: 12,
                        color: kMute,
                        height: 1.5,
                      ),
                    ),
                    const SizedBox(height: 18),
                    if (_register) ...[
                      TextFormField(
                        key: const Key('auth-name'),
                        controller: _name,
                        textInputAction: TextInputAction.next,
                        decoration: const InputDecoration(
                          labelText: 'Họ và tên',
                          prefixIcon: Icon(Icons.person_outline),
                          border: OutlineInputBorder(),
                          errorMaxLines: 2,
                          errorStyle: TextStyle(
                            color: Color(0xFFB71C1C),
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        validator: (v) {
                          if ((v ?? '').trim().length < 2) {
                            return 'Vui lòng nhập họ tên.';
                          }
                          return ContentFilter.validate(
                            v,
                            fieldLabel: 'Họ và tên',
                          );
                        },
                      ),
                      const SizedBox(height: 12),
                      DropdownButtonFormField<UserRole>(
                        key: const Key('auth-role'),
                        initialValue: _role,
                        isExpanded: true,
                        decoration: const InputDecoration(
                          labelText: 'Bạn tham gia với vai trò',
                          border: OutlineInputBorder(),
                        ),
                        items: const [
                          DropdownMenuItem(
                            value: UserRole.volunteer,
                            child: Text('Tình nguyện viên'),
                          ),
                          DropdownMenuItem(
                            value: UserRole.organization,
                            child: Text('Đại diện tổ chức'),
                          ),
                        ],
                        onChanged: (value) {
                          if (value != null) setState(() => _role = value);
                        },
                      ),
                      if (_role == UserRole.organization) ...[
                        const SizedBox(height: 12),
                        TextFormField(
                          key: const Key('auth-organization'),
                          controller: _organization,
                          decoration: const InputDecoration(
                            labelText: 'Tên tổ chức / câu lạc bộ',
                            prefixIcon: Icon(Icons.apartment_outlined),
                            border: OutlineInputBorder(),
                            errorMaxLines: 2,
                            errorStyle: TextStyle(
                              color: Color(0xFFB71C1C),
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          validator: (v) {
                            if ((v ?? '').trim().isEmpty) {
                              return 'Vui lòng nhập tên tổ chức.';
                            }
                            return ContentFilter.validate(
                              v,
                              fieldLabel: 'Tên tổ chức',
                            );
                          },
                        ),
                      ],
                      const SizedBox(height: 12),
                    ],
                    TextFormField(
                      key: const Key('auth-email'),
                      controller: _email,
                      keyboardType: TextInputType.emailAddress,
                      textInputAction: TextInputAction.next,
                      decoration: const InputDecoration(
                        labelText: 'Email',
                        prefixIcon: Icon(Icons.mail_outline),
                        border: OutlineInputBorder(),
                      ),
                      validator: (v) {
                        final email = (v ?? '').trim();
                        if (!email.contains('@') || !email.contains('.')) {
                          return 'Email không hợp lệ.';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      key: const Key('auth-password'),
                      controller: _password,
                      obscureText: _obscure,
                      onFieldSubmitted: (_) => _submit(),
                      decoration: InputDecoration(
                        labelText: 'Mật khẩu',
                        prefixIcon: const Icon(Icons.lock_outline),
                        border: const OutlineInputBorder(),
                        suffixIcon: IconButton(
                          tooltip: _obscure ? 'Hiện mật khẩu' : 'Ẩn mật khẩu',
                          onPressed: () => setState(() => _obscure = !_obscure),
                          icon: Icon(
                            _obscure
                                ? Icons.visibility_outlined
                                : Icons.visibility_off_outlined,
                          ),
                        ),
                      ),
                      validator: (v) => (v ?? '').length < 6
                          ? 'Mật khẩu cần ít nhất 6 ký tự.'
                          : null,
                    ),
                    if (_error != null) ...[
                      const SizedBox(height: 12),
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFFEBEE),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          _error!,
                          key: const Key('auth-error'),
                          style: const TextStyle(
                            color: Color(0xFFB71C1C),
                            fontSize: 12,
                          ),
                        ),
                      ),
                    ],
                    const SizedBox(height: 16),
                    FilledButton(
                      key: const Key('auth-submit'),
                      onPressed: _submitting ? null : _submit,
                      style: FilledButton.styleFrom(
                        backgroundColor: kInk,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                      ),
                      child: _submitting
                          ? const SizedBox(
                              height: 18,
                              width: 18,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                          : Text(_register ? 'Tạo tài khoản' : 'Đăng nhập'),
                    ),
                    const SizedBox(height: 8),
                    TextButton(
                      key: const Key('auth-toggle-mode'),
                      onPressed: () => setState(() {
                        _register = !_register;
                        _error = null;
                      }),
                      child: Text(
                        _register
                            ? 'Đã có tài khoản? Đăng nhập'
                            : 'Chưa có tài khoản? Đăng ký',
                        style: const TextStyle(color: kInk),
                      ),
                    ),
                    if (!_register && !AppScope.of(context).isSupabaseMode) ...[
                      const Divider(height: 28, color: kLine),
                      const Text(
                        'Tài khoản demo',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: kInk,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          _DemoChip(
                            key: const Key('demo-volunteer'),
                            label: 'Tình nguyện viên',
                            email: 'volunteer@vc.vn',
                            onTap: _fillDemo,
                          ),
                          _DemoChip(
                            key: const Key('demo-org'),
                            label: 'Tổ chức',
                            email: 'org@vc.vn',
                            onTap: _fillDemo,
                          ),
                          _DemoChip(
                            key: const Key('demo-admin'),
                            label: 'Quản trị viên',
                            email: 'admin@vc.vn',
                            onTap: _fillDemo,
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      const Text(
                        'Mật khẩu chung: 123456',
                        style: TextStyle(fontSize: 11, color: kMute),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _DemoChip extends StatelessWidget {
  const _DemoChip({
    super.key,
    required this.label,
    required this.email,
    required this.onTap,
  });

  final String label, email;
  final ValueChanged<String> onTap;

  @override
  Widget build(BuildContext context) => ActionChip(
    avatar: const Icon(Icons.person_pin_circle_outlined, size: 18, color: kInk),
    label: Text(label),
    onPressed: () => onTap(email),
    backgroundColor: kPale,
    side: const BorderSide(color: kLine),
  );
}
