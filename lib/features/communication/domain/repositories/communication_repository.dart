import '../models/communication_model.dart';

abstract class CommunicationRepository {
  Future<List<CommunicationItem>> getCommunicationFeed();
  Future<void> markAsRead(String id);
  Future<void> acknowledgeAnnouncement(String id);
}
