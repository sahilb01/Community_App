class FamilyModel {
  String area;
  String headOfFamily;
  String contact;
  String address;
  String nativePlace;
  String dob;
  String education;
  String profession;
  String professionalAddress;
  String marriageDate;
  String bloodGroup;
  List<FamilyMember> familyMembers;
  


  FamilyModel({
    required this.area,
    required this.headOfFamily,
    required this.contact,
    required this.address,
    required this.nativePlace,
    required this.dob,
    required this.education,
    required this.profession,
    required this.professionalAddress,
    required this.marriageDate,
    required this.bloodGroup,
    required this.familyMembers,
    
  });

  Map<String, dynamic> toMap() {
    return {
      'area': area,
      'headOfFamily': headOfFamily,
      'contact': contact,
      'address': address,
      'nativePlace': nativePlace,
      'dob': dob,
      'education': education,
      'profession': profession,
      'professionalAddress': professionalAddress,
      'marriage_date': marriageDate,
      'familyMembers': familyMembers.map((member) => member.toMap()).toList(),
      'bloodGroup': bloodGroup,
    };
  }

  factory FamilyModel.fromMap(Map<String, dynamic> map) {
    return FamilyModel(
      area: map['city'] ?? '',
      headOfFamily: map['headOfFamily'] ?? '',
      contact: map['contact'] ?? '',
      address: map['address'] ?? '',
      nativePlace: map['nativePlace'] ?? '',
      dob: map['dob'].toString(),
      education: map['education'] ?? '',
      profession: map['profession'] ?? '',
      professionalAddress: map['professionalAddress'] ?? '',
      marriageDate: map['marriage_date'] ?? '',
      familyMembers: (map['familyMembers'] as List<dynamic>)
          .map((member) => FamilyMember.fromMap(member))
          .toList(),
      bloodGroup: map['bloodGroup'] ?? '', 
    );
  }
}

class FamilyMember {
  String name;
  String relation;
  String dob;
  String contact;
  String education;
  String marriageDate;
  String profession;
  String bloodGroup;

  FamilyMember({
    required this.name,
    required this.relation,
    required this.dob,
    required this.contact,
    required this.education,
    required this.marriageDate,
    required this.profession,
    required this.bloodGroup,
  });

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'relation': relation,
      'dob': dob,
      'contact': contact,
      'education': education,
      'marriage_date': marriageDate,
      'profession': profession,
      'bloodGroup': bloodGroup,
    };
  }

  factory FamilyMember.fromMap(Map<String, dynamic> map) {
    return FamilyMember(
      name: map['name'] ?? '',
      relation: map['relation'] ?? '',
      dob: map['dob'] ?? '',
      contact: map['contact'] ?? '',
      education: map['education'] ?? '',
      marriageDate: map['marriage_date'] ?? '',
      profession: map['profession'] ?? '',
      bloodGroup: map['bloodGroup'] ?? '',
    );
  }
}
