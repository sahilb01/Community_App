import 'package:anand_ms_main/providers/AdProvider.dart';
import 'package:anand_ms_main/screens/guest/guestFamilyDetails.dart';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

class GuestPersonalDetailsScreen extends StatefulWidget {
  final String headNameDocId;

  const GuestPersonalDetailsScreen({
    super.key,
    required this.headNameDocId,
  });

  @override
  _GuestPersonalDetailsScreenState createState() =>
      _GuestPersonalDetailsScreenState();
}

class _GuestPersonalDetailsScreenState
    extends State<GuestPersonalDetailsScreen> {
  List<dynamic> familyMembers = [];

  @override
  void initState() {
    super.initState();
    Provider.of<AdProvider>(context, listen: false)
        .initializeDetailsPageBanner();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Personal Details'),
        backgroundColor: Colors.teal.shade500,
      ),
      body: FutureBuilder<DocumentSnapshot>(
        future: FirebaseFirestore.instance
            .collection('Area')
            .doc(widget.headNameDocId)
            .get(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          var headNameData = snapshot.data!.data() as Map<String, dynamic>?;

          // Initialize familyMembers list
          var familyMembersData = headNameData!['familyMembers'];

          if (familyMembersData is Map) {
            familyMembers = familyMembersData.values.toList();
          } else if (familyMembersData is List) {
            familyMembers = familyMembersData;
          }

          return Padding(
            padding:
                const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
            child: ListView(
              children: [
                // Head details card
                Card(
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16.0)),
                  elevation: 6,
                  margin: const EdgeInsets.symmetric(vertical: 8.0),
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Row(
                          children: [
                            Icon(Icons.person, color: Colors.black, size: 30),
                            SizedBox(width: 10),
                            Text(
                              'Head of Family',
                              style: TextStyle(
                                fontSize: 24,
                                fontWeight: FontWeight.bold,
                                color: Color.fromARGB(255, 200, 140, 0),
                              ),
                            ),
                          ],
                        ),
                        const Divider(),
                        // Display fields in specific order
                        _buildOrderedFields(headNameData, context),
                      ],
                    ),
                  ),
                ),

                // Family members section
                if (familyMembers.isNotEmpty)
                  _buildFamilyMembers(familyMembers, context),
              ],
            ),
          );
        },
      ),
      bottomNavigationBar: Consumer<AdProvider>(
        builder: (context, adProvider, child) {
          if (adProvider.isDetailsPageBannerLoaded) {
            return SizedBox(
              height: adProvider.detailsPageBanner.size.height.toDouble(),
              child: AdWidget(ad: adProvider.detailsPageBanner),
            );
          } else {
            return const SizedBox.shrink();
          }
        },
      ),
    );
  }

  // Function to display head fields in a specific order
  Widget _buildOrderedFields(
      Map<String, dynamic> headNameData, BuildContext context) {
    List<String> orderedKeys = [
      'headOfFamily',
      'nativePlace',
      'contact',
      'address',
      'dob',
      'education',
      // 'maritalStatus',
      'profession',
      'professionalAddress',
      'marriage_date',
      'bloodGroup',
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: orderedKeys.map((key) {
        if (headNameData.containsKey(key)) {
          return _buildField(key, headNameData[key], context);
        } else {
          return const SizedBox.shrink();
        }
      }).toList(),
    );
  }

  // Function to display head and non-nested fields
  Widget _buildField(String key, dynamic value, BuildContext context) {
    String label = '';
    IconData icon = Icons.info;
    Color iconColor = Colors.blue;

    switch (key) {
      case 'headOfFamily':
        label = 'Name';
        icon = Icons.person;
        iconColor = Colors.blueAccent;
        break;

      case 'nativePlace':
        label = 'Native Place';
        icon = Icons.home;
        iconColor = Colors.green;
        break;

      case 'contact':
        label = 'Contact';
        icon = Icons.phone;
        iconColor = Colors.purple;
        break;

      case 'address':
        label = 'Address';
        icon = Icons.location_on;
        iconColor = const Color.fromARGB(255, 25, 216, 191);
        break;

      case 'dob':
        label = 'Date of Birth';
        icon = Icons.cake;
        iconColor = Colors.pink;
        break;

      case 'profession':
        label = 'Profession';
        icon = Icons.work_outline;
        iconColor = const Color.fromARGB(255, 152, 244, 54);
        break;

      case 'professionalAddress':
        label = 'Professional Address';
        icon = Icons.business;
        iconColor = Colors.indigo;
        break;

      case 'marriage_date':
        label = 'Marriage Date';
        icon = Icons.calendar_today;
        iconColor = Colors.blue;
        break;

      case 'bloodGroup':
        label = 'Blood Group';
        icon = Icons.bloodtype;
        iconColor = Colors.red;
        break;

      case 'education':
        label = 'Education';
        icon = Icons.school;
        iconColor = Colors.brown;
        break;

      // case 'maritalStatus':
      //   label = 'Marital status';
      //   icon = Icons.heat_pump_rounded;
      //   iconColor = Colors.brown;
      //   break;

      default:
        label = key;
        icon = Icons.info_outline;
        iconColor = Colors.blue;
    }

    bool isPhoneNumber =
        key.toLowerCase().contains('phone') || key.toLowerCase() == 'contact';

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6.0),
      child: ListTile(
        leading: Icon(
          icon,
          color: iconColor,
        ),
        title: isPhoneNumber
            ? GestureDetector(
                onTap: () {
                  _callPhoneNumber(value.toString());
                },
                child: Text(
                  '$label: $value',
                  style: const TextStyle(
                    fontSize: 16.0,
                    color: Colors.blue,
                  ),
                ),
              )
            : Text(
                '$label: $value',
                style: const TextStyle(fontSize: 16.0),
              ),
      ),
    );
  }

  // Function to display family members
  Widget _buildFamilyMembers(dynamic familyMembers, BuildContext context) {
    if (familyMembers is List) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 16),
          Text(
            'Family Members:',
            style: TextStyle(
              fontSize: 20.0,
              fontWeight: FontWeight.bold,
              color: Colors.teal.shade600,
            ),
          ),
          const SizedBox(height: 10),
          ...familyMembers.asMap().entries.map((entry) {
            int index = entry.key + 1;
            var member = entry.value;

            return Card(
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12.0)),
              margin: const EdgeInsets.symmetric(vertical: 8.0),
              elevation: 4.0,
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${member['relation']} - ${member['name'] ?? 'N/A'}',
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 20.0,
                        color: Color.fromARGB(255, 5, 58, 249),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text('Relationship: ${member['relation'] ?? 'Unknown'}',
                        style: const TextStyle(fontSize: 14.0)),
                    const SizedBox(height: 4),
                    Text(
                        'Age: ${member['dob'] != null ? calculateAge(DateFormat('dd-MM-yyyy').parse(member['dob'])) : 'N/A'}',
                        style: const TextStyle(fontSize: 14.0)),
                    const SizedBox(height: 6),
                    ElevatedButton.icon(
                      icon: const Icon(Icons.person),
                      label: const Text("View Details"),
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                              builder: (context) =>
                                  GuestFamilyMemberDetailsScreen(
                                    familyMember: member,
                                    headDocId: widget.headNameDocId,
                                    familyMemberId: member['id'] ?? '',
                                    familyMemberKey: index.toString(),
                                  )),
                        );
                      },
                    ),
                  ],
                ),
              ),
            );
          }),
        ],
      );
    } else {
      return const SizedBox.shrink();
    }
  }

  // Function to calculate age
  String calculateAge(DateTime birthDate) {
    DateTime currentDate = DateTime.now();
    int age = currentDate.year - birthDate.year;

    if (currentDate.month < birthDate.month ||
        (currentDate.month == birthDate.month &&
            currentDate.day < birthDate.day)) {
      age--;
    }

    return '$age';
  }

  // Method to fetch family details
  Future<void> _fetchFamilyDetails() async {
    var headNameDoc = await FirebaseFirestore.instance
        .collection('Area')
        .doc(widget.headNameDocId)
        .get();

    if (headNameDoc.exists) {
      var headNameData = headNameDoc.data() as Map<String, dynamic>;
      var familyMembersData = headNameData['familyMembers'];

      if (familyMembersData is Map) {
        setState(() {
          familyMembers = familyMembersData.values.toList();
        });
      } else if (familyMembersData is List) {
        setState(() {
          familyMembers = familyMembersData;
        });
      }
    }
  }

  // Function to call a phone number
  Future<void> _callPhoneNumber(String phoneNumber) async {
    final url = 'tel:$phoneNumber';
    if (await canLaunch(url)) {
      await launch(url);
    } else {
      throw 'Could not launch $url';
    }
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
