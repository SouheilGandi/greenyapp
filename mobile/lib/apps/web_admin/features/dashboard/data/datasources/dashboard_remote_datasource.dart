import 'package:dio/dio.dart';
import 'package:greenyapp/apps/web_admin/features/chat/data/models/admin_conversation_overview.dart';
import 'package:greenyapp/apps/web_admin/features/dashboard/data/models/dashboard_alert_overview.dart';
import 'package:greenyapp/apps/web_admin/features/dashboard/data/models/dashboard_room_overview.dart';
import 'package:greenyapp/apps/web_admin/features/dashboard/data/models/dashboard_summary.dart';
import 'package:greenyapp/shared/core/network/dio/dio_client.dart';

abstract class DashboardRemoteDatasource {
  Future<DashboardSummary> fetchSummary();
  Future<List<DashboardRoomOverview>> fetchRooms();
  Future<List<DashboardAlertOverview>> fetchActiveAlerts({int limit});
  Future<List<AdminConversationOverview>> fetchRecentChats({int limit});
}

class DashboardRemoteDatasourceImpl implements DashboardRemoteDatasource {
  final DioClient _dio;
  DashboardRemoteDatasourceImpl(this._dio);

  @override
  Future<List<DashboardAlertOverview>> fetchActiveAlerts({
    int limit = 5,
  }) async {
    final Response res = await _dio.get(
      '/admin/dashboard/active-alerts',
      queryParameters: {'limit': limit},
    );
    final data = res.data['data'] as Map<String, dynamic>;
    final list = (data['alerts'] as List?) ?? const [];
    return list
        .map((e) => DashboardAlertOverview.fromJson(e as Map<String, dynamic>))
        .toList(growable: false);
  }

  @override
  Future<List<AdminConversationOverview>> fetchRecentChats({
    int limit = 5,
  }) async {
    final Response res = await _dio.get('/admin/chat/overview');
    final data = res.data['data'] as Map<String, dynamic>;
    final list = (data['conversations'] as List?) ?? const [];

    final all = list
        .map(
          (e) => AdminConversationOverview.fromJson(e as Map<String, dynamic>),
        )
        .toList(growable: false);

    // sort by lastMessageAt desc and take top N
    all.sort((a, b) {
      final aTime = a.lastMessageAt;
      final bTime = b.lastMessageAt;
      if (aTime == null && bTime == null) return 0;
      if (aTime == null) return 1;
      if (bTime == null) return -1;
      return bTime.compareTo(aTime);
    });

    if (all.length <= limit) return all;
    return all.sublist(0, limit);
  }

  @override
  Future<List<DashboardRoomOverview>> fetchRooms() async {
    final Response res = await _dio.get('/admin/dashboard/rooms');
    final data = res.data['data'] as Map<String, dynamic>;
    final rooms = (data['rooms'] as List?) ?? const [];
    return rooms
        .map((e) => DashboardRoomOverview.fromJson(e as Map<String, dynamic>))
        .toList(growable: false);
  }

  @override
  Future<DashboardSummary> fetchSummary() async {
    final Response res = await _dio.get('/admin/dashboard/summary');
    final data = res.data['data'] as Map<String, dynamic>;
    final summaryJson = data['summary'] as Map<String, dynamic>;
    return DashboardSummary.fromJson(summaryJson);
  }
}
