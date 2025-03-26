import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'custom_widgets.dart';

class ForgotPassword extends StatefulWidget {
  const ForgotPassword({super.key});

  @override
  State<ForgotPassword> createState() => _ForgotPasswordState();
}

class _ForgotPasswordState extends State<ForgotPassword> {
  final emailController = TextEditingController();

  // Check if the email exists in Firebase Authentication
  Future<bool> isEmailRegistered(String email) async {
    try {
      final signInMethods =
          await FirebaseAuth.instance.fetchSignInMethodsForEmail(email);
      return signInMethods
          .isNotEmpty; // If the list is not empty, the email is registered.
    } catch (e) {
      // Handle any error (e.g., network issue)
      print('Error checking email: $e');
      return false;
    }
  }

  // Reset password method
  Future<void> resetPassword(String email, BuildContext context) async {
    try {
      // First, check if the email is registered with Firebase Auth
      bool emailExists = await isEmailRegistered(email);
      if (emailExists) {
        // If email is registered, send the password reset email
        await FirebaseAuth.instance.sendPasswordResetEmail(email: email);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Password reset email sent!')),
        );
      } else {
        // If the email is not registered, show a message
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('No user found with this email.')),
        );
      }
    } on FirebaseAuthException catch (e) {
      // Handle Firebase errors (e.g., invalid email format)
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: ${e.message}')),
      );
    } catch (e) {
      // Handle any unexpected errors
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text('Something went wrong. Please try again.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            'Enter your registered email to receive a password reset link.',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 10),
          CustomFormField(
              controller: emailController, placeholder: 'Enter Email'),
          const SizedBox(height: 10),
          ElevatedButton(
            onPressed: () {
              // Get the email from the text field and call resetPassword
              String email = emailController.text.trim();
              if (email.isNotEmpty) {
                resetPassword(email, context);
              } else {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Please enter an email')),
                );
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Theme.of(context).colorScheme.tertiary,
              foregroundColor: Colors.white,
            ),
            child: const Text('Send Link'),
          )
        ],
      ),
    );
  }
}
