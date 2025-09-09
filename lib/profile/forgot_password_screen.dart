// import 'package:flutter/material.dart';

// class ForgotPasswordScreen extends StatefulWidget {
//   const ForgotPasswordScreen({Key? key}) : super(key: key);

//   @override
//   _ForgotPasswordScreenState createState() => _ForgotPasswordScreenState();
// }

// class _ForgotPasswordScreenState extends State<ForgotPasswordScreen>
//     with SingleTickerProviderStateMixin {
//   final TextEditingController _emailController = TextEditingController();
//   final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
//   bool _loading = false;
//   late AnimationController _animationController;
//   late Animation<double> _animation;

//   @override
//   void initState() {
//     super.initState();

//     // Initialize the animation controller
//     _animationController = AnimationController(
//         vsync: this, duration: const Duration(milliseconds: 500));

//     // Create a Tween animation for the vertical position
//     _animation = Tween<double>(begin: -100, end: 0).animate(
//       CurvedAnimation(
//         parent: _animationController,
//         curve: Curves.easeOut,
//       ),
//     );

//     // Start the animation when the widget is built
//     _animationController.forward();
//   }

//   @override
//   void dispose() {
//     _animationController.dispose();
//     super.dispose();
//   }

//   @override
//   Widget build(BuildContext context) {
//     final ThemeData themeData = getThemeData(context);
//     final width = MediaQuery.of(context).size.width;
//     final height = MediaQuery.of(context).size.height;
//     return Scaffold(
//       appBar: AppBar(
//         leading: IconButton(
//           icon: Icon(
//               // Use the iOS back icon
//               Icons.arrow_back_ios,
//               color: themeData.brightness == Brightness.light
//                   ? LightAppColors.btnText
//                   : DarkAppColors.primary),
//           onPressed: () {
//             Get.back();
//           },
//         ),
//         // Other properties...
//         title: const Text('Forgot Password'),
//       ),
//       body: SafeArea(
//         child: SingleChildScrollView(
//           child: Padding(
//             padding: const EdgeInsets.all(16.0),
//             child: Form(
//               key: _formKey,
//               child: Column(
//                 crossAxisAlignment: CrossAxisAlignment.stretch,
//                 children: [
//                   const SizedBox(height: 20),
//                   Image.asset(
//                     'assets/images/reset-password.png',
//                     height: height * .3,
//                     width: width * .3,
//                     // adjust height as needed
//                   ),
//                   const SizedBox(
//                     height: 5,
//                   ),
//                   Text(
//                     'Forgot Password',
//                     style: themeData.textTheme.displaySmall,
//                     textAlign: TextAlign.center,
//                   ),
//                   const SizedBox(
//                     height: 5,
//                   ),
//                   Text(
//                     'No worries! Enter your email address below, and we\'ll send you a link to reset your password.',
//                     style: themeData.textTheme.bodyMedium,
//                     textAlign: TextAlign.center,
//                   ),
//                   const SizedBox(height: 20),
//                   TextFormField(
//                     controller: _emailController,
//                     keyboardType: TextInputType.emailAddress,
//                     decoration: const InputDecoration(
//                       prefixIcon: Icon(Icons.email),
//                       labelText: 'Email',
//                     ),
//                     style: TextStyle(fontSize: 16),
//                     validator: (value) {
//                       if (value == null ||
//                           !value.contains('@') ||
//                           !value.contains('.')) {
//                         return 'Please enter a valid email address.';
//                       }
//                       return null;
//                     },
//                   ),
//                   const SizedBox(height: 20),
//                   ElevatedButton(
//                     onPressed: () async {
//                       if (_formKey.currentState?.validate() == true) {
//                         setState(() {
//                           _loading = true;
//                         });

//                         // Call the forgot password method from your Firebase service
//                         bool emailSent = await FirebaseService().forgotPassword(
//                           email: _emailController.text,
//                         );

//                         await Future.delayed(const Duration(seconds: 2));
//                         print('emailSent: $emailSent');
//                         setState(() {
//                           _loading = false;
//                         });

//                         // Show a pop-up dialog based on whether the email was sent or not
//                         showDialog(
//                           context: context,
//                           builder: (BuildContext context) {
//                             return AlertDialog(
//                               title: Text(
//                                 emailSent
//                                     ? 'Password Reset Email Sent'
//                                     : 'Error Sending Email',
//                               ),
//                               content: Text(
//                                 emailSent
//                                     ? 'Please check your email inbox or spam folder to reset your password.'
//                                     : 'No user found with the provided email. Please check your email or register for a new account.',
//                               ),
//                               actions: [
//                                 TextButton(
//                                   onPressed: () {
//                                     Navigator.of(context).pop();
//                                   },
//                                   child: const Text('OK'),
//                                 ),
//                               ],
//                             );
//                           },
//                         );
//                       }
//                     },
//                     child: Text('Reset Password'),
//                   ),
//                 ],
//               ),
//             ),
//           ),
//         ),
//       ),
//     );
//   }
// }
