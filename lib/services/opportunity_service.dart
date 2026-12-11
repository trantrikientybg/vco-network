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
  /// RLS tự động trả về bài `published`, bài của `owner_id = auth.uid()`, hoặc toàn bộ nếu là `admin`.
  Future<List<Activity>> fetchOpportunities() async {
    final rows = await _client
        .from('opportunities')
        .select('*, organizations(*)')
        .order('created_at', ascending: false);
    return (rows as List<dynamic>)
        .map((row) => Activity.fromJson(Map<String, dynamic>.from(row as Map)))
        .toList(growable: false);
  }

  /// Tạo mới một cơ hội tình nguyện trên bảng `public.opportunities`.
  Future<Activity> createOpportunity({
    required String organizationId,
    required String ownerId,
    required String title,
    required String description,
    required String location,
    required DateTime startTime,
    required DateTime endTime,
    required String dateText,
    required String category,
    required String registrationUrl,
    required int slots,
    int registeredCount = 0,
    required List<String> skills,
    String? imageUrl,
    PostStatus status = PostStatus.pending,
  }) async {
    final cleanImage = imageUrl?.trim();
    final payload = <String, dynamic>{
      'organization_id': organizationId,
      'owner_id': ownerId,
      'title': title.trim(),
      'description': description.trim(),
      'location': location.trim(),
      'start_time': startTime.toUtc().toIso8601String(),
      'end_time': endTime.toUtc().toIso8601String(),
      'date_text': dateText.trim(),
      'category': category.trim(),
      'registration_url': registrationUrl.trim(),
      'image_url': (cleanImage != null && cleanImage.isNotEmpty)
          ? cleanImage
          : null,
      'slots': slots,
      'registered_count': registeredCount,
      'skills': skills,
      'status': status.dbValue,
    };

    final row = await _client
        .from('opportunities')
        .insert(payload)
        .select('*, organizations(*)')
        .single();
    return Activity.fromJson(Map<String, dynamic>.from(row));
  }

  /// Cập nhật nội dung một cơ hội tình nguyện.
  /// Với chủ bài (non-admin), `status` chỉ nên truyền `'pending'` hoặc `'closed'` để đúng RLS.
  Future<Activity> updateOpportunity({
    required String id,
    String? organizationId,
    required String title,
    required String description,
    required String location,
    required DateTime startTime,
    required DateTime endTime,
    required String dateText,
    required String category,
    required String registrationUrl,
    required int slots,
    int? registeredCount,
    required List<String> skills,
    String? imageUrl,
    PostStatus? status,
    bool clearRejectionReason = false,
  }) async {
    final cleanImage = imageUrl?.trim();
    final payload = <String, dynamic>{
      if (organizationId != null && organizationId.trim().isNotEmpty)
        'organization_id': organizationId.trim(),
      'title': title.trim(),
      'description': description.trim(),
      'location': location.trim(),
      'start_time': startTime.toUtc().toIso8601String(),
      'end_time': endTime.toUtc().toIso8601String(),
      'date_text': dateText.trim(),
      'category': category.trim(),
      'registration_url': registrationUrl.trim(),
      'image_url': (cleanImage != null && cleanImage.isNotEmpty)
          ? cleanImage
          : null,
      'slots': slots,
      'registered_count': ?registeredCount,
      'skills': skills,
      if (status != null) 'status': status.dbValue,
      if (clearRejectionReason) 'rejection_reason': null,
    };

    final row = await _client
        .from('opportunities')
        .update(payload)
        .eq('id', id)
        .select('*, organizations(*)')
        .single();
    return Activity.fromJson(Map<String, dynamic>.from(row));
  }

  /// Cập nhật trạng thái bài đăng (`published`, `rejected` kèm `rejection_reason`, `closed`, `pending`).
  Future<Activity> updateOpportunityStatus({
    required String id,
    required PostStatus status,
    String? rejectionReason,
  }) async {
    final payload = <String, dynamic>{
      'status': status.dbValue,
      if (status == PostStatus.rejected)
        'rejection_reason':
            (rejectionReason == null || rejectionReason.trim().isEmpty)
            ? 'Không đạt yêu cầu kiểm duyệt.'
            : rejectionReason.trim()
      else if (status == PostStatus.published || status == PostStatus.pending)
        'rejection_reason': null,
    };

    final row = await _client
        .from('opportunities')
        .update(payload)
        .eq('id', id)
        .select('*, organizations(*)')
        .single();
    return Activity.fromJson(Map<String, dynamic>.from(row));
  }

  /// Xóa bài đăng theo `id`.
  Future<void> deleteOpportunity(String id) async {
    await _client.from('opportunities').delete().eq('id', id);
  }

  /// Lấy toàn bộ báo cáo từ bảng `public.reports` (kèm tiêu đề bài đăng) cho Admin.
  Future<List<Map<String, dynamic>>> getAllReports() async {
    final rows = await _client
        .from('reports')
        .select('*, opportunities(id, title)')
        .order('created_at', ascending: false);
    return (rows as List<dynamic>)
        .map((row) => Map<String, dynamic>.from(row as Map))
        .toList(growable: false);
  }

  /// Admin cập nhật trạng thái báo cáo (`resolved` | `dismissed`).
  Future<void> updateReportStatus({
    required String reportId,
    required String status,
  }) async {
    await _client
        .from('reports')
        .update({'status': status})
        .eq('id', reportId);
  }

  /// Lấy toàn bộ lượt thích từ `public.opportunity_likes` để dựng map `opportunityId -> Set<userId>`.
  Future<Map<String, Set<String>>> getAllLikes() async {
    final rows = await _client
        .from('opportunity_likes')
        .select('opportunity_id, user_id');
    final map = <String, Set<String>>{};
    for (final raw in rows as List<dynamic>) {
      final row = raw as Map;
      final oppId = row['opportunity_id']?.toString() ?? '';
      final uid = row['user_id']?.toString() ?? '';
      if (oppId.isNotEmpty && uid.isNotEmpty) {
        map.putIfAbsent(oppId, () => <String>{}).add(uid);
      }
    }
    return map;
  }

  /// Bật / tắt lượt thích thật trên `public.opportunity_likes`.
  Future<bool> toggleLike({
    required String opportunityId,
    required String userId,
    required bool currentlyLiked,
  }) async {
    if (currentlyLiked) {
      await _client
          .from('opportunity_likes')
          .delete()
          .eq('opportunity_id', opportunityId)
          .eq('user_id', userId);
      return false;
    } else {
      await _client.from('opportunity_likes').insert({
        'opportunity_id': opportunityId,
        'user_id': userId,
      });
      return true;
    }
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
