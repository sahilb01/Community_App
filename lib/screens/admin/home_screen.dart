import 'package:anand_ms_main/providers/AdProvider.dart';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:anand_ms_main/screens/admin/HeadNameDetails.dart';
import 'package:anand_ms_main/screens/forms/userForm.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:provider/provider.dart';

class AdminHomeScreen extends StatefulWidget {
  const AdminHomeScreen({super.key});

  @override
  _AdminHomeScreenState createState() => _AdminHomeScreenState();
}

class _AdminHomeScreenState extends State<AdminHomeScreen> {
  List<DocumentSnapshot> areas = [];
  List<DocumentSnapshot> filteredAreas = [];
  Map<String, int> areaCountMap = {};
  TextEditingController searchController = TextEditingController();

  // Predefined list of areas
  final List<String> predefinedAreas = [
    'ANAND',
    'ANKLAV',
    'BORSAD',
    'CHIKHODRA',
    'KARAMSAD',
    'TARAPUR',
    'VASAD',
    'V V NAGAR',
  ];

  @override
  void initState() {
    super.initState();
    searchController.addListener(() {
      filterAreas();
    });
    fetchAreaCounts();

    // Load the banner ad
    final adProvider = Provider.of<AdProvider>(context, listen: false);
    adProvider.initializeHomePageBanner();
  }

  // Fetch count of documents for each area
  Future<void> fetchAreaCounts() async {
    for (String areaName in predefinedAreas) {
      QuerySnapshot areaSnapshot = await FirebaseFirestore.instance
          .collection('Area')
          .where('area', isEqualTo: areaName)
          .get();

      if (mounted) {
        setState(() {
          areaCountMap[areaName] = areaSnapshot.size;
        });
      }
    }
  }

  // Function to filter areas based on search query
  void filterAreas() async {
    String searchQuery = searchController.text.toLowerCase();
    List<DocumentSnapshot> results = [];

    if (searchQuery.isEmpty) {
      results = areas;
    } else {
      results = areas.where((doc) {
        // Search in head of family name
        String headName = (doc['headOfFamily'] ?? '').toString().toLowerCase();
        if (headName.contains(searchQuery)) return true;

        // Search in family members array
        List<dynamic> familyMembers = doc['familyMembers'] ?? [];
        return familyMembers.any((member) {
          String memberName = member['name']?.toString().toLowerCase() ?? '';
          return memberName.contains(searchQuery);
        });
      }).toList();
    }

    setState(() {
      filteredAreas = results;
    });
  }

  Color generateColor(int index) {
    List<Color> colors = [
      const Color(0xFFB2E3E1),
      const Color(0xFF80DEEA),
      const Color(0xFF64B5F6),
      const Color(0xFFFFCBA3),
      const Color(0xFFFFAB40),
      const Color(0xFFFDAEAE),
      const Color(0xFFCE93D8),
      const Color(0xFFF06292),
    ];
    return colors[index % colors.length];
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          Expanded(
            child: StreamBuilder<QuerySnapshot>(
              stream: FirebaseFirestore.instance.collection('Area').snapshots(),
              builder: (context, snapshot) {
                if (!snapshot.hasData) {
                  return const Center(child: Text("No Data Available"));
                }

                areas = snapshot.data!.docs;
                filteredAreas =
                    filteredAreas.isEmpty && searchController.text.isEmpty
                        ? areas
                        : filteredAreas;

                return ListView.builder(
                  itemCount: predefinedAreas.length,
                  itemBuilder: (context, index) {
                    String areaName = predefinedAreas[index];
                    int areaCount = areaCountMap[areaName] ?? 0;

                    return Card(
                      color: generateColor(index),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(13),
                      ),
                      elevation: 3,
                      margin: const EdgeInsets.symmetric(
                          vertical: 6, horizontal: 10),
                      child: ListTile(
                        title: Text(
                          areaName,
                          style: const TextStyle(
                              color: Colors.black, fontWeight: FontWeight.bold),
                        ),
                        subtitle: Text(
                          'Number of Families: $areaCount',
                          style: const TextStyle(color: Colors.black),
                        ),
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) =>
                                  HeadNameDetailsScreen(cityName: areaName),
                            ),
                          );
                        },
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
      bottomNavigationBar: Consumer<AdProvider>(
        builder: (context, adProvider, child) {
          if (adProvider.isHomePageBannerLoaded) {
            return SizedBox(
              height: adProvider.homePageBanner.size.height.toDouble(),
              child: AdWidget(ad: adProvider.homePageBanner),
            );
          } else {
            return const SizedBox.shrink();
          }
        },
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: Colors.teal,
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const FamilyDetailsForm()),
          );
        },
        tooltip: 'Add User',
        child: const Icon(Icons.person_add_alt, color: Colors.white),
      ),
    );
  }
}
