import 'package:supabase_flutter/supabase_flutter.dart';

import 'package:vco_network/models/activity.dart';
import 'package:vco_network/models/organization.dart';

/// Tầng giao tiếp Supabase cho bảng `public.organizations`.
class OrganizationService {
  OrganizationService({SupabaseClient? client})
    : _client = client ?? Supabase.instance.client;

  final SupabaseClient _client;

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
