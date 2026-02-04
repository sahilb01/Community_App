import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';

class UpdateHeadNameScreen extends StatefulWidget {
  final String headNameDocId;

  const UpdateHeadNameScreen({super.key, required this.headNameDocId});

  @override
  _UpdateHeadNameScreenState createState() => _UpdateHeadNameScreenState();
}

class _UpdateHeadNameScreenState extends State<UpdateHeadNameScreen> {
  // Controllers for the head member details
  TextEditingController headOfFamilyController = TextEditingController();
  TextEditingController headContactController = TextEditingController();
  TextEditingController addressController = TextEditingController();
  TextEditingController nativePlaceController = TextEditingController();
  TextEditingController headDOBController = TextEditingController();
  TextEditingController headEducationController = TextEditingController();
  TextEditingController headProfessionController = TextEditingController();
  TextEditingController headProfessionalAddressController =
      TextEditingController();
  TextEditingController headMarriageDateController = TextEditingController();

  String? selectedBloodGroup;
  List<Map<String, dynamic>> familyMembers = [];

  List<String> bloodGroups = ['O+', 'O-', 'A+', 'A-', 'B+', 'B-', 'AB+', 'AB-'];
  bool isLoading = false;

  @override
  void initState() {
    super.initState();
    fetchHeadDetails();
  }

  // Dispose controllers to prevent memory leaks
  @override
  void dispose() {
    headOfFamilyController.dispose();
    headContactController.dispose();
    addressController.dispose();
    nativePlaceController.dispose();
    headDOBController.dispose();
    headEducationController.dispose();
    headProfessionController.dispose();
    headProfessionalAddressController.dispose();
    headMarriageDateController.dispose();
    super.dispose();
  }

  // Fetch existing head details from Firestore
  Future<void> fetchHeadDetails() async {
    setState(() {
      isLoading = true;
    });

    try {
      DocumentSnapshot doc = await FirebaseFirestore.instance
          .collection('Area')
          .doc(widget.headNameDocId)
          .get();

      if (doc.exists) {
        var data = doc.data() as Map<String, dynamic>;

        headOfFamilyController.text = data['headOfFamily'] ?? '';
        headContactController.text = data['contact'] ?? '';
        addressController.text = data['address'] ?? '';
        nativePlaceController.text = data['nativePlace'] ?? '';
        headDOBController.text = data['dob'] ?? '';
        headEducationController.text = data['education'] ?? '';
        headProfessionController.text = data['profession'] ?? '';
        headProfessionalAddressController.text =
            data['professionalAddress'] ?? '';
        headMarriageDateController.text = data['marriage_date'] ?? '';
        selectedBloodGroup = data['bloodGroup'];

        // ✅ FIX: Ensure `familyMembers` is a List
        if (data['familyMembers'] is List) {
          familyMembers =
              List<Map<String, dynamic>>.from(data['familyMembers']);
        } else {
          familyMembers = [];
        }
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to fetch details: $e')),
      );
    }

    setState(() {
      isLoading = false;
    });
  }

  // Update head details in Firestore
  Future<void> updateHeadDetails() async {
    setState(() {
      isLoading = true;
    });

    try {
      await FirebaseFirestore.instance
          .collection('Area')
          .doc(widget.headNameDocId)
          .update({
        'headOfFamily': headOfFamilyController.text,
        'contact': headContactController.text,
        'address': addressController.text,
        'nativePlace': nativePlaceController.text,
        'dob': headDOBController.text,
        'education': headEducationController.text,
        'profession': headProfessionController.text,
        'professionalAddress': headProfessionalAddressController.text,
        'marriage_date': headMarriageDateController.text,
        'bloodGroup': selectedBloodGroup ?? '',
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Details updated successfully!')),
      );
      Navigator.pop(context);
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to update details: $e')),
      );
    }

    setState(() {
      isLoading = false;
    });
  }

  Future<void> _selectDate(
      BuildContext context, TextEditingController controller) async {
    DateTime? pickedDate = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(1900),
      lastDate: DateTime.now(),
    );

    String formattedDate = DateFormat('dd/MM/yyyy').format(pickedDate!);
    setState(() {
      controller.text = formattedDate;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Update Head of Family'),
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                children: [
                  const SizedBox(height: 15),
                  TextFormField(
                    controller: headOfFamilyController,
                    decoration: const InputDecoration(
                      labelText: 'Head of Family',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 15),
                  TextFormField(
                    controller: headContactController,
                    decoration: const InputDecoration(
                      labelText: 'Contact',
                      border: OutlineInputBorder(),
                    ),
                    keyboardType: TextInputType.number,
                    maxLength: 10,
                    inputFormatters: <TextInputFormatter>[
                      FilteringTextInputFormatter.digitsOnly,
                    ],
                  ),
                  const SizedBox(height: 15),
                  TextFormField(
                    controller: nativePlaceController,
                    decoration: const InputDecoration(
                      labelText: 'Native Place',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 15),
                  TextFormField(
                    controller: addressController,
                    decoration: const InputDecoration(
                      labelText: 'Address',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 15),
                  TextFormField(
                    controller: headDOBController,
                    readOnly: true,
                    decoration: InputDecoration(
                      labelText: 'Date of Birth',
                      suffixIcon: IconButton(
                        icon: const Icon(Icons.calendar_today),
                        onPressed: () =>
                            _selectDate(context, headDOBController),
                      ),
                      border: const OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 15),
                  DropdownButtonFormField<String>(
                    value: selectedBloodGroup,
                    decoration: const InputDecoration(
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
                  const SizedBox(height: 15),
                  TextFormField(
                    controller: headEducationController,
                    decoration: const InputDecoration(
                      labelText: 'Education',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 15),
                  TextFormField(
                    controller: headMarriageDateController,
                    readOnly: true,
                    decoration: InputDecoration(
                      labelText: 'Marriage Date',
                      suffixIcon: IconButton(
                        icon: const Icon(Icons.calendar_today),
                        onPressed: () =>
                            _selectDate(context, headMarriageDateController),
                      ),
                      border: const OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 15),
                  TextFormField(
                    controller: headProfessionController,
                    decoration: const InputDecoration(
                      labelText: 'Profession',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 15),
                  TextFormField(
                    controller: headProfessionalAddressController,
                    decoration: const InputDecoration(
                      labelText: 'Professional Address',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 30),
                  ElevatedButton(
                    onPressed: updateHeadDetails,
                    child: const Text('Update Details'),
                  ),
                ],
              ),
            ),
    );
  }
}
