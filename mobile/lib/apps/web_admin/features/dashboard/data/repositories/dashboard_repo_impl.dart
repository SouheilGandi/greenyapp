import 'package:greenyapp/apps/web_admin/features/chat/data/models/admin_conversation_overview.dart';
import 'package:greenyapp/apps/web_admin/features/dashboard/data/datasources/dashboard_remote_datasource.dart';
import 'package:greenyapp/apps/web_admin/features/dashboard/data/models/dashboard_alert_overview.dart';
import 'package:greenyapp/apps/web_admin/features/dashboard/data/models/dashboard_room_overview.dart';
import 'package:greenyapp/apps/web_admin/features/dashboard/data/models/dashboard_summary.dart';
import 'package:greenyapp/apps/web_admin/features/dashboard/domain/repositories/dashboard_repository.dart';

class DashboardRepositoryImpl implements DashboardRepository {
  final DashboardRemoteDatasource _remote;
  DashboardRepositoryImpl(this._remote);

  @override
  Future<DashboardSummary> getSummary() => _remote.fetchSummary();

  @override
  Future<List<DashboardRoomOverview>> getRoomsOverview() =>
      _remote.fetchRooms();

  @override
  Future<List<DashboardAlertOverview>> getActiveAlerts({int limit = 5}) =>
      _remote.fetchActiveAlerts(limit: limit);

  @override
  Future<List<AdminConversationOverview>> getRecentChats({int limit = 5}) =>
      _remote.fetchRecentChats(limit: limit);
}
