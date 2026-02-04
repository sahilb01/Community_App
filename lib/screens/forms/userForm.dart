import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';

class FamilyDetailsForm extends StatefulWidget {
  const FamilyDetailsForm({super.key});

  @override
  _FamilyDetailsFormState createState() => _FamilyDetailsFormState();
}

class _FamilyDetailsFormState extends State<FamilyDetailsForm> {
  final _formKey = GlobalKey<FormState>();

  // List of cities for the dropdown
  List<String> cities = [
    'ANAND',
    'VASAD',
    'V V NAGAR',
    'ANKLAV',
    'CHIKHODRA',
    'KARAMSAD',
    'TARAPUR',
    'BORSAD'
  ];
  List<String> relationship = [
    'Wife',
    'Father',
    'Mother',
    'Son',
    'Daughter',
    'Brother',
    'Sister',
    'Grandson',
    'Granddaughter',
    'Daughter-in-law',
    'Sister-in-law',
    'Nephew',
    'Niece'
  ];

  List<String> bloodGroups = ['O+', 'O-', 'A+', 'A-', 'B+', 'B-', 'AB+', 'AB-'];

  // Variables to hold selected city and blood group
  String? selectedCity;
  String? selectedrelationship;
  String? selectedBloodGroup;
  String? selectedMemberBloodGroup;
  bool isMarried = false;
  bool isMemberMarried = false;
  bool isAddingFamilyMember = false;

  // Controllers for form fields
  final TextEditingController headOfFamilyController = TextEditingController();
  final TextEditingController headContactController = TextEditingController();
  final TextEditingController addressController = TextEditingController();
  final TextEditingController nativePlaceController = TextEditingController();
  final TextEditingController headDOBController = TextEditingController();
  final TextEditingController headEducationController = TextEditingController();
  final TextEditingController headProfessionController =
      TextEditingController();
  final TextEditingController headMarriageDateController =
      TextEditingController();
  final TextEditingController headProfessionalAddressController =
      TextEditingController();

  // Controllers for family members
  final TextEditingController relationController = TextEditingController();
  final TextEditingController memberNameController = TextEditingController();
  final TextEditingController memberDOBController = TextEditingController();
  final TextEditingController memberContactController = TextEditingController();
  final TextEditingController memberEducationController =
      TextEditingController();
  final TextEditingController memberMarriageDateController =
      TextEditingController();
  final TextEditingController memberProfessionController =
      TextEditingController();

  // List to store family members
  List<Map<String, String>> familyMembers = [];

  // Function to add a family member to the list
  void addFamilyMember() {
    if (selectedrelationship != null && memberNameController.text.isNotEmpty) {
      setState(() {
        familyMembers.add({
          'name': memberNameController.text,
          'relation': selectedrelationship ?? '',
          'dob': memberDOBController.text,
          'contact': memberContactController.text,
          'education': memberEducationController.text,
          'marriage_date': memberMarriageDateController.text,
          'profession': memberProfessionController.text,
          'bloodGroup': selectedMemberBloodGroup ?? '',
        });

        // Clear input fields after adding a member
        relationController.clear();
        memberNameController.clear();
        memberDOBController.clear();
        memberContactController.clear();
        memberEducationController.clear();
        selectedrelationship = null;
        selectedMemberBloodGroup = null;
        isMemberMarried = false;
        isAddingFamilyMember = false;
      });
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
            content: Text('Relation and Name are required for family member')),
      );
    }
  }

  void saveDataToFirestore() async {
    if (_formKey.currentState!.validate() && selectedCity != null) {
      try {
        // Show loading indicator
        showDialog(
          context: context,
          barrierDismissible: false,
          builder: (BuildContext context) {
            return Center(child: CircularProgressIndicator());
          },
        );

        // Prepare family details data
        Map<String, dynamic> familyDetails = {
          'area': selectedCity, // Store the selected city as Area field
          'headOfFamily': headOfFamilyController.text,
          'contact': headContactController.text,
          'address': addressController.text,
          'nativePlace': nativePlaceController.text,
          'dob': headDOBController.text,
          'education': headEducationController.text,
          'profession': headProfessionController.text,
          'professionalAddress': headProfessionalAddressController.text,
          'marriage_date': isMarried ? headMarriageDateController.text : null,
          'bloodGroup': selectedBloodGroup,
          // 'isMarried': isMarried,
          'familyMembers': familyMembers
              .map((member) => {
                    'name': member['name'],
                    'relation': member['relation'],
                    'dob': member['dob'],
                    'contact': member['contact'],
                    'education': member['education'],
                    'marriage_date': member['marriage_date'],
                    'profession': member['profession'],
                    'bloodGroup': member['bloodGroup'],
                  })
              .toList(),
        };

        // Add document with auto-generated ID to Area collection
        await FirebaseFirestore.instance.collection('Area').add(familyDetails);

        // Close loading indicator
        Navigator.pop(context);

        // Show success message
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Family details added successfully!'),
            backgroundColor: Colors.green,
          ),
        );

        // Reset form
        _resetForm();
      } catch (error) {
        // Close loading indicator
        Navigator.pop(context);

        // Show error message
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: ${error.toString()}'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Please fill all required fields'),
          backgroundColor: Colors.orange,
        ),
      );
    }
  }

// Helper method to reset the form
  void _resetForm() {
    setState(() {
      _formKey.currentState?.reset();
      headOfFamilyController.clear();
      headContactController.clear();
      addressController.clear();
      nativePlaceController.clear();
      headDOBController.clear();
      headEducationController.clear();
      headProfessionController.clear();
      headProfessionalAddressController.clear();
      headMarriageDateController.clear();
      selectedCity = null;
      selectedBloodGroup = null;
      selectedMemberBloodGroup = null;
      selectedrelationship = null;
      isMarried = false;
      isMemberMarried = false;
      isAddingFamilyMember = false;
      familyMembers.clear();
    });
  }

  // Function to select a date
  Future<void> _selectDate(
      BuildContext context, TextEditingController controller) async {
    DateTime? pickedDate = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(1900),
      lastDate: DateTime.now(),
    );

    String formattedDate = DateFormat('dd-MM-yyyy').format(pickedDate!);
    setState(() {
      controller.text = formattedDate;
    });
  }

  void addFamilyButton() {
    setState(() {
      isAddingFamilyMember = true;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Family Details Form')),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Section: City and Head of Family Details
                Text('Enter the Family Information',
                    style:
                        TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),

                SizedBox(height: 15),
                DropdownButtonFormField<String>(
                  value: selectedCity,
                  decoration: InputDecoration(
                      labelText: 'Select City', border: OutlineInputBorder()),
                  items: cities.map((String city) {
                    return DropdownMenuItem<String>(
                      value: city,
                      child: Text(city),
                    );
                  }).toList(),
                  onChanged: (String? newValue) {
                    setState(() {
                      selectedCity = newValue;
                    });
                  },
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Please select a city';
                    }
                    return null;
                  },
                ),

                SizedBox(height: 15),
                TextFormField(
                  controller: headOfFamilyController,
                  decoration: InputDecoration(
                    labelText: 'Head of Family',
                    border: OutlineInputBorder(),
                  ),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Please enter the head of family';
                    }
                    return null;
                  },
                ),

                SizedBox(height: 15),
                TextFormField(
                  controller: headContactController,
                  decoration: InputDecoration(
                    labelText: 'Contact',
                    border: OutlineInputBorder(),
                  ),
                  keyboardType: TextInputType.number,
                  maxLength: 10,
                  inputFormatters: <TextInputFormatter>[
                    FilteringTextInputFormatter.digitsOnly,
                  ],
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Phone Number is required';
                    } else if (value.length != 10) {
                      return 'Phone Number must be exactly 10 digits';
                    }
                    return null;
                  },
                ),

                SizedBox(height: 15),
                TextFormField(
                  controller: nativePlaceController,
                  decoration: InputDecoration(
                    labelText: 'Native Place',
                    border: OutlineInputBorder(),
                  ),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Native Place is required';
                    }
                    return null;
                  },
                ),

                SizedBox(height: 15),
                TextFormField(
                  controller: addressController,
                  decoration: InputDecoration(
                    labelText: 'Address',
                    border: OutlineInputBorder(),
                  ),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Address is required';
                    }
                    return null;
                  },
                ),

                SizedBox(height: 15),
                TextFormField(
                  controller: headDOBController,
                  readOnly: true,
                  decoration: InputDecoration(
                    labelText: 'Date of Birth',
                    suffixIcon: IconButton(
                      icon: Icon(Icons.calendar_today),
                      onPressed: () => _selectDate(context, headDOBController),
                    ),
                    border: OutlineInputBorder(),
                  ),
                ),

                SizedBox(height: 15),
                DropdownButtonFormField<String>(
                  value: selectedBloodGroup,
                  decoration: InputDecoration(
                    labelText: 'Blood Group',
                    border: OutlineInputBorder(),
                  ),
                  items: bloodGroups.map((String group) {
                    return DropdownMenuItem<String>(
                      value: group,
                      child: Text(group),
                    );
                  }).toList(),
                  onChanged: (String? newValue) {
                    setState(() {
                      selectedBloodGroup = newValue;
                    });
                  },
                ),

                SizedBox(height: 15),
                TextFormField(
                  controller: headEducationController,
                  decoration: InputDecoration(
                    labelText: 'Education',
                    border: OutlineInputBorder(),
                  ),
                ),

                SizedBox(height: 15),
                Text(
                  "Are you married?",
                  style: TextStyle(fontSize: 16.0),
                ),
                Switch(
                  value: isMarried,
                  onChanged: (value) {
                    setState(() {
                      isMarried = value;
                      if (!isMarried) {
                        headMarriageDateController
                            .clear(); // Clear the date if not married
                      }
                    });
                  },
                ),

                SizedBox(height: 15),
                if (isMarried)
                  TextFormField(
                    controller: headMarriageDateController,
                    readOnly: true,
                    decoration: InputDecoration(
                      labelText: 'Marriage Date',
                      suffixIcon: IconButton(
                        icon: Icon(Icons.calendar_today),
                        onPressed: () =>
                            _selectDate(context, headMarriageDateController),
                      ),
                      border: OutlineInputBorder(),
                    ),
                  ),

                SizedBox(height: 15),
                TextFormField(
                  controller: headProfessionController,
                  decoration: InputDecoration(
                    labelText: 'Profession',
                    border: OutlineInputBorder(),
                  ),
                ),

                SizedBox(height: 15),
                TextFormField(
                  controller: headProfessionalAddressController,
                  decoration: InputDecoration(
                    labelText: 'Professional Address',
                    border: OutlineInputBorder(),
                  ),
                ),
                SizedBox(height: 30),

                ElevatedButton(
                  onPressed: addFamilyButton,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color.fromARGB(255, 21, 244, 225),
                  ),
                  child: Text(
                    'Add Family Member',
                    style: TextStyle(
                      color: Colors.black,
                    ),
                  ),
                ),

                SizedBox(height: 20),

                if (isAddingFamilyMember) ...[
                  // Section: Family Member Information
                  Text('Add Family Member',
                      style:
                          TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  SizedBox(height: 15),
                  DropdownButtonFormField<String>(
                    value: selectedrelationship,
                    decoration: InputDecoration(
                      labelText: 'Relation',
                      border: OutlineInputBorder(),
                    ),
                    items: relationship.map((String relation) {
                      return DropdownMenuItem<String>(
                        value: relation,
                        child: Text(relation),
                      );
                    }).toList(),
                    onChanged: (String? newValue) {
                      setState(() {
                        selectedrelationship = newValue;
                      });
                    },
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Relation is required';
                      }
                      return null;
                    },
                  ),

                  SizedBox(height: 20),
                  TextFormField(
                    controller: memberNameController,
                    decoration: InputDecoration(
                      labelText: 'Family Member\'s Name',
                      border: OutlineInputBorder(),
                    ),
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Relation is required';
                      }
                      return null;
                    },
                  ),
                  SizedBox(height: 15),

                  TextFormField(
                    controller: memberDOBController,
                    readOnly: true,
                    decoration: InputDecoration(
                      labelText: 'Family Member Date of Birth',
                      suffixIcon: IconButton(
                        icon: Icon(Icons.calendar_today),
                        onPressed: () =>
                            _selectDate(context, memberDOBController),
                      ),
                      border: OutlineInputBorder(),
                    ),
                  ),
                  SizedBox(height: 15),

                  TextFormField(
                    controller: memberContactController,
                    decoration: InputDecoration(
                      labelText: 'Family members contact',
                      border: OutlineInputBorder(),
                    ),
                    keyboardType: TextInputType.number,
                    maxLength: 10,
                    inputFormatters: <TextInputFormatter>[
                      FilteringTextInputFormatter.digitsOnly,
                    ],
                  ),
                  SizedBox(height: 15),

                  DropdownButtonFormField<String>(
                    value: selectedMemberBloodGroup,
                    decoration: InputDecoration(
                      labelText: 'Blood Group',
                      border: OutlineInputBorder(),
                    ),
                    items: bloodGroups.map((String group) {
                      return DropdownMenuItem<String>(
                        value: group,
                        child: Text(group),
                      );
                    }).toList(),
                    onChanged: (String? newValue) {
                      setState(() {
                        selectedMemberBloodGroup = newValue;
                      });
                    },
                  ),
                  SizedBox(height: 15),

                  TextFormField(
                    controller: memberEducationController,
                    decoration: InputDecoration(
                      labelText: 'Education',
                      border: OutlineInputBorder(),
                    ),
                  ),

                  SizedBox(height: 15),
                  Text(
                    "Are you married?",
                    style: TextStyle(fontSize: 16.0),
                  ),
                  Switch(
                    value: isMemberMarried,
                    onChanged: (value) {
                      setState(() {
                        isMemberMarried = value;
                        if (!isMemberMarried) {
                          memberMarriageDateController
                              .clear(); // Clear the date if not married
                        }
                      });
                    },
                  ),

                  SizedBox(height: 15),
                  if (isMemberMarried)
                    TextFormField(
                      controller: memberMarriageDateController,
                      readOnly: true,
                      decoration: InputDecoration(
                        labelText: 'Marriage Date',
                        suffixIcon: IconButton(
                          icon: Icon(Icons.calendar_today),
                          onPressed: () => _selectDate(
                              context, memberMarriageDateController),
                        ),
                        border: OutlineInputBorder(),
                      ),
                    ),

                  ElevatedButton(
                    onPressed: addFamilyMember,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color.fromARGB(255, 0, 156, 146),
                    ),
                    child: Text(
                      'Submit Member Details',
                      style: TextStyle(
                        color: Colors.black,
                      ),
                    ),
                  ),
                  SizedBox(height: 10),

                  ElevatedButton(
                    onPressed: () {
                      // Reset the process when the user clicks 'Cancel'
                      setState(() {
                        isAddingFamilyMember = false;

                        // Clear all the form fields
                        relationController.clear();
                        memberNameController.clear();
                        memberDOBController.clear();
                        memberContactController.clear();
                        memberEducationController.clear();
                        selectedrelationship = null;
                        selectedMemberBloodGroup = null;
                        isMemberMarried = false;
                      });
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color.fromARGB(255, 235, 54, 41),
                    ),
                    child: Text(
                      'Cancel adding Member',
                      style: TextStyle(
                        color: Colors.black,
                      ),
                    ),
                  ),
                  SizedBox(height: 20),
                ],
                ElevatedButton(
                  onPressed: saveDataToFirestore,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color.fromARGB(255, 0, 210, 130),
                  ),
                  child: Text(
                    'Submit',
                    style: TextStyle(
                      color: Colors.black,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
