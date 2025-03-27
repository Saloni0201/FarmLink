import 'package:farmlink/schedule_delivery.dart';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class AssignDeliveries extends StatefulWidget {
  const AssignDeliveries({super.key});

  @override
  State<AssignDeliveries> createState() => _AssignDeliveriesState();
}

class _AssignDeliveriesState extends State<AssignDeliveries> {
  final vendorID = FirebaseAuth.instance.currentUser?.uid;
  String? deliveryAgentID;

  @override
  void initState() {
    super.initState();
    fetchDeliveryAgentID();
  }

  Future<void> fetchDeliveryAgentID() async {
    try {
      var querySnapshot = await FirebaseFirestore.instance
          .collection('Delivery Agents')
          .where('Vendor ID', isEqualTo: vendorID)
          .get();

      if (querySnapshot.docs.isNotEmpty) {
        setState(() {
          deliveryAgentID = querySnapshot.docs.first['Delivery Agent ID'];
        });
      }
    } catch (e) {
      print("Error fetching Delivery Agent ID: $e");
    }
  }

  Future<Map<String, dynamic>> fetchDeliveryAgentProfile() async {
    if (deliveryAgentID == null) return {};

    try {
      var profileSnapshot = await FirebaseFirestore.instance
          .collection('User Profile')
          .where('User ID', isEqualTo: deliveryAgentID)
          .get();

      if (profileSnapshot.docs.isNotEmpty) {
        var data = profileSnapshot.docs.first.data();
        return {
          'agentName': data['Name'] ?? 'Unknown',
          'agentContact': data['Contact Number']?.toString() ?? 'N/A',
          'agentAddress': data['Home Address'] ?? 'N/A',
          'licenseID': data['License ID'] ?? 'N/A',
        };
      }
    } catch (e) {
      print("Error fetching Delivery Agent profile: $e");
    }
    return {};
  }

  void scheduleDelivery() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) =>
            ScheduleDelivery(deliveryAgentID: deliveryAgentID),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Assign Deliveries',
          style: TextStyle(color: Colors.white),
        ),
        centerTitle: true,
        toolbarHeight: 60.0,
        backgroundColor: Theme.of(context).colorScheme.primary,
        actions: const [
          Padding(
            padding: EdgeInsets.all(8.0),
            child: Icon(Icons.more_vert, color: Colors.white),
          )
        ],
      ),
      body: FutureBuilder(
        future: fetchDeliveryAgentProfile(),
        builder: (context, AsyncSnapshot<Map<String, dynamic>> snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(child: Text('No data here'));
          }

          var agentDetails = snapshot.data!; // Delivery agent data

          return Padding(
            padding: const EdgeInsets.all(16.0),
            child: ListView.builder(
              itemCount: 1, // Only one delivery agent is fetched
              itemBuilder: (context, index) {
                return Card(
                  elevation: 8.0,
                  color: Colors.grey[100],
                  child: ListTile(
                    contentPadding: const EdgeInsets.all(16),
                    title: Text('Agent Name: ${agentDetails['agentName']}',
                        style: Theme.of(context).textTheme.bodyMedium),
                    subtitle: DefaultTextStyle(
                      style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.normal,
                          fontFamily: 'Roboto',
                          color: Colors.black),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        children: [
                          const SizedBox(
                            height: 3,
                          ),
                          Text(
                              'Contact Number: ${agentDetails['agentContact']}'),
                          const SizedBox(
                            height: 3,
                          ),
                          Text('Home Address: ${agentDetails['agentAddress']}'),
                          const SizedBox(
                            height: 3,
                          ),
                          Text('License ID: ${agentDetails['licenseID']}'),
                          const SizedBox(height: 10),
                          Wrap(
                            spacing: 10,
                            children: [
                              ActionChip(
                                  label: const Text(
                                    'Assign Delivery',
                                    style: TextStyle(
                                      fontFamily: 'Roboto',
                                      fontSize: 10,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.white,
                                    ),
                                  ),
                                  onPressed: scheduleDelivery,
                                  backgroundColor:
                                      Theme.of(context).colorScheme.secondary),
                              ActionChip(
                                  label: const Text(
                                    'Remove Agent',
                                    style: TextStyle(
                                      fontFamily: 'Roboto',
                                      fontSize: 10,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.white,
                                    ),
                                  ),
                                  onPressed: () {},
                                  backgroundColor: Colors.black87),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }
}
