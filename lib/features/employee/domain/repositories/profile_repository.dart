import '../models/employee_profile_model.dart';

abstract class ProfileRepository {
  Future<EmployeeProfileModel> getProfile();
  Future<EmployeeProfileModel> updateContactInfo(ContactInfo contact, EmergencyContact emergency);
}
