// import 'package:flutter/material.dart';
// import 'package:provider/provider.dart';
// import '../../providers/onboarding_provider.dart';

// class InterestsScreen extends StatelessWidget {
//   final List<String> interestOptions = [
//     "Cooking",
//     "Yoga",
//     "Running",
//     "Basketball",
//     "Meditation",
//     "Dancing",
//     "Reading",
//     "Travel",
//   ];

//   @override
//   Widget build(BuildContext context) {
//     final provider = Provider.of<OnboardingProvider>(context);

//     return Scaffold(
//       backgroundColor: Colors.white,
//       body: Padding(
//         padding: const EdgeInsets.all(16.0),
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             const SizedBox(height: 20),
//             const Text(
//               "Select Your Interests",
//               style: TextStyle(
//                 fontSize: 22,
//                 fontWeight: FontWeight.bold,
//                 color: Colors.black87,
//               ),
//             ),
//             const SizedBox(height: 20),

//             Wrap(
//               spacing: 10,
//               runSpacing: 10,
//               children: interestOptions.map((interest) {
//                 final isSelected =
//                     provider.selectedInterests.contains(interest);

//                 return GestureDetector(
//                   onTap: () {
//                     provider.toggleInterest(interest);
//                   },
//                   child: Container(
//                     padding: const EdgeInsets.symmetric(
//                         horizontal: 20, vertical: 12),
//                     decoration: BoxDecoration(
//                       color: isSelected ? Colors.green : Colors.white,
//                       borderRadius: BorderRadius.circular(25),
//                       border: Border.all(color: Colors.green),
//                       boxShadow: [
//                         BoxShadow(
//                           color: isSelected
//                               ? Colors.green.withOpacity(0.5)
//                               : Colors.grey.withOpacity(0.3),
//                           blurRadius: 8,
//                           offset: const Offset(0, 4),
//                         ),
//                       ],
//                     ),
//                     child: Text(
//                       interest,
//                       style: TextStyle(
//                         fontSize: 16,
//                         fontWeight: FontWeight.w600,
//                         color: isSelected ? Colors.white : Colors.green,
//                       ),
//                     ),
//                   ),
//                 );
//               }).toList(),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
// }
