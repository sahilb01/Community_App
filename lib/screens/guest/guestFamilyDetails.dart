import 'package:anand_ms_main/providers/AdProvider.dart';
import 'package:flutter/material.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

class GuestFamilyMemberDetailsScreen extends StatefulWidget {
  final Map<String, dynamic> familyMember;
  final String headDocId;
  final String familyMemberId;
  final String familyMemberKey;

  const GuestFamilyMemberDetailsScreen({
    super.key,
    required this.familyMember,
    required this.headDocId,
    required this.familyMemberId,
    required this.familyMemberKey,
  });

  @override
  _GuestFamilyMemberDetailsScreenState createState() =>
      _GuestFamilyMemberDetailsScreenState();
}

class _GuestFamilyMemberDetailsScreenState
    extends State<GuestFamilyMemberDetailsScreen> {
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
  String? selectedCity;
  String? selectedMemberBloodGroup;

  @override
  void initState() {
    super.initState();
    Provider.of<AdProvider>(context, listen: false)
        .initializeFamilyPageBanner();
  }

  // Function to launch the dialer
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
      appBar: AppBar(
        title: Text('${widget.familyMember['name']} Details'),
        backgroundColor: Colors.teal.shade500,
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
                      value: widget.familyMember['name'] ?? 'N/A',
                      iconColor: Colors.blueAccent,
                    ),
                    const SizedBox(height: 13),
                    _buildDetailRow(
                      icon: Icons.group,
                      label: 'Relationship',
                      value: widget.familyMember['relation'] ?? 'N/A',
                      iconColor: Colors.green,
                    ),
                    const SizedBox(height: 13),
                    _buildDetailRow(
                      icon: Icons.cake,
                      label: 'DOB',
                      value: widget.familyMember['dob'] ?? 'N/A',
                      iconColor: Colors.redAccent,
                    ),
                    const SizedBox(height: 13),
                    _buildDetailRow(
                      icon: Icons.phone,
                      label: 'Contact',
                      value: widget.familyMember['contact'] ?? 'N/A',
                      iconColor: Colors.green,
                      onTap: () {
                        if (widget.familyMember['contact'] != null) {
                          _launchDialer(widget.familyMember['contact']);
                        }
                      },
                    ),
                    const SizedBox(height: 13),
                    _buildDetailRow(
                      icon: Icons.school,
                      label: 'Education',
                      value: widget.familyMember['education'] ?? 'N/A',
                      iconColor: Colors.orange,
                    ),
                    const SizedBox(height: 13),
                    _buildDetailRow(
                      icon: Icons.work,
                      label: 'Profession',
                      value: widget.familyMember['profession'] ?? 'N/A',
                      iconColor: Colors.purple,
                    ),
                    const SizedBox(height: 13),
                    _buildDetailRow(
                      icon: Icons.bloodtype,
                      label: 'Blood Group',
                      value: widget.familyMember['bloodGroup'] ?? 'N/A',
                      iconColor: Colors.red,
                    ),
                    const SizedBox(height: 13),
                    _buildDetailRow(
                      icon: Icons.calendar_today,
                      label: 'Marriage Date',
                      value: widget.familyMember['marriage_date'] ?? 'N/A',
                      iconColor: Colors.blue,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: Consumer<AdProvider>(
        builder: (context, adProvider, child) {
          if (adProvider.isFamilyPageBannerLoaded) {
            return SizedBox(
              height: adProvider.familyPageBanner.size.height.toDouble(),
              child: AdWidget(ad: adProvider.familyPageBanner),
            );
          } else {
            return const SizedBox.shrink();
          }
        },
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
