import 'package:hrms_app/features/communication/domain/models/communication_model.dart';
import 'package:hrms_app/features/communication/domain/repositories/communication_repository.dart';

class MockCommunicationRepository implements CommunicationRepository {
  List<CommunicationItem> _items = [
    const CommunicationItem(
      id: 'comm-01',
      category: CommunicationCategory.policy,
      priority: 'Important',
      title: 'Updated Hybrid Work & Remote Allowance Policy 2026',
      summary: 'Effective March 1st, 2026: Official revision to monthly internet/home office reimbursements and core office presence days.',
      content: '''Dear Team,

We are pleased to publish the revised Hybrid Work & Remote Allowance Policy for FY 2026-27.

Key Policy Highlights:
1. Core Office Presence: 3 days per week required for all full-time engineering and operations teams.
2. Remote Allowance: Monthly internet and workstation stipend increased to \$150/month.
3. Flexible Hours: Core collaboration hours are set between 10:00 AM and 4:00 PM IST.

Please acknowledge that you have read and understood this policy update below.

Regards,
Sneha Reddy
Director - Human Resources''',
      authorName: 'Sneha Reddy (HR Director)',
      publishedDate: 'Today • 09:30 AM',
      isUnread: true,
      requiresAcknowledgement: true,
      isAcknowledged: false,
      attachmentName: 'Hybrid_Work_Policy_v2.6.pdf',
    ),
    const CommunicationItem(
      id: 'comm-02',
      category: CommunicationCategory.circular,
      priority: 'Normal',
      title: 'Annual Health Check-Up Drive & Diagnostic Camps',
      summary: 'Free annual health checkup camp for all employees and dependants at HQ campus on Feb 25-27.',
      content: '''All Employees,

Joy Corporate Solutions is organizing its Annual Preventive Health Check-up Drive.

Dates: Feb 25 - Feb 27, 2026
Location: HQ Campus 4th Floor Wellness Clinic

Services Included:
- Comprehensive Blood Suite & Lipid Profile
- Ophthalmological & Dental Screening
- Fitness & BMI Consultation

Registration link will be shared via calendar invitation.''',
      authorName: 'Corporate Wellness Cell',
      publishedDate: 'Yesterday • 04:15 PM',
      isUnread: true,
      requiresAcknowledgement: false,
    ),
    const CommunicationItem(
      id: 'comm-03',
      category: CommunicationCategory.memo,
      priority: 'Normal',
      title: 'Q1 All-Hands Townhall & Innovation Awards',
      summary: 'Join us live on Teams for executive updates, quarterly financial highlights, and product awards broadcast.',
      content: '''Team,

Please join the Executive Leadership Team for our Q1 Townhall.

Agenda:
- Q1 Financial Results & Business Performance
- Product Roadmap Updates (WorkforceOS Mobile 2.0)
- Peer Recognition & Innovation Awards

Broadcast Link: https://teams.microsoft.com/l/meetup-join/q1-townhall''',
      authorName: 'Executive Office',
      publishedDate: '12 Feb 2026',
      isUnread: false,
    ),
    const CommunicationItem(
      id: 'comm-04',
      category: CommunicationCategory.general,
      priority: 'Normal',
      title: 'Office Parking & Electric Vehicle Charging Guidelines',
      summary: 'New EV charging bays installed in Basement Level 2. Please register your EV vehicle tag with Security.',
      content: '''Facilities Notice:

6 new EV Charging stations are now active in Basement B2.

Please register your EV vehicle with Facilities Management to receive access RFID tags.''',
      authorName: 'Facilities & Workplace Mgmt',
      publishedDate: '08 Feb 2026',
      isUnread: false,
    ),
  ];

  @override
  Future<List<CommunicationItem>> getCommunicationFeed() async {
    await Future.delayed(const Duration(milliseconds: 200));
    return List.from(_items);
  }

  @override
  Future<void> markAsRead(String id) async {
    await Future.delayed(const Duration(milliseconds: 100));
    _items = _items.map((item) {
      if (item.id == id) {
        return item.copyWith(isUnread: false);
      }
      return item;
    }).toList();
  }

  @override
  Future<void> acknowledgeAnnouncement(String id) async {
    await Future.delayed(const Duration(milliseconds: 200));
    _items = _items.map((item) {
      if (item.id == id) {
        return item.copyWith(isUnread: false, isAcknowledged: true);
      }
      return item;
    }).toList();
  }
}
