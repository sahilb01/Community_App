import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';

class UpdateFamilyMemberForm extends StatefulWidget {
  final String headDocId; // Head document ID
  final Map<String, dynamic> familyMember;
  final String
      familyMemberKey; // Unique identifier for the family member (index or key)

  const UpdateFamilyMemberForm({
    super.key,
    required this.headDocId,
    required this.familyMember,
    required this.familyMemberKey,
  });

  @override
  _UpdateFamilyMemberFormState createState() => _UpdateFamilyMemberFormState();
}

class _UpdateFamilyMemberFormState extends State<UpdateFamilyMemberForm> {
  final _formKey = GlobalKey<FormState>();

  // Controllers for family member details
  TextEditingController nameController = TextEditingController();
  TextEditingController dobController = TextEditingController();
  TextEditingController contactController = TextEditingController();
  TextEditingController educationController = TextEditingController();
  TextEditingController professionController = TextEditingController();
  TextEditingController marriageDateController = TextEditingController();
  TextEditingController bloodGroupController = TextEditingController();

  // Dropdown options and selected values
  List<String> relations = [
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

  String? selectedMemberRelation;
  String? selectedMemberBloodGroup;

  @override
  void initState() {
    super.initState();
    // Initialize controllers with existing family member details
    nameController.text = widget.familyMember['name'] ?? '';
    dobController.text = widget.familyMember['dob'] ?? '';
    contactController.text = widget.familyMember['contact'] ?? '';
    educationController.text = widget.familyMember['education'] ?? '';
    professionController.text = widget.familyMember['profession'] ?? '';
    marriageDateController.text = widget.familyMember['marriage_date'] ?? '';
    bloodGroupController.text = widget.familyMember['bloodGroup'] ?? '';

    // Initialize dropdown values with existing data
    selectedMemberRelation = widget.familyMember['relation'];
    selectedMemberBloodGroup =
        bloodGroupController.text.isEmpty ? null : bloodGroupController.text;

    // Assert to check if document IDs are correctly passed
    assert(widget.headDocId.isNotEmpty, 'Head document ID is empty!');
  }

  @override
  void dispose() {
    nameController.dispose();
    dobController.dispose();
    contactController.dispose();
    educationController.dispose();
    professionController.dispose();
    marriageDateController.dispose();
    bloodGroupController.dispose();
    super.dispose();
  }

  // Function to update family member details in Firestore
  Future<void> _updateFamilyMember() async {
    if (_formKey.currentState!.validate()) {
      setState(() {
        // Start loading state
      });

      try {
        // Check if areaDocId and headDocId are not empty
        if (widget.headDocId.isEmpty) {
          throw 'Invalid document path: AreaDocId or HeadDocId is empty';
        }

        // Prepare the updated family member data
        Map<String, dynamic> updatedFamilyMember = {
          'name': nameController.text,
          'relation': selectedMemberRelation,
          'dob': dobController.text,
          'contact': contactController.text,
          'education': educationController.text,
          'profession': professionController.text,
          'marriage_date': marriageDateController.text,
          'bloodGroup': selectedMemberBloodGroup,
        };

        // Get Firestore instance
        FirebaseFirestore firestore = FirebaseFirestore.instance;

        // Reference to the HeadName document
        DocumentReference headDocRef = firestore
            .collection('Area')
            .doc(widget.headDocId); // Ensure headDocId is correct

        // Update the familyMembers map for the specific family member using its key
        await headDocRef.update({
          'familyMembers.${widget.familyMemberKey}': updatedFamilyMember,
        });

        // Show success message
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
              content: Text('Family member details updated successfully!')),
        );

        // Pop back to the previous screen
        Navigator.pop(context);
      } catch (e) {
        // Handle errors
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error updating family member: $e')),
        );
      } finally {
        setState(() {
          // End loading state
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Update Family Member Details'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              // Name Field
              TextFormField(
                controller: nameController,
                decoration: const InputDecoration(labelText: 'Name'),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter the name';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 15),

              // Dropdown for Relation
              DropdownButtonFormField<String>(
                value: selectedMemberRelation,
                decoration: const InputDecoration(labelText: 'Relation'),
                items: relations.map((String relation) {
                  return DropdownMenuItem<String>(
                    value: relation,
                    child: Text(relation),
                  );
                }).toList(),
                onChanged: (newValue) {
                  setState(() {
                    selectedMemberRelation = newValue;
                  });
                },
                validator: (value) {
                  if (value == null) {
                    return 'Please select a relation';
                  }
                  return null;
                },
              ),

              const SizedBox(height: 15),

              // Date of Birth
              TextFormField(
                controller: dobController,
                decoration: const InputDecoration(labelText: 'Date of Birth'),
                readOnly: true,
                onTap: () async {
                  // Date picker for DOB
                  DateTime? pickedDate = await showDatePicker(
                    context: context,
                    initialDate: DateTime.now(),
                    firstDate: DateTime(1900),
                    lastDate: DateTime.now(),
                  );
                  setState(() {
                    dobController.text =
                        DateFormat('dd/MM/yyyy').format(pickedDate!);
                  });
                },
              ),

              const SizedBox(height: 15),

              // Contact Field
              TextFormField(
                controller: contactController,
                decoration: const InputDecoration(labelText: 'Contact'),
                keyboardType: TextInputType.number,
                maxLength: 10,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter a contact number';
                  } else if (value.length != 10) {
                    return 'Contact number must be 10 digits';
                  }
                  return null;
                },
              ),

              const SizedBox(height: 15),

              // Other Fields
              TextFormField(
                controller: educationController,
                decoration: const InputDecoration(labelText: 'Education'),
              ),
              const SizedBox(height: 15),
              TextFormField(
                controller: professionController,
                decoration: const InputDecoration(labelText: 'Profession'),
              ),
              const SizedBox(height: 15),

              // Marriage Date Field
              TextFormField(
                controller: marriageDateController,
                decoration: const InputDecoration(labelText: 'Marriage Date'),
                readOnly: true,
                onTap: () async {
                  // Date picker for marriage date
                  DateTime? pickedDate = await showDatePicker(
                    context: context,
                    initialDate: DateTime.now(),
                    firstDate: DateTime(1900),
                    lastDate: DateTime.now(),
                  );
                  setState(() {
                    marriageDateController.text =
                        DateFormat('dd/MM/yyyy').format(pickedDate!);
                  });
                },
              ),
              const SizedBox(height: 15),

              // Dropdown for Blood Group
              DropdownButtonFormField<String>(
                value: selectedMemberBloodGroup,
                decoration: const InputDecoration(labelText: 'Blood Group'),
                items: bloodGroups.map((String bloodGroup) {
                  return DropdownMenuItem<String>(
                    value: bloodGroup,
                    child: Text(bloodGroup),
                  );
                }).toList(),
                onChanged: (newValue) {
                  setState(() {
                    selectedMemberBloodGroup = newValue;
                    bloodGroupController.text = newValue!;
                  });
                },
              ),

              const SizedBox(height: 30),

              // Submit Button
              ElevatedButton(
                onPressed: _updateFamilyMember,
                child: const Text('Update Family Member'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
