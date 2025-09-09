import 'package:flutter/material.dart';

class TermsAndPrivacyScreen extends StatefulWidget {
  @override
  _TermsAndPrivacyScreenState createState() => _TermsAndPrivacyScreenState();
}

class _TermsAndPrivacyScreenState extends State<TermsAndPrivacyScreen> {
  bool _isAccepted = false; // Track whether the checkbox is checked

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Privacy Policy & Terms"),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "Get Fit Eat Well Mobile App",
                      style:
                          TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                    ),
                    SizedBox(height: 10),
                    Text(
                      "Effective Date: [Today's Date]",
                      style:
                          TextStyle(fontSize: 16, fontStyle: FontStyle.italic),
                    ),
                    SizedBox(height: 20),
                    _sectionTitle("Introduction"),
                    _sectionContent(
                        "Welcome to Get Fit Eat Well (\"the App\"), a wellness marketplace designed to promote health-conscious living through fitness, nutrition, and community engagement. By accessing or using the App, you agree to abide by these Terms and Conditions (\"Terms\"). If you do not agree, please discontinue use immediately."),
                    _sectionTitle("Eligibility"),
                    _sectionContent(
                        "- Users must be at least 18 years old or have parental/guardian consent.\n- Users agree to provide accurate account information and keep login credentials secure."),
                    _sectionTitle(
                        "Wellness Marketplace & Liability Disclaimer"),
                    _sectionContent(
                        "- Get Fit Eat Well does not provide medical advice, treatment, or diagnosis.\n- The App serves as a platform for users to access wellness-related content, challenges, and events.\n- Users should consult their primary physician before making health-related changes.\n- By using the App, you assume full responsibility for any health-related decisions and outcomes."),
                    _sectionTitle("Medical Waiver"),
                    _sectionContent(
                        "- You acknowledge that participating in fitness challenges, meal planning, and wellness activities involves risk.\n- You waive all claims against Get Fit Eat Well, its affiliates, and partners for injuries, adverse reactions, or health conditions arising from participation."),
                    _sectionTitle("HIPAA Compliance & Data Privacy"),
                    _sectionContent(
                        "- Get Fit Eat Well adheres to HIPAA-compliant security standards for handling sensitive health-related information.\n- Health data collected (if applicable) is stored securely in Firebase with encryption.\n- Your data will never be sold or shared without explicit consent.\n- Users can request data deletion by contacting support."),
                  ],
                ),
              ),
            ),
            SizedBox(height: 10),
            // Checkbox for accepting terms
            
            // Accept button
            
          ],
        ),
      ),
    );
  }

  Widget _sectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(top: 16.0, bottom: 8.0),
      child: Text(
        title,
        style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
      ),
    );
  }

  Widget _sectionContent(String content) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10.0),
      child: Text(
        content,
        style: TextStyle(fontSize: 14),
      ),
    );
  }

  void _acceptTermsAndConditions(BuildContext context) {
    // Perform any necessary actions here, such as saving the acceptance status
    // For example, you might save a flag in shared preferences or a database

    // Show a confirmation dialog or snackbar
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text("Terms and conditions accepted!"),
        duration: Duration(seconds: 2),
      ),
    );

    // Navigate back to the previous screen
    Navigator.pop(context, true);
  }
}

void main() {
  runApp(MaterialApp(
    home: TermsAndPrivacyScreen(),
  ));
}
