// import 'package:flutter/material.dart';
// import 'package:provider/provider.dart';
// import 'package:recipe/screens/onboarding/onboarding_provider.dart';
// import 'package:recipe/shared/custom_button.dart';

// class PersonalInfoTab extends StatelessWidget {
//   const PersonalInfoTab({super.key});

//   @override
//   Widget build(BuildContext context) {
//     final provider = Provider.of<OnboardingProvider>(context);

//     return Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         const Text(
//           'Personal & Insurance Information',
//           style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
//         ),
//         const SizedBox(height: 16),

//         // Question 1: Health Insurance
//         const Text(
//           'What type of health insurance do you have?',
//           style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
//         ),
//         ...[
//           'Private Insurance',
//           'Medicare',
//           'Medicaid',
//           'No Insurance',
//           'Other'
//         ].map(
//           (option) => RadioListTile<String>(
//             title: Text(option),
//             value: option,
//             groupValue: provider.healthInsuranceAnswer,
//             onChanged: (value) {
//               provider.selectHealthInsurance(value!);
//             },
//           ),
//         ),
//         const SizedBox(height: 16),

//         // Question 2: Primary Care Physician
//         const Text(
//           'Do you currently have a primary care physician (PCP)?',
//           style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
//         ),
//         ...['Yes', 'No'].map(
//           (option) => RadioListTile<String>(
//             title: Text(option),
//             value: option,
//             groupValue: provider.primaryCarePhysicianAnswer,
//             onChanged: (value) {
//               provider.selectPrimaryCarePhysician(value!);
//             },
//           ),
//         ),
//         const SizedBox(
//           height: 30,
//         ),

//         CustomButton(
//           onPressed: () async {
//             provider.moveNext();
//           },
//           text: "Next",
//         ),
//         const SizedBox(
//           height: 20,
//         ),
//         Text(
//           'Total Coins: ${provider.totalCoins}',
//           style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
//         ),
//       ],
//     );
//   }
// }

import 'package:flutter/material.dart';
import 'package:flutter_typeahead/flutter_typeahead.dart';
// import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:geolocator/geolocator.dart';
import 'package:http/http.dart' as http;
import 'package:provider/provider.dart';
import 'dart:convert';
import '../../../providers/onboarding_provider.dart';
import '../../utils/theme.dart';

class CitySearchScreen extends StatefulWidget {
  @override
  _CitySearchScreenState createState() => _CitySearchScreenState();
}

class _CitySearchScreenState extends State<CitySearchScreen> {
  final List<String> cities = [];
  String query = '';
  bool isLoading = false;
  TextEditingController controller = TextEditingController();

  Future<void> fetchCities(String query) async {
    setState(() {
      isLoading = true;
    });

    final String apiKey = 'pk.2314011bcbb79fb0a45a68342467b1d6';
    final response = await http.get(Uri.parse(
        'https://us1.locationiq.com/v1/autocomplete.php?key=$apiKey&q=$query&format=json'));

    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      setState(() {
        cities.clear();
        for (var city in data) {
          cities.add(city['display_name']);
        }
        print("Cities---------------$cities");
        isLoading = false;
      });
    } else {
      setState(() {
        isLoading = false;
      });
      throw Exception('Failed to load cities');
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<OnboardingProvider>(context);
    double screenWidth = MediaQuery.of(context).size.width;
    int crossAxisCount = screenWidth < 600
        ? 3
        : screenWidth < 900
            ? 4
            : 6;

    return Scaffold(
      backgroundColor: Colors.white,
      body: Padding(
        padding: EdgeInsets.all(12),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            InkWell(
              onTap: () {
                fetchCities(controller.text);
              },
              child: Text(
                'Where do you live?',
                style: ThemeText.mediumText
                    .copyWith(fontSize: 16, fontWeight: FontWeight.w500),
                textAlign: TextAlign.center,
              ),
            ),
            SizedBox(height: 16),
            TypeAheadField<String>(
              suggestionsCallback: (pattern) async {
                if (pattern.isEmpty) {
                  return controller.text.isNotEmpty ? [controller.text] : [];
                }

                await fetchCities(pattern);
                return cities;
              },
              itemBuilder: (context, String suggestion) {
                return ListTile(title: Text(suggestion));
              },
              onSelected: (String suggestion) {
                controller.text = suggestion;
                provider.selectedCity = suggestion;
              },
              controller: controller,
              builder: (context, textEditingController, focusNode) {
                return TextField(
                  controller: textEditingController,
                  focusNode: focusNode,
                  decoration: InputDecoration(
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(2),
                    ),
                    contentPadding:
                    EdgeInsets.symmetric(horizontal: 12.0, vertical: 8.0),
                    hintText: "Search for your city...",
                    suffixIcon: Icon(Icons.search),
                  ),
                );
              },
            ),

            // isLoading
            //     ? const Center(child: CircularProgressIndicator())
            //     : Expanded(
            //         child: LayoutBuilder(
            //           builder: (context, constraints) {
            //             final cardHeight = constraints.maxWidth /
            //                 crossAxisCount *
            //                 0.8; // Adjust card height dynamically
            //             return GridView.builder(
            //               gridDelegate:
            //                   SliverGridDelegateWithFixedCrossAxisCount(
            //                 crossAxisCount: crossAxisCount,
            //                 crossAxisSpacing: 10.w,
            //                 mainAxisSpacing: 10.w,
            //                 childAspectRatio:
            //                     1, // Keep square aspect ratio, adjust if needed
            //               ),
            //               itemCount: cities.length,
            //               itemBuilder: (context, index) {
            //                 final isSelected =
            //                     provider.selectedCity == cities[index];
            //                 return GestureDetector(
            //                   onTap: () {
            //                     provider.selectCity(cities[index]);
            //                   },
            //                   child: Card(
            //                     elevation: isSelected ? 6 : 2,
            //                     color: isSelected ? Colors.black : Colors.white,
            //                     shape: RoundedRectangleBorder(
            //                       borderRadius: BorderRadius.circular(10),
            //                     ),
            //                     child: Container(
            //                       height: cardHeight, // Responsive height
            //                       padding: EdgeInsets.symmetric(
            //                           horizontal: 8.w, vertical: 12.h),
            //                       alignment: Alignment.center,
            //                       child: Text(
            //                         cities[index].length > 40
            //                             ? '${cities[index].substring(0, 40)}...'
            //                             : cities[index],
            //                         textAlign: TextAlign.center,
            //                         style: ThemeText.mediumText.copyWith(
            //                           fontSize: 12.sp,
            //                           fontWeight: FontWeight.w500,
            //                           color: isSelected
            //                               ? Colors.white
            //                               : Colors.black,
            //                         ),
            //                       ),
            //                     ),
            //                   ),
            //                 );
            //               },
            //             );
            //           },
            //         ),
            //       ),
          ],
        ),
      ),
    );
  }
}
