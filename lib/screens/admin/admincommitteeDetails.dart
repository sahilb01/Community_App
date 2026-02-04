import 'package:anand_ms_main/screens/forms/committeeForm.dart';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:url_launcher/url_launcher.dart';

class CommitteeDetailsScreen extends StatefulWidget {
  const CommitteeDetailsScreen({super.key});

  @override
  _CommitteeDetailsScreenState createState() => _CommitteeDetailsScreenState();
}

class _CommitteeDetailsScreenState extends State<CommitteeDetailsScreen> {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseStorage _storage = FirebaseStorage.instance;

  List<Map<String, dynamic>> committeeMembers = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _fetchCommitteeDetails();
  }

  Future<void> _fetchCommitteeDetails() async {
    try {
      List<String> memberPositions = [
        'President',
        'Minister',
        'Treasurer',
        'Sports Minister',
        'Cultural Minister',
        'Health Minister',
        'Migration Minister',
      ];

      List<Map<String, dynamic>> members = [];

      for (String position in memberPositions) {
        DocumentSnapshot snapshot = await _firestore
            .collection('Committee')
            .doc(position.toLowerCase())
            .get();

        if (snapshot.exists) {
          Map<String, dynamic> data = snapshot.data() as Map<String, dynamic>;

          members.add({
            'position': position,
            'name': data['name'] ?? 'N/A',
            'contact': data['contact'] ?? 'N/A',
            'area': data['area'] ?? 'N/A',
            'tenure': data['tenure'] ?? 'N/A',
            'photoUrl': data['photoUrl'] ?? '',
          });
        }
      }

      setState(() {
        committeeMembers = members;
        _isLoading = false;
      });
    } catch (e) {
      print('Error fetching committee details: $e');
      setState(() {
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : ListView.builder(
              itemCount: committeeMembers.length,
              itemBuilder: (context, index) {
                final member = committeeMembers[index];
                return CommitteeMemberCard(
                  position: member['position'],
                  name: member['name'],
                  contact: member['contact'],
                  area: member['area'],
                  tenure: member['tenure'],
                  imageUrl: member['photoUrl'],
                );
              },
            ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const CommitteeForm()),
          );
        },
        backgroundColor: Colors.teal,
        tooltip: 'Add President',
        elevation: 8,
        child: const Icon(Icons.person_add),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
    );
  }
}

class CommitteeMemberCard extends StatelessWidget {
  final String position;
  final String name;
  final String contact;
  final String area;
  final String tenure;
  final String imageUrl;

  const CommitteeMemberCard({
    super.key,
    required this.position,
    required this.name,
    required this.contact,
    required this.area,
    required this.tenure,
    required this.imageUrl,
  });

  // Launch the dialer with the contact number
  Future<void> _launchDialer(String contact) async {
    final Uri dialerUri = Uri(scheme: 'tel', path: contact);
    if (await canLaunchUrl(dialerUri)) {
      await launchUrl(dialerUri);
    } else {
      throw 'Could not launch dialer';
    }
  }

  // Show enlarged image with name below it
  void _showImageDialog(BuildContext context, String imageUrl, String name) {
    showDialog(
      context: context,
      builder: (_) {
        return Dialog(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Image.network(imageUrl, fit: BoxFit.cover),
              Padding(
                padding: const EdgeInsets.all(8.0),
                child: Text(name,
                    style: const TextStyle(
                        fontSize: 18, fontWeight: FontWeight.bold)),
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 10, horizontal: 16),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              position.toUpperCase(),
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Clickable image to enlarge
                GestureDetector(
                  onTap: () => _showImageDialog(context, imageUrl, name),
                  child: CircleAvatar(
                    backgroundImage:
                        imageUrl.isNotEmpty ? NetworkImage(imageUrl) : null,
                    radius: 40,
                    child: imageUrl.isEmpty
                        ? const Icon(Icons.person, size: 40)
                        : null,
                  ),
                ),
                const SizedBox(width: 16),
                // Display member details
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Name: $name',
                          style: const TextStyle(
                              fontSize: 18, fontWeight: FontWeight.bold)),
                      GestureDetector(
                        onTap: () => _launchDialer(contact),
                        child: Text(
                          'Contact: $contact',
                          style: const TextStyle(
                            fontSize: 16,
                          ),
                        ),
                      ),
                      Text('Area: $area', style: const TextStyle(fontSize: 16)),
                      Text('Tenure: $tenure',
                          style: const TextStyle(fontSize: 16)),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
