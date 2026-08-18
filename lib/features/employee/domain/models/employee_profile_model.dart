class EmploymentDetails {
  final String employeeId;
  final String designation;
  final String department;
  final String reportingManager;
  final String dateOfJoining;
  final String employmentType;
  final String workMode;

  const EmploymentDetails({
    required this.employeeId,
    required this.designation,
    required this.department,
    required this.reportingManager,
    required this.dateOfJoining,
    required this.employmentType,
    required this.workMode,
  });
}

class ContactInfo {
  final String workEmail;
  final String phoneNumber;
  final String personalEmail;
  final String currentAddress;

  const ContactInfo({
    required this.workEmail,
    required this.phoneNumber,
    required this.personalEmail,
    required this.currentAddress,
  });

  ContactInfo copyWith({
    String? workEmail,
    String? phoneNumber,
    String? personalEmail,
    String? currentAddress,
  }) {
    return ContactInfo(
      workEmail: workEmail ?? this.workEmail,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      personalEmail: personalEmail ?? this.personalEmail,
      currentAddress: currentAddress ?? this.currentAddress,
    );
  }
}

class EmergencyContact {
  final String name;
  final String phone;
  final String relationship;

  const EmergencyContact({
    required this.name,
    required this.phone,
    required this.relationship,
  });

  EmergencyContact copyWith({
    String? name,
    String? phone,
    String? relationship,
  }) {
    return EmergencyContact(
      name: name ?? this.name,
      phone: phone ?? this.phone,
      relationship: relationship ?? this.relationship,
    );
  }
}

class BankStatutoryInfo {
  final String disbursementBank;
  final String maskedAccountNumber;
  final String ifscCode;
  final String maskedPanNumber;
  final String maskedUanNumber;

  const BankStatutoryInfo({
    required this.disbursementBank,
    required this.maskedAccountNumber,
    required this.ifscCode,
    required this.maskedPanNumber,
    required this.maskedUanNumber,
  });
}

class HardwareAsset {
  final String id;
  final String assetName;
  final String assetTag;
  final String category;
  final String serialNumber;

  const HardwareAsset({
    required this.id,
    required this.assetName,
    required this.assetTag,
    required this.category,
    required this.serialNumber,
  });
}

class EmployeeProfileModel {
  final String id;
  final String fullName;
  final String initials;
  final String? avatarUrl;
  final String branchLocation;
  final EmploymentDetails employment;
  final ContactInfo contact;
  final EmergencyContact emergencyContact;
  final BankStatutoryInfo bankStatutory;
  final List<HardwareAsset> hardwareAssets;

  const EmployeeProfileModel({
    required this.id,
    required this.fullName,
    required this.initials,
    this.avatarUrl,
    required this.branchLocation,
    required this.employment,
    required this.contact,
    required this.emergencyContact,
    required this.bankStatutory,
    required this.hardwareAssets,
  });

  EmployeeProfileModel copyWith({
    String? fullName,
    String? initials,
    String? avatarUrl,
    String? branchLocation,
    EmploymentDetails? employment,
    ContactInfo? contact,
    EmergencyContact? emergencyContact,
    BankStatutoryInfo? bankStatutory,
    List<HardwareAsset>? hardwareAssets,
  }) {
    return EmployeeProfileModel(
      id: id,
      fullName: fullName ?? this.fullName,
      initials: initials ?? this.initials,
      avatarUrl: avatarUrl ?? this.avatarUrl,
      branchLocation: branchLocation ?? this.branchLocation,
      employment: employment ?? this.employment,
      contact: contact ?? this.contact,
      emergencyContact: emergencyContact ?? this.emergencyContact,
      bankStatutory: bankStatutory ?? this.bankStatutory,
      hardwareAssets: hardwareAssets ?? this.hardwareAssets,
    );
  }
}
