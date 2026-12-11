import 'package:supabase_flutter/supabase_flutter.dart';

import 'package:vco_network/models/activity.dart';
import 'package:vco_network/models/organization.dart';

/// Tầng giao tiếp Supabase cho bảng `public.organizations`.
class OrganizationService {
  OrganizationService({SupabaseClient? client})
    : _client = client ?? Supabase.instance.client;

  final SupabaseClient _client;

  /// Lấy toàn bộ danh sách tổ chức (ưu tiên `pending` lên đầu, sau đó mới nhất trước).
  Future<List<Organization>> getAllOrganizations() async {
    final rows = await _client
        .from('organizations')
        .select()
        .order('created_at', ascending: false);
    final list = (rows as List<dynamic>)
        .map(
          (row) =>
              Organization.fromJson(Map<String, dynamic>.from(row as Map)),
        )
        .toList();
    list.sort((a, b) {
      final aPending = a.verificationStatus == VerificationStatus.pending ? 0 : 1;
      final bPending = b.verificationStatus == VerificationStatus.pending ? 0 : 1;
      if (aPending != bPending) return aPending.compareTo(bPending);
      final bTime = b.createdAt ?? DateTime.fromMillisecondsSinceEpoch(0);
      final aTime = a.createdAt ?? DateTime.fromMillisecondsSinceEpoch(0);
      return bTime.compareTo(aTime);
    });
    return list;
  }

  /// Lấy tổ chức thuộc sở hữu của user hiện tại (`owner_id = userId`).
  Future<Organization?> getMyOrganization(String userId) async {
    if (userId.trim().isEmpty) return null;
    final row = await _client
        .from('organizations')
        .select()
        .eq('owner_id', userId)
        .order('created_at', ascending: false)
        .limit(1)
        .maybeSingle();
    if (row == null) return null;
    return Organization.fromJson(Map<String, dynamic>.from(row));
  }

  /// Tạo mới tổ chức với `owner_id = userId` và `verification_status = 'pending'`.
  Future<Organization> createOrganization({
    required String ownerId,
    required String name,
    required String description,
    required String contact,
  }) async {
    final row = await _client
        .from('organizations')
        .insert({
          'owner_id': ownerId,
          'name': name.trim(),
          'description': description.trim(),
          'contact': contact.trim(),
          'verification_status': VerificationStatus.pending.dbValue,
        })
        .select()
        .single();
    return Organization.fromJson(Map<String, dynamic>.from(row));
  }

  /// Cập nhật thông tin tổ chức (chỉ gửi 3 cột `name`, `description`, `contact`
  /// để tuân thủ RLS đối với chủ tổ chức).
  Future<Organization> updateOrganization({
    required String id,
    required String name,
    required String description,
    required String contact,
  }) async {
    final row = await _client
        .from('organizations')
        .update({
          'name': name.trim(),
          'description': description.trim(),
          'contact': contact.trim(),
        })
        .eq('id', id)
        .select()
        .single();
    return Organization.fromJson(Map<String, dynamic>.from(row));
  }

  /// Dành cho Admin: cập nhật `verification_status` (`pending` | `verified` | `rejected`).
  Future<Organization> updateVerificationStatus({
    required String id,
    required VerificationStatus status,
  }) async {
    final row = await _client
        .from('organizations')
        .update({'verification_status': status.dbValue})
        .eq('id', id)
        .select()
        .single();
    return Organization.fromJson(Map<String, dynamic>.from(row));
  }

  /// Lấy chi tiết một tổ chức theo `id`.
  Future<Organization?> fetchOrganizationById(String organizationId) async {
    if (organizationId.trim().isEmpty) return null;
    final row = await _client
        .from('organizations')
        .select()
        .eq('id', organizationId)
        .maybeSingle();
    if (row == null) return null;
    return Organization.fromJson(Map<String, dynamic>.from(row));
  }

  /// Lấy danh sách các cơ hội công khai của một tổ chức.
  Future<List<Activity>> fetchPublishedOpportunities(
    String organizationId,
  ) async {
    if (organizationId.trim().isEmpty) return const [];
    final rows = await _client
        .from('opportunities')
        .select('*, organizations(*)')
        .eq('organization_id', organizationId)
        .eq('status', 'published')
        .order('created_at', ascending: false);
    return (rows as List<dynamic>)
        .map((row) => Activity.fromJson(Map<String, dynamic>.from(row as Map)))
        .toList(growable: false);
  }
}
