import 'package:greenyapp/apps/web_admin/features/chat/data/models/admin_conversation_overview.dart';
import 'package:greenyapp/apps/web_admin/features/dashboard/data/models/dashboard_alert_overview.dart';
import 'package:greenyapp/apps/web_admin/features/dashboard/data/models/dashboard_room_overview.dart';
import 'package:greenyapp/apps/web_admin/features/dashboard/data/models/dashboard_summary.dart';

abstract class DashboardRepository {
  Future<DashboardSummary> getSummary();
  Future<List<DashboardRoomOverview>> getRoomsOverview();
  Future<List<DashboardAlertOverview>> getActiveAlerts({int limit});
  Future<List<AdminConversationOverview>> getRecentChats({int limit});
}
