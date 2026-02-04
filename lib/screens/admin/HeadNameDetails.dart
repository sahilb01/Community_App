import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:anand_ms_main/screens/admin/PersonalDetails.dart';
import 'package:anand_ms_main/screens/forms/UpdateHeadNameScreen.dart';

class HeadNameDetailsScreen extends StatefulWidget {
  final String cityName;

  const HeadNameDetailsScreen({super.key, required this.cityName});

  @override
  _HeadNameDetailsScreenState createState() => _HeadNameDetailsScreenState();
}

class _HeadNameDetailsScreenState extends State<HeadNameDetailsScreen> {
  List<DocumentSnapshot> headNames = [];
  List<DocumentSnapshot> filteredHeadNames = [];
  TextEditingController searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    fetchHeadNameDetails();
    searchController.addListener(() {
      filterHeadNames();
    });
  }

  // Fetch head names specific to the selected city
  Future<void> fetchHeadNameDetails() async {
    try {
      QuerySnapshot querySnapshot = await FirebaseFirestore.instance
          .collection('Area')
          .where('area', isEqualTo: widget.cityName)
          .get();

      setState(() {
        headNames = querySnapshot.docs;
        filteredHeadNames = headNames;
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

// Function to handle long press action
  void _showOptionsDialog(DocumentSnapshot headName) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text('Options'),
          content: Text('What would you like to do?'),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context);
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => UpdateHeadNameScreen(
                      // Directly pass the document ID for the area/head of family
                      headNameDocId: headName.id,
                    ),
                  ),
                );
              },
              child: Text('Update'),
            ),
            TextButton(
              onPressed: () {
                _deleteHeadName(headName.id);
                Navigator.pop(context);
              },
              child: Text('Delete'),
            ),
            TextButton(
              onPressed: () {
                Navigator.pop(context); // Close the dialog
              },
              child: Text('Cancel'),
            ),
          ],
        );
      },
    );
  }

// Function to delete a head name (entire document in "Area" collection)
  Future<void> _deleteHeadName(String headNameId) async {
    try {
      await FirebaseFirestore.instance
          .collection('Area')
          .doc(
              headNameId) // Directly delete the document representing the head name
          .delete();

      // Refresh the list after deletion
      fetchHeadNameDetails();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Head name deleted successfully')),
      );
    } catch (e) {
      print('Error deleting head name: $e');
    }
  }

  Future<void> _refreshData(BuildContext context) async {
    await fetchHeadNameDetails();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Head Names in ${widget.cityName}'),
        backgroundColor: Colors.teal,
        actions: [
          IconButton(
            icon: Icon(Icons.refresh),
            onPressed: () {
              _refreshData(context);
            },
          ),
        ],
      ),
      body: Column(
        children: [
          SizedBox(height: 15),
          Expanded(
            child: filteredHeadNames.isEmpty
                ? Center(child: Text('No Data Available ${widget.cityName}'))
                : ListView.builder(
                    padding: EdgeInsets.symmetric(vertical: 10, horizontal: 16),
                    itemCount: filteredHeadNames.length,
                    itemBuilder: (context, index) {
                      var headName = filteredHeadNames[index];

                      return Card(
                        margin: EdgeInsets.symmetric(vertical: 8),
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
                                    style: TextStyle(color: Colors.white),
                                  )
                                : Text(
                                    '?'), // Fallback if headOfFamily is null or empty
                          ),
                          title: Text(
                            headName['headOfFamily'] ??
                                'Unknown', // Fallback if null
                            style: TextStyle(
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
                          trailing:
                              Icon(Icons.arrow_forward_ios, color: Colors.teal),
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => PersonalDetailsScreen(
                                  headNameDocId: headName.id,
                                ),
                              ),
                            );
                          },
                          onLongPress: () {
                            _showOptionsDialog(headName);
                          },
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
