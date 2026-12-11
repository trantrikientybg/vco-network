import 'package:supabase_flutter/supabase_flutter.dart';

import 'package:vco_network/models/activity.dart';

class OpportunityServiceException implements Exception {
  const OpportunityServiceException(this.message);

  final String message;

  @override
  String toString() => message;
}

/// Tầng giao tiếp Supabase cho `categories`, `opportunities`, `saved_opportunities` và `reports`.
class OpportunityService {
  OpportunityService({SupabaseClient? client})
    : _client = client ?? Supabase.instance.client;

  final SupabaseClient _client;

  /// Lấy danh sách tên danh mục từ bảng `public.categories`.
  Future<List<String>> fetchCategories() async {
    final rows = await _client
        .from('categories')
        .select('name')
        .order('name', ascending: true);
    return (rows as List<dynamic>)
        .map((e) => (e as Map)['name']?.toString().trim() ?? '')
        .where((name) => name.isNotEmpty)
        .toList(growable: false);
  }

  /// Lấy danh sách cơ hội kèm thông tin tổ chức (`organizations(*)`), sắp xếp mới nhất.
  Future<List<Activity>> fetchOpportunities() async {
    final rows = await _client
        .from('opportunities')
        .select('*, organizations(*)')
        .order('created_at', ascending: false);
    return (rows as List<dynamic>)
        .map((row) => Activity.fromJson(Map<String, dynamic>.from(row as Map)))
        .toList(growable: false);
  }

  /// Lấy danh sách `opportunity_id` đã lưu của user hiện tại.
  Future<Set<String>> fetchSavedOpportunityIds(String userId) async {
    final rows = await _client
        .from('saved_opportunities')
        .select('opportunity_id')
        .eq('user_id', userId);
    return (rows as List<dynamic>)
        .map((row) => (row as Map)['opportunity_id']?.toString() ?? '')
        .where((id) => id.isNotEmpty)
        .toSet();
  }

  /// Thêm hoặc xóa một cơ hội khỏi bảng `saved_opportunities`.
  Future<bool> toggleSavedOpportunity({
    required String userId,
    required String opportunityId,
    required bool currentlySaved,
  }) async {
    if (currentlySaved) {
      await _client
          .from('saved_opportunities')
          .delete()
          .eq('user_id', userId)
          .eq('opportunity_id', opportunityId);
      return false;
    } else {
      await _client.from('saved_opportunities').insert({
        'user_id': userId,
        'opportunity_id': opportunityId,
      });
      return true;
    }
  }

  /// Lấy danh sách `opportunity_id` mà user hiện tại đã báo cáo.
  Future<Set<String>> fetchReportedOpportunityIds(String userId) async {
    final rows = await _client
        .from('reports')
        .select('opportunity_id')
        .eq('reporter_id', userId);
    return (rows as List<dynamic>)
        .map((row) => (row as Map)['opportunity_id']?.toString() ?? '')
        .where((id) => id.isNotEmpty)
        .toSet();
  }

  /// Gửi báo cáo vi phạm vào bảng `public.reports`.
  /// Bắt lỗi Postgres unique violation `23505` trên `(opportunity_id, reporter_id)`.
  Future<void> submitReport({
    required String opportunityId,
    required String reporterId,
    required String reporterName,
    required String reason,
  }) async {
    try {
      await _client.from('reports').insert({
        'opportunity_id': opportunityId,
        'reporter_id': reporterId,
        'reporter_name': reporterName,
        'reason': reason.trim(),
        'status': 'open',
      });
    } on PostgrestException catch (e) {
      if (e.code == '23505') {
        throw const OpportunityServiceException(
          'Bạn đã báo cáo hoạt động này rồi.',
        );
      }
      throw OpportunityServiceException(
        e.message.isNotEmpty
            ? e.message
            : 'Không thể gửi báo cáo. Vui lòng thử lại.',
      );
    }
  }
}
