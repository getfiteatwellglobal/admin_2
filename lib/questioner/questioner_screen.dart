import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/questioner_provider.dart';
import '../widget/questioner_widget/Lifestyletab.dart';
import '../widget/questioner_widget/ReadinessSupporttab.dart';
import '../widget/questioner_widget/healthchalllangetab.dart';
import '../widget/questioner_widget/medical_history.dart';
import '../widget/questioner_widget/personalinfotab.dart';

class QuestionerScreen extends StatefulWidget {
  const QuestionerScreen({super.key});

  @override
  State<QuestionerScreen> createState() => _QuestionerScreenState();
}

class _QuestionerScreenState extends State<QuestionerScreen> {
  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<QuestionerProvider>(context);
    final pageTitles = [
      "Personal Information",
      "Medical History",
      "Lifestyle",
      "Health Challenges",
      "Readiness & Support"
    ];

    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        automaticallyImplyLeading: false,
        backgroundColor: Colors.white,
        elevation: 1,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () {
            if (provider.currentPage > 0) {
              provider.moveBack();
            } else {
              Navigator.of(context).pop();
            }
          },
        ),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            AnimatedSwitcher(
              duration: const Duration(milliseconds: 300),
              transitionBuilder: (Widget child, Animation<double> animation) {
                return FadeTransition(opacity: animation, child: child);
              },
              child: Text(
                pageTitles[provider.currentPage],
                key: ValueKey<int>(provider.currentPage),
                style: const TextStyle(
                  color: Colors.black,
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            const SizedBox(height: 8),
            LinearProgressIndicator(
              value: (provider.currentPage + 1) / provider.totalPage,
              backgroundColor: Colors.grey[200],
              valueColor:
                  const AlwaysStoppedAnimation<Color>(Color(0xFF76B927)),
              minHeight: 4,
            ),
          ],
        ),
        leadingWidth: 40,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
            child: Column(
              children: [
                AnimatedSwitcher(
                  duration: const Duration(milliseconds: 400),
                  transitionBuilder:
                      (Widget child, Animation<double> animation) {
                    return SlideTransition(
                      position: Tween<Offset>(
                        begin: const Offset(0.2, 0),
                        end: Offset.zero,
                      ).animate(CurvedAnimation(
                        parent: animation,
                        curve: Curves.easeOutQuart,
                      )),
                      child: FadeTransition(
                        opacity: animation,
                        child: child,
                      ),
                    );
                  },
                  child: Container(
                    key: ValueKey<int>(provider.currentPage),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.05),
                          blurRadius: 12,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    padding: const EdgeInsets.all(24),
                    child: _buildCurrentTab(provider),
                  ),
                ),
                const SizedBox(height: 30),
                Row(
                  children: [
                    if (provider.currentPage > 0)
                      Expanded(
                        child: AnimatedOpacity(
                          opacity: provider.currentPage > 0 ? 1.0 : 0.0,
                          duration: const Duration(milliseconds: 300),
                          child: OutlinedButton(
                            onPressed: provider.moveBack,
                            style: OutlinedButton.styleFrom(
                              padding: const EdgeInsets.symmetric(vertical: 16),
                              side: const BorderSide(
                                  color: Color(0xFF76B927), width: 1.5),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                              backgroundColor: Colors.white,
                              elevation: 0,
                            ),
                            child: const Text(
                              'Back',
                              style: TextStyle(
                                color: Color(0xFF76B927),
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ),
                      ),
                    if (provider.currentPage > 0) const SizedBox(width: 16),
                    Expanded(
                      child: ElevatedButton(
                        onPressed: () {
                          if (provider.currentPage == provider.totalPage - 1) {
                            provider.saveToFirestore(context);
                          } else {
                            provider.moveNext(context);
                          }
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF76B927),
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          elevation: 2,
                          shadowColor: const Color(0xFF76B927).withOpacity(0.3),
                        ),
                        child: AnimatedSwitcher(
                          duration: const Duration(milliseconds: 200),
                          child: Text(
                            provider.currentPage == provider.totalPage - 1
                                ? 'Submit'
                                : 'Next',
                            key: ValueKey<bool>(
                                provider.currentPage == provider.totalPage - 1),
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildCurrentTab(QuestionerProvider provider) {
    switch (provider.currentPage) {
      case 0:
        return PersonalInfoTab();
      // case 1:
      //   return MedicalHistoryTab();
      case 1:
        return LifeStyleTab();
      case 2:
        return HealthChallengesTab();
      case 3:
        return ReadinessSupportTab();
      default:
        return Container();
    }
  }
}
