// import 'package:flutter/material.dart';
// import 'package:google_fonts/google_fonts.dart';

// class ForgotPassword extends StatelessWidget {
//   const ForgotPassword({super.key});

//   @override
//   Widget build(BuildContext context) {
//     final theme = Theme.of(context);

//     return Scaffold(
//       appBar: AppBar(
//         leading: IconButton(
//           icon: const Icon(Icons.arrow_back, color: Colors.white),
//           onPressed: () {
//             Navigator.of(context).pop();
//           },
//         ),
//         title: Text(
//           "Forgot Password",
//           style: GoogleFonts.poppins(
//             fontWeight: FontWeight.bold,
//             color: Colors.white,
//             fontSize: 18,
//           ),
//         ),
//         backgroundColor: theme.primaryColor,
//         foregroundColor: Colors.white,
//         elevation: 1.0,
//         centerTitle: true,
//       ),
//       body: Container(
//         padding: const EdgeInsets.symmetric(horizontal: 40),
//         child: Column(
//           children: [
//             Container(
//               alignment: Alignment.center,
//               height: 150,
//               width: 150,
//               child: Image.asset("assets/images/forgot.jpeg"),
//             ),
//             const SizedBox(
//               height: 40,
//             ),
//             Text(
//               "To request for a new one, type your email address below. A link to reset the password will be sent to the email",
//               textAlign: TextAlign.center,
//               style: GoogleFonts.poppins(),
//             ),
//             const SizedBox(
//               height: 40,
//             ),
//             // AuthTextfield(
//             //   keyboardType: TextInputType.emailAddress,
//             //   fontSize: 15,
//             //   icon: Icons.alternate_email,
//             //   iconSize: 15,
//             //   labelText: "Enter your Email",
//             //   labelSize: 15,
//             //   obsureText: false,
//             // ),
//             const SizedBox(
//               height: 20,
//             ),
//             SizedBox(
//               width: double.infinity,
//               child: ElevatedButton(
//                 onPressed: () {},
//                 style: ElevatedButton.styleFrom(
//                   backgroundColor: theme.primaryColor,
//                   padding: const EdgeInsets.symmetric(vertical: 15),
//                   textStyle: const TextStyle(
//                     fontSize: 18,
//                   ),
//                   shape: RoundedRectangleBorder(
//                     borderRadius: BorderRadius.circular(10),
//                   ),
//                 ),
//                 child: const Text(
//                   "Send",
//                   style: TextStyle(color: Colors.white),
//                 ),
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
// }
