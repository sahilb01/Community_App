import 'package:anand_ms_main/providers/AdProvider.dart';
import 'package:anand_ms_main/screens/guest/guestPersonalDetailsScreen.dart';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:provider/provider.dart';

class GuestHeadNameScreen extends StatefulWidget {
  final String cityName;

  const GuestHeadNameScreen({super.key, required this.cityName});

  @override
  GuestHeadNameScreenState createState() => GuestHeadNameScreenState();
}

class GuestHeadNameScreenState extends State<GuestHeadNameScreen> {
  List<DocumentSnapshot> headNames = [];
  List<DocumentSnapshot> filteredHeadNames = [];
  TextEditingController searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    fetchHeadNameDetails();
    Provider.of<AdProvider>(context, listen: false).initializeHeadPageBanner();
    searchController.addListener(() {
      filterHeadNames();
    });
  }

  // Fetch head names specific to the selected city
  Future<void> fetchHeadNameDetails() async {
    print(
        'widget.cityName: ${widget.cityName.isEmpty ? "EMPTY" : widget.cityName}');

    try {
      QuerySnapshot querySnapshot = await FirebaseFirestore.instance
          .collection('Area')
          .where('area', isEqualTo: widget.cityName)
          .get();

      setState(() {
        headNames = List.from(querySnapshot.docs);
        filteredHeadNames = List.from(headNames);
      });
    } catch (e) {
      print('Error fetching HeadName details: $e');
    }
  }

  // Function to filter head names based on search query
  void filterHeadNames() {
    String query = searchController.text.toLowerCase();
    List<DocumentSnapshot> results = [];

    if (query.isEmpty) {
      results = headNames;
    } else {
      results = headNames.where((headName) {
        try {
          return headName['headOfFamily']
              .toString()
              .toLowerCase()
              .contains(query);
        } catch (e) {
          print('Error filtering head name: $e');
          return false;
        }
      }).toList();
    }

    setState(() {
      filteredHeadNames = results;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Head Names in ${widget.cityName}'),
        backgroundColor: Colors.teal,
      ),
      body: Column(
        children: [
          const SizedBox(height: 15),
          Expanded(
            child: filteredHeadNames.isEmpty
                ? Center(child: Text('No Data Available ${widget.cityName}'))
                : ListView.builder(
                    padding: const EdgeInsets.symmetric(
                        vertical: 10, horizontal: 16),
                    itemCount: filteredHeadNames.length,
                    itemBuilder: (context, index) {
                      var headName = filteredHeadNames[index];

                      return Card(
                        margin: const EdgeInsets.symmetric(vertical: 8),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        elevation: 4,
                        child: ListTile(
                          leading: CircleAvatar(
                            backgroundColor: Colors.teal,
                            child: headName['headOfFamily'] != null &&
                                    headName['headOfFamily'].isNotEmpty
                                ? Text(
                                    headName['headOfFamily'][0].toUpperCase(),
                                    style: const TextStyle(color: Colors.white),
                                  )
                                : const Text(
                                    '?'), // Fallback if headOfFamily is null or empty
                          ),
                          title: Text(
                            headName['headOfFamily'] ??
                                'Unknown', // Fallback if null
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 18,
                              color: Colors.black87,
                            ),
                          ),
                          subtitle: Text(
                            headName['nativePlace'] ??
                                'Unknown', // Fallback if null
                            style: TextStyle(color: Colors.grey[700]),
                          ),
                          trailing: const Icon(Icons.arrow_forward_ios,
                              color: Colors.teal),
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) =>
                                    GuestPersonalDetailsScreen(
                                  headNameDocId: headName.id,
                                ),
                              ),
                            );
                          },
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
      bottomNavigationBar: Consumer<AdProvider>(
        builder: (context, adProvider, child) {
          if (adProvider.isHeadPageBannerLoaded) {
            return SizedBox(
              height: adProvider.headPageBanner.size.height.toDouble(),
              child: AdWidget(ad: adProvider.headPageBanner),
            );
          } else {
            return const SizedBox.shrink();
          }
        },
      ),
    );
  }
}
