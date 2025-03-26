import 'package:flutter/material.dart';
import 'custom_widgets.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class UserProfile extends StatefulWidget {
  const UserProfile({super.key});

  @override
  State<UserProfile> createState() => _UserProfileState();
}

class _UserProfileState extends State<UserProfile> {
  final nameController = TextEditingController();
  final contactController = TextEditingController();
  final emailController = TextEditingController();
  final addressController = TextEditingController();
  final formKey = GlobalKey<FormState>();
  final userID = FirebaseAuth.instance.currentUser?.uid;
  final fetchedEmail = FirebaseAuth.instance.currentUser?.email;
  List<String> selectRole = ['Vendor', 'Consumer', 'Delivery Agent'];
  bool isLoading = false;
  String? defaultRole;
  bool profileLoaded = false;

  @override
  void initState() {
    super.initState();
    defaultRole = selectRole[0];
    checkExistingProfile();
  }

  // This function checks if a profile already exists in Firestore
  void checkExistingProfile() async {
    if (userID != null) {
      QuerySnapshot userSnapshot = await FirebaseFirestore.instance
          .collection('User Profile')
          .where('User ID', isEqualTo: userID)
          .get();

      if (userSnapshot.docs.isNotEmpty) {
        // Load existing profile data
        DocumentSnapshot userDoc = userSnapshot.docs.first;

        nameController.text = userDoc['Name'] ?? '';
        contactController.text = userDoc['Contact Number'] ?? '';
        addressController.text = userDoc['Home Address'] ?? '';
        emailController.text = userDoc['Email Address'] ?? '';
        defaultRole = userDoc['Profile Type'] ?? selectRole[0];

        setState(() {
          profileLoaded = true;
        });
      }
    }
  }

  // Verify the email entered matches the authenticated email
  bool verifyEmail() {
    return fetchedEmail == emailController.text.trim();
  }

  Future<void> createUserProfile() async {
    if (formKey.currentState!.validate()) {
      if (!verifyEmail()) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            backgroundColor: Colors.red[300],
            content: const Text(
                'Invalid email! Please enter your registered email.'),
          ),
        );
        return; // Stop if email is not verified
      }

      setState(() {
        isLoading = true;
      });

      try {
        if (userID != null) {
          // If profile exists, update it; otherwise, create a new one
          QuerySnapshot userSnapshot = await FirebaseFirestore.instance
              .collection('User Profile')
              .where('User ID', isEqualTo: userID)
              .get();

          if (userSnapshot.docs.isNotEmpty) {
            // Update existing profile
            await FirebaseFirestore.instance
                .collection('User Profile')
                .doc(userSnapshot.docs.first.id)
                .update({
              'Name': nameController.text.trim(),
              'Contact Number': contactController.text.trim(),
              'Email Address': emailController.text.trim(),
              'Home Address': addressController.text.trim(),
              'Profile Type': defaultRole,
            });
          } else {
            // Create new profile
            await FirebaseFirestore.instance.collection('User Profile').add({
              'Name': nameController.text.trim(),
              'Contact Number': contactController.text.trim(),
              'Email Address': emailController.text.trim(),
              'Home Address': addressController.text.trim(),
              'Profile Type': defaultRole,
              'User ID': userID,
            });
          }

          setState(() {
            isLoading = false;
          });

          // Clear fields after successful upload
          nameController.clear();
          contactController.clear();
          emailController.clear();
          addressController.clear();

          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              backgroundColor: Colors.green[400],
              content: const Text(
                'Profile Details saved successfully!',
                style: TextStyle(color: Colors.black),
              ),
            ),
          );
          Navigator.of(context).pushReplacementNamed('/home');
        }
      } catch (e) {
        setState(() {
          isLoading = false;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            backgroundColor: Colors.red[400],
            content: Text('Failed to upload details: $e'),
          ),
        );
      }
    }
  }

  @override
  void dispose() {
    nameController.dispose();
    contactController.dispose();
    emailController.dispose();
    addressController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: false,
      body: SafeArea(
        child: DefaultTextStyle(
          style: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.bold,
            fontFamily: 'Roboto',
          ),
          child: Form(
            key: formKey,
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    profileLoaded
                        ? "Edit Your Profile"
                        : "Complete Your Profile",
                    style: const TextStyle(
                        fontSize: 20,
                        color: Colors.black,
                        fontWeight: FontWeight.bold),
                  ),
                  const Divider(
                    color: Colors.grey,
                    height: 20,
                    thickness: 2,
                    indent: 20,
                    endIndent: 20,
                  ),
                  const SizedBox(
                    height: 20,
                  ),
                  CustomDropdown(
                    label: 'Choose Your Profile Type',
                    value: defaultRole,
                    items: selectRole,
                    onChanged: (newValue) {
                      setState(() {
                        defaultRole = newValue;
                      });
                    },
                  ),
                  const SizedBox(
                    height: 20,
                  ),
                  CustomFormField(
                      controller: nameController,
                      placeholder: 'Enter Full Name'),
                  const SizedBox(
                    height: 20,
                  ),
                  CustomFormField(
                      controller: contactController,
                      placeholder: 'Enter Contact Number'),
                  const SizedBox(
                    height: 20,
                  ),
                  CustomFormField(
                      controller: emailController, placeholder: 'Enter Email'),
                  const SizedBox(
                    height: 20,
                  ),
                  CustomFormField(
                      controller: addressController,
                      placeholder: 'Enter Home Address'),
                  const SizedBox(
                    height: 20,
                  ),
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                        backgroundColor:
                            Theme.of(context).colorScheme.secondary,
                        foregroundColor: Colors.white),
                    onPressed: isLoading ? null : createUserProfile,
                    child: isLoading
                        ? const SizedBox(
                            height: 20,
                            width: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : const Text(
                            'Save Details',
                            style: TextStyle(fontWeight: FontWeight.bold),
                          ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
