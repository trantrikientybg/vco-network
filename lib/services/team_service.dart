import 'dart:math';

import 'package:supabase_flutter/supabase_flutter.dart';

import 'package:vco_network/models/team.dart';

/// Gói dữ liệu đầy đủ của đội mà người dùng đang tham gia.
class MyTeamBundle {
  const MyTeamBundle({
    required this.team,
    required this.members,
    required this.plans,
    required this.votes,
  });

  final TeamData team;
  final List<TeamMember> members;
  final List<TeamPlan> plans;
  final Map<String, Set<String>> votes;
}

/// Tầng giao tiếp Supabase cho `teams`, `team_members`, `team_opportunity_votes`, `team_plans`.
class TeamService {
  TeamService({SupabaseClient? client})
    : _client = client ?? Supabase.instance.client;

  final SupabaseClient _client;
  static final _random = Random();
  static const _codeChars = 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789';

  String _generateInviteCode() {
    return List.generate(
      6,
      (_) => _codeChars[_random.nextInt(_codeChars.length)],
    ).join();
  }

  /// Lấy thông tin đội của user hiện tại (kèm thành viên, kế hoạch và phiếu bầu).
  /// Trả về `null` nếu user chưa thuộc đội nào.
  Future<MyTeamBundle?> getMyTeam(String userId) async {
    if (userId.trim().isEmpty) return null;

    final membership = await _client
        .from('team_members')
        .select('team_id')
        .eq('user_id', userId)
        .maybeSingle();

    if (membership == null || membership['team_id'] == null) {
      return null;
    }

    final teamId = membership['team_id'].toString();
    final results = await Future.wait<dynamic>([
      _client.from('teams').select().eq('id', teamId).single(),
      _client
          .from('team_members')
          .select(
            'team_id, user_id, role, joined_at, users(id, name, email, university)',
          )
          .eq('team_id', teamId)
          .order('joined_at', ascending: true),
      _client
          .from('team_plans')
          .select()
          .eq('team_id', teamId)
          .order('signed_date', ascending: false),
      _client
          .from('team_opportunity_votes')
          .select('opportunity_id, user_id')
          .eq('team_id', teamId),
    ]);

    final teamRow = Map<String, dynamic>.from(results[0] as Map);
    final members = (results[1] as List<dynamic>)
        .map(
          (row) => TeamMember.fromJson(Map<String, dynamic>.from(row as Map)),
        )
        .toList(growable: false);
    final plans = (results[2] as List<dynamic>)
        .map((row) => TeamPlan.fromJson(Map<String, dynamic>.from(row as Map)))
        .toList(growable: false);

    final votes = <String, Set<String>>{};
    for (final raw in results[3] as List<dynamic>) {
      final row = raw as Map;
      final oppId = row['opportunity_id']?.toString() ?? '';
      final uid = row['user_id']?.toString() ?? '';
      if (oppId.isNotEmpty && uid.isNotEmpty) {
        votes.putIfAbsent(oppId, () => <String>{}).add(uid);
      }
    }

    final team = TeamData.fromJson(teamRow).copyWith(
      memberCount: members.length,
    );
    return MyTeamBundle(
      team: team,
      members: members,
      plans: plans,
      votes: votes,
    );
  }

  /// Lấy danh sách các đội kèm số lượng thành viên hiện tại; lọc theo tên, trường hoặc mã mời.
  Future<List<TeamData>> searchTeams({String query = ''}) async {
    List<dynamic> rows;
    try {
      rows = await _client
          .from('teams')
          .select('*, team_members(count)')
          .order('created_at', ascending: false);
    } on PostgrestException catch (e) {
      // Nếu bảng `team_members` bị giới hạn quyền join count, fallback sang đọc trực tiếp `teams`.
      if (e.code == '42501' &&
          e.message.toLowerCase().contains('team_members')) {
        rows = await _client
            .from('teams')
            .select()
            .order('created_at', ascending: false);
      } else {
        rethrow;
      }
    }

    final all = rows
        .map((row) => TeamData.fromJson(Map<String, dynamic>.from(row as Map)))
        .toList(growable: false);

    final q = query.trim().toLowerCase();
    if (q.isEmpty) return all;

    return all
        .where(
          (t) =>
              t.name.toLowerCase().contains(q) ||
              t.university.toLowerCase().contains(q) ||
              t.inviteCode.toLowerCase().contains(q),
        )
        .toList(growable: false);
  }

  /// Tạo đội mới trên bảng `public.teams`.
  /// Trigger `on_team_created` trên DB sẽ tự thêm `leader_id` vào `team_members` với `role = 'leader'`.
  Future<TeamData> createTeam({
    required String leaderId,
    required String name,
    required String university,
    required String description,
  }) async {
    for (var attempt = 0; attempt < 4; attempt++) {
      final inviteCode = _generateInviteCode();
      try {
        final row = await _client
            .from('teams')
            .insert({
              'leader_id': leaderId,
              'name': name.trim(),
              'university': university.trim(),
              'description': description.trim(),
              'invite_code': inviteCode,
            })
            .select()
            .single();
        return TeamData.fromJson(Map<String, dynamic>.from(row)).copyWith(
          memberCount: 1,
        );
      } on PostgrestException catch (e) {
        if (e.code == '23505' &&
            e.message.toLowerCase().contains('invite_code') &&
            attempt < 3) {
          continue;
        }
        rethrow;
      }
    }
    throw const PostgrestException(
      message: 'Không thể tạo mã mời duy nhất. Vui lòng thử lại.',
    );
  }

  /// Cập nhật thông tin đội (dành cho trưởng nhóm).
  Future<TeamData> updateTeam({
    required String teamId,
    required String name,
    required String university,
    required String description,
  }) async {
    final row = await _client
        .from('teams')
        .update({
          'name': name.trim(),
          'university': university.trim(),
          'description': description.trim(),
        })
        .eq('id', teamId)
        .select()
        .single();
    return TeamData.fromJson(Map<String, dynamic>.from(row));
  }

  /// Tham gia một đội với `role = 'member'`.
  Future<void> joinTeam({
    required String teamId,
    required String userId,
  }) async {
    await _client.from('team_members').insert({
      'team_id': teamId,
      'user_id': userId,
      'role': 'member',
    });
  }

  /// Rời đội:
  /// - Nếu là trưởng nhóm và là người duy nhất còn lại: xóa luôn đội (`teams`).
  /// - Nếu là trưởng nhóm và còn thành viên khác: chuyển quyền `leader` sang thành viên vào sớm nhất rồi mới rời.
  /// - Nếu là thành viên thường: xóa dòng trong `team_members`.
  Future<void> leaveTeam({
    required String teamId,
    required String userId,
    required bool isLeader,
    required List<TeamMember> members,
  }) async {
    if (isLeader) {
      final others = members.where((m) => m.userId != userId).toList()
        ..sort((a, b) {
          final aTime = a.joinedAt ?? DateTime.fromMillisecondsSinceEpoch(0);
          final bTime = b.joinedAt ?? DateTime.fromMillisecondsSinceEpoch(0);
          return aTime.compareTo(bTime);
        });

      if (others.isEmpty) {
        await _client.from('teams').delete().eq('id', teamId);
        return;
      }

      final nextLeader = others.first;
      // Nâng quyền thành viên kế tiếp trước khi đổi leader_id để đảm bảo RLS hợp lệ.
      await _client
          .from('team_members')
          .update({'role': 'leader'})
          .eq('team_id', teamId)
          .eq('user_id', nextLeader.userId);
      await _client
          .from('teams')
          .update({'leader_id': nextLeader.userId})
          .eq('id', teamId);
      await _client
          .from('team_members')
          .delete()
          .eq('team_id', teamId)
          .eq('user_id', userId);
      return;
    }

    await _client
        .from('team_members')
        .delete()
        .eq('team_id', teamId)
        .eq('user_id', userId);
  }

  /// Trưởng nhóm xóa một thành viên khỏi đội.
  Future<void> removeMember({
    required String teamId,
    required String userId,
  }) async {
    await _client
        .from('team_members')
        .delete()
        .eq('team_id', teamId)
        .eq('user_id', userId);
  }

  /// Bật / tắt bóng đèn đề xuất hoạt động trong bảng `team_opportunity_votes`.
  Future<bool> toggleTeamVote({
    required String teamId,
    required String opportunityId,
    required String userId,
    required bool currentlyVoted,
  }) async {
    if (currentlyVoted) {
      await _client
          .from('team_opportunity_votes')
          .delete()
          .eq('team_id', teamId)
          .eq('opportunity_id', opportunityId)
          .eq('user_id', userId);
      return false;
    } else {
      await _client.from('team_opportunity_votes').insert({
        'team_id': teamId,
        'opportunity_id': opportunityId,
        'user_id': userId,
      });
      return true;
    }
  }

  /// Trưởng nhóm chốt hoạt động vào kế hoạch (`team_plans`).
  Future<TeamPlan> addTeamPlan({
    required String teamId,
    required String opportunityId,
    required String addedBy,
  }) async {
    final row = await _client
        .from('team_plans')
        .insert({
          'team_id': teamId,
          'opportunity_id': opportunityId,
          'added_by': addedBy,
        })
        .select()
        .single();
    return TeamPlan.fromJson(Map<String, dynamic>.from(row));
  }

  /// Trưởng nhóm gỡ hoạt động khỏi kế hoạch (`team_plans`).
  Future<void> removeTeamPlan({
    required String teamId,
    required String opportunityId,
  }) async {
    await _client
        .from('team_plans')
        .delete()
        .eq('team_id', teamId)
        .eq('opportunity_id', opportunityId);
  }
}
