import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:anand_ms_main/screens/forms/updateFamilyDetailsScreen.dart';
import 'package:url_launcher/url_launcher.dart';

class FamilyMemberDetailsScreen extends StatefulWidget {
  final Map<String, dynamic> familyMember;
  final String headDocId;
  final String familyMemberId;
  final String familyMemberKey;

  const FamilyMemberDetailsScreen({
    super.key,
    required this.familyMember,
    required this.headDocId,
    required this.familyMemberId,
    required this.familyMemberKey,
  });

  @override
  _FamilyMemberDetailsScreenState createState() =>
      _FamilyMemberDetailsScreenState();
}

class _FamilyMemberDetailsScreenState extends State<FamilyMemberDetailsScreen> {
  late Map<String, dynamic> familyMember;

  @override
  void initState() {
    super.initState();
    familyMember = widget.familyMember;
  }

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

  // Function to launch the dialer
  void _launchDialer(String phoneNumber) async {
    final Uri telUri = Uri(scheme: 'tel', path: phoneNumber);
    if (await canLaunchUrl(telUri)) {
      await launchUrl(telUri);
    } else {
      throw 'Could not launch $phoneNumber';
    }
  }

  // Function to refresh data
  Future<void> _refreshData(BuildContext context) async {
    try {
      DocumentSnapshot docSnapshot = await FirebaseFirestore.instance
          .collection('Area') // Your collection name
          .doc(widget.headDocId) // Use headDocId to fetch the document
          .get();

      if (docSnapshot.exists) {
        Map<String, dynamic> data = docSnapshot.data() as Map<String, dynamic>;
        // Find the family member by ID or key
        var familyMemberData = data['familyMembers'][widget.familyMemberKey];
        if (familyMemberData != null) {
          setState(() {
            familyMember = familyMemberData; // Update state with new data
          });
        }
      }
    } catch (e) {
      print("Error refreshing data: $e");
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error refreshing data: $e")),
      );
    }
  }

  Future<void> _deleteFamilyMember(BuildContext context) async {
    try {
      // Reference to the specific head document in the 'Area' collection
      DocumentReference headDocRef =
          FirebaseFirestore.instance.collection('Area').doc(widget.headDocId);

      // Retrieve the familyMembers map from Firestore
      DocumentSnapshot docSnapshot = await headDocRef.get();
      if (docSnapshot.exists) {
        Map<String, dynamic> data = docSnapshot.data() as Map<String, dynamic>;

        // Retrieve and modify the familyMembers map
        Map<String, dynamic> familyMembers =
            Map<String, dynamic>.from(data['familyMembers']);
        familyMembers
            .remove(widget.familyMemberKey); // Remove the specific member

        // Update Firestore with the modified familyMembers map
        await headDocRef.update({'familyMembers': familyMembers});

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Family member deleted successfully.")),
        );
        Navigator.pop(context);
      }
    } catch (e) {
      print("Error deleting family member: $e");
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error deleting family member: $e")),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('${familyMember['name']} Details'),
        backgroundColor: Colors.teal.shade500,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () {
              _refreshData(context);
            },
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: ListView(
          children: [
            Card(
              elevation: 5,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(15),
              ),
              margin: const EdgeInsets.symmetric(vertical: 10.0),
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildDetailRow(
                      icon: Icons.person,
                      label: 'Name',
                      value: familyMember['name'] ?? 'N/A',
                      iconColor: Colors.blueAccent,
                    ),
                    const SizedBox(height: 13),
                    _buildDetailRow(
                      icon: Icons.group,
                      label: 'Relationship',
                      value: familyMember['relation'] ?? 'N/A',
                      iconColor: Colors.green,
                    ),
                    const SizedBox(height: 13),
                    _buildDetailRow(
                      icon: Icons.cake,
                      label: 'DOB',
                      value: familyMember['dob'] ?? 'N/A',
                      iconColor: Colors.redAccent,
                    ),
                    const SizedBox(height: 13),
                    _buildDetailRow(
                      icon: Icons.phone,
                      label: 'Contact',
                      value: familyMember['contact'] ?? 'N/A',
                      iconColor: Colors.green,
                      onTap: () {
                        // Launch the dialer when the contact is tapped
                        if (familyMember['contact'] != null) {
                          _launchDialer(familyMember['contact']);
                        }
                      },
                    ),
                    const SizedBox(height: 13),
                    _buildDetailRow(
                      icon: Icons.school,
                      label: 'Education',
                      value: familyMember['education'] ?? 'N/A',
                      iconColor: Colors.orange,
                    ),
                    const SizedBox(height: 13),
                    _buildDetailRow(
                      icon: Icons.work,
                      label: 'Profession',
                      value: familyMember['profession'] ?? 'N/A',
                      iconColor: Colors.purple,
                    ),
                    const SizedBox(height: 13),
                    _buildDetailRow(
                      icon: Icons.bloodtype,
                      label: 'Blood Group',
                      value: familyMember['bloodGroup'] ?? 'N/A',
                      iconColor: Colors.red,
                    ),
                    const SizedBox(height: 13),
                    _buildDetailRow(
                      icon: Icons.calendar_today,
                      label: 'Marriage Date',
                      value: familyMember['marriage_date'] ?? 'N/A',
                      iconColor: Colors.blue,
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),
            ElevatedButton.icon(
              onPressed: () {
                // Navigate to update screen and pass the family member details
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => UpdateFamilyMemberForm(
                      familyMember:
                          familyMember, // This should be the map containing family member details
                      headDocId: widget.headDocId,
                      familyMemberKey: widget.familyMemberKey,
                    ),
                  ),
                );
              },
              icon: const Icon(Icons.edit),
              label: const Text('Update Details'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.teal,
                foregroundColor: Colors.white,
                padding:
                    const EdgeInsets.symmetric(vertical: 12, horizontal: 24),
              ),
            ),
            const SizedBox(height: 20),
            ElevatedButton.icon(
              onPressed: () {
                _deleteFamilyMember(context); // Call the delete method
              },
              icon: const Icon(Icons.delete),
              label: const Text('Delete Member'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
                foregroundColor: Colors.white,
                padding:
                    const EdgeInsets.symmetric(vertical: 12, horizontal: 24),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDetailRow({
    required IconData icon,
    required String label,
    required String value,
    required Color iconColor,
    void Function()? onTap,
  }) {
    return InkWell(
      onTap: onTap,
      child: Row(
        children: [
          Icon(icon, color: iconColor),
          const SizedBox(width: 10),
          Text(
            '$label: ',
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(fontSize: 17, color: Colors.black87),
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }
}
