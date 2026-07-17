enum UserRole { person, guardian }

class AppUser {
  final String uid;
  final String name;
  final UserRole role;
  final String id;
  final int age;
  final String phone;
  final String emergencyContact;
  final String linkedPersonLabel;
  final String linkedPersonName;
  final String linkedPersonPhone;
  final String address;
  final String pin;
  final String pairingCode;      
  final String linkedGuardianId; 

  const AppUser({
    this.uid = '',
    required this.name,
    required this.role,
    required this.id,
    required this.age,
    required this.phone,
    required this.emergencyContact,
    required this.linkedPersonLabel,
    required this.linkedPersonName,
    this.linkedPersonPhone = '',
    required this.address,
    required this.pin,
    this.pairingCode = '',
    this.linkedGuardianId = '',
  });

  AppUser copyWith({
    String? uid, String? pin, String? name, int? age, String? phone,
    String? emergencyContact, String? address,
    String? linkedPersonName, String? linkedPersonPhone,
    String? pairingCode, String? linkedGuardianId,
  }) {
    return AppUser(
      uid: uid ?? this.uid,
      name: name ?? this.name,
      role: role,
      id: id,
      age: age ?? this.age,
      phone: phone ?? this.phone,
      emergencyContact: emergencyContact ?? this.emergencyContact,
      linkedPersonLabel: linkedPersonLabel,
      linkedPersonName: linkedPersonName ?? this.linkedPersonName,
      linkedPersonPhone: linkedPersonPhone ?? this.linkedPersonPhone,
      address: address ?? this.address,
      pin: pin ?? this.pin,
      pairingCode: pairingCode ?? this.pairingCode,
      linkedGuardianId: linkedGuardianId ?? this.linkedGuardianId,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'uid': uid,
      'name': name,
      'role': role == UserRole.person ? 'person' : 'guardian',
      'id': id,
      'age': age,
      'phone': phone,
      'emergencyContact': emergencyContact,
      'linkedPersonLabel': linkedPersonLabel,
      'linkedPersonName': linkedPersonName,
      'linkedPersonPhone': linkedPersonPhone,
      'address': address,
      'pin': pin,
      'pairingCode': pairingCode,
      'linkedGuardianId': linkedGuardianId,
    };
  }

  factory AppUser.fromMap(Map<String, dynamic> map) {
    return AppUser(
      uid: map['uid'] ?? '',
      name: map['name'] ?? '',
      role: map['role'] == 'guardian' ? UserRole.guardian : UserRole.person,
      id: map['id'] ?? '',
      age: map['age'] ?? 0,
      phone: map['phone'] ?? '',
      emergencyContact: map['emergencyContact'] ?? '',
      linkedPersonLabel: map['linkedPersonLabel'] ?? '',
      linkedPersonName: map['linkedPersonName'] ?? '',
      linkedPersonPhone: map['linkedPersonPhone'] ?? '',
      address: map['address'] ?? '',
      pin: map['pin'] ?? '',
      pairingCode: map['pairingCode'] ?? '',
      linkedGuardianId: map['linkedGuardianId'] ?? '',
    );
  }
}
