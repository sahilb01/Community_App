import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:url_launcher/url_launcher.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  _SearchScreenState createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _nativePlaceController = TextEditingController();
  String? _selectedBloodGroup;
  List<Map<String, dynamic>> _results = [];
  bool _isLoading = false;

  final List<String> _bloodGroups = [
    'A+',
    'A-',
    'B+',
    'B-',
    'AB+',
    'AB-',
    'O+',
    'O-',
  ];

  Future<void> _search() async {
    String name = _nameController.text.trim().toLowerCase();
    String nativePlace = _nativePlaceController.text.trim().toLowerCase();
    String? bloodGroup = _selectedBloodGroup;

    if (name.isEmpty && bloodGroup == null && nativePlace.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text(
                "Please enter at least one search criterion: name, blood group, or native place.")),
      );
      return;
    }

    setState(() {
      _isLoading = true;
      _results.clear();
    });

    try {
      List<Map<String, dynamic>> matches = [];
      Set<String> uniqueIds = {};

      QuerySnapshot areaSnapshot =
          await FirebaseFirestore.instance.collection('Area').get();

      for (var doc in areaSnapshot.docs) {
        var data = doc.data() as Map<String, dynamic>;
        String headName =
            (data['headOfFamily'] as String?)?.toLowerCase() ?? '';
        String docNativePlace =
            (data['nativePlace'] ?? '').toString().toLowerCase();

        // Check for matches in head of family details
        if ((name.isNotEmpty && headName.contains(name)) ||
            (bloodGroup != null && data['bloodGroup'] == bloodGroup) ||
            (nativePlace.isNotEmpty && docNativePlace.contains(nativePlace))) {
          if (!uniqueIds.contains(doc.id)) {
            uniqueIds.add(doc.id);
            matches.add(data);
          }
        }

        // Search within familyMembers (handle both List and Map cases)
        var familyMembers = data['familyMembers'];
        if (familyMembers != null) {
          if (familyMembers is List) {
            for (var member in familyMembers) {
              if (member is Map<String, dynamic>) {
                String memberName =
                    (member['name'] as String?)?.toLowerCase() ?? '';

                if ((name.isNotEmpty && memberName.contains(name)) ||
                    (bloodGroup != null &&
                        member['bloodGroup'] == bloodGroup)) {
                  var combinedData = {...data};
                  combinedData['matchedFamilyMember'] = member;
                  if (!uniqueIds.contains(doc.id)) {
                    uniqueIds.add(doc.id);
                    matches.add(combinedData);
                  }
                }
              }
            }
          } else if (familyMembers is Map<String, dynamic>) {
            for (var member in familyMembers.values) {
              if (member is Map<String, dynamic>) {
                String memberName =
                    (member['name'] as String?)?.toLowerCase() ?? '';

                if ((name.isNotEmpty && memberName.contains(name)) ||
                    (bloodGroup != null &&
                        member['bloodGroup'] == bloodGroup)) {
                  var combinedData = {...data};
                  combinedData['matchedFamilyMember'] = member;
                  if (!uniqueIds.contains(doc.id)) {
                    uniqueIds.add(doc.id);
                    matches.add(combinedData);
                  }
                }
              }
            }
          }
        }
      }

      setState(() {
        _results = matches;
      });
    } catch (e) {
      print("Error during search: $e");
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error: $e")),
      );
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  void _clearFields() {
    setState(() {
      _selectedBloodGroup = null;
      _nameController.clear();
      _nativePlaceController.clear();
    });
  }

  void _launchDialer(String phoneNumber) async {
    final Uri telUri = Uri(scheme: 'tel', path: phoneNumber);
    if (await canLaunchUrl(telUri)) {
      await launchUrl(telUri);
    } else {
      throw 'Could not launch $phoneNumber';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            TextField(
              controller: _nameController,
              decoration: const InputDecoration(
                labelText: "Name",
                prefixIcon: Icon(Icons.person),
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _nativePlaceController,
              decoration: const InputDecoration(
                labelText: "Native Place",
                prefixIcon: Icon(Icons.place),
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<String>(
              value: _selectedBloodGroup,
              hint: const Text("Select Blood Group"),
              items: _bloodGroups.map((String bloodGroup) {
                return DropdownMenuItem<String>(
                  value: bloodGroup,
                  child: Text(bloodGroup),
                );
              }).toList(),
              onChanged: (String? newValue) {
                setState(() {
                  _selectedBloodGroup = newValue;
                });
              },
              decoration: const InputDecoration(
                labelText: "Blood Group",
                prefixIcon: Icon(Icons.bloodtype),
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                ElevatedButton.icon(
                  onPressed: _clearFields,
                  icon: const Icon(Icons.clear),
                  label: const Text("Clear"),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.grey,
                  ),
                ),
                ElevatedButton.icon(
                  onPressed: _isLoading ? null : _search,
                  icon: const Icon(Icons.search),
                  label: const Text("Search"),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.blue,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            _isLoading
                ? const CircularProgressIndicator()
                : Expanded(
                    child: _results.isNotEmpty
                        ? ListView.builder(
                            itemCount: _results.length,
                            itemBuilder: (context, index) {
                              var result = _results[index];
                              bool isFamilyMemberMatch =
                                  result.containsKey('matchedFamilyMember');

                              return Card(
                                margin: const EdgeInsets.symmetric(vertical: 8),
                                elevation: 8,
                                color: const Color.fromARGB(111, 35, 149, 255),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(15),
                                ),
                                child: ListTile(
                                  title: Text(
                                      "Head Name: ${result['headOfFamily'] ?? 'N/A'}"),
                                  subtitle: Text(
                                      "Contact: ${result['contact'] ?? 'N/A'}"),
                                  trailing: IconButton(
                                    icon: const Icon(Icons.phone,
                                        color: Colors.green),
                                    onPressed: () {
                                      String contact = result['contact'] ?? '';
                                      if (contact.isNotEmpty) {
                                        _launchDialer(contact);
                                      }
                                    },
                                  ),
                                ),
                              );
                            },
                          )
                        : const Center(child: Text("No results found")),
                  ),
          ],
        ),
      ),
    );
  }
}
