import 'package:hrms_app/features/employee/domain/models/employee_profile_model.dart';
import 'package:hrms_app/features/employee/domain/repositories/profile_repository.dart';

class MockProfileRepository implements ProfileRepository {
  EmployeeProfileModel _profile = const EmployeeProfileModel(
    id: 'emp-001',
    fullName: 'Arun Kumar',
    initials: 'AK',
    branchLocation: 'HQ Office • Bengaluru',
    employment: EmploymentDetails(
      employeeId: 'JCS-EMP-001',
      designation: 'Senior Product Engineer',
      department: 'Engineering & DevOps',
      reportingManager: 'Rajesh Kumar (Engineering Manager)',
      dateOfJoining: '15 Jan 2022',
      employmentType: 'Full-Time Permanent',
      workMode: 'Hybrid (3 Days Office / 2 Days WFH)',
    ),
    contact: ContactInfo(
      workEmail: 'arun.sharma@joycorp.in',
      phoneNumber: '+91 98765 43210',
      personalEmail: 'arun.sharma.dev@gmail.com',
      currentAddress: '302, Palm Heights, Indiranagar 100ft Road, Bengaluru, KA 560038',
    ),
    emergencyContact: EmergencyContact(
      name: 'Sunita Sharma',
      phone: '+91 98112 33445',
      relationship: 'Spouse',
    ),
    bankStatutory: BankStatutoryInfo(
      disbursementBank: 'HDFC Bank Ltd',
      maskedAccountNumber: '••••••••4492',
      ifscCode: 'HDFC0001234',
      maskedPanNumber: '•••••1234A',
      maskedUanNumber: '••••••••5678',
    ),
    hardwareAssets: [
      HardwareAsset(
        id: 'asset-01',
        assetName: 'MacBook Pro 16" (M2 Max, 32GB)',
        assetTag: 'JCS-IT-2023-088',
        category: 'Laptop',
        serialNumber: 'C02GX000MD6M',
      ),
      HardwareAsset(
        id: 'asset-02',
        assetName: 'Dell UltraSharp 27" 4K Monitor',
        assetTag: 'JCS-IT-2023-142',
        category: 'Peripheral',
        serialNumber: 'CN-0V1234-74261',
      ),
    ],
  );

  @override
  Future<EmployeeProfileModel> getProfile() async {
    await Future.delayed(const Duration(milliseconds: 300));
    return _profile;
  }

  @override
  Future<EmployeeProfileModel> updateContactInfo(ContactInfo contact, EmergencyContact emergency) async {
    await Future.delayed(const Duration(milliseconds: 400));
    _profile = _profile.copyWith(
      contact: contact,
      emergencyContact: emergency,
    );
    return _profile;
  }
}
