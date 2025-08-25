import 'package:digitalcashbook/views/registrationscreen/login_screen.dart';
import 'package:digitalcashbook/views/widgets/custom_text.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class SignUpScreen extends StatefulWidget {
  const SignUpScreen({super.key});

  @override
  State<SignUpScreen> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends State<SignUpScreen> {
  final _formKey = GlobalKey<FormState>();
  TextEditingController fullNamecontroller = TextEditingController();
  TextEditingController emailcontroller = TextEditingController();
  TextEditingController passwordcontroller = TextEditingController();
  TextEditingController confirmpasswordcontroller = TextEditingController();
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
        appBar: AppBar(
          title: Text(
            "CashBook Registration",
            style: GoogleFonts.poppins(
                fontWeight: FontWeight.bold, color: Colors.white),
          ),
          centerTitle: true,
          backgroundColor: theme.primaryColor,
          foregroundColor: Colors.white,
        ),
        body: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(40),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.start,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(
                  height: 50,
                ),
                Center(
                  child: const CustomText(
                    text: "Sign-up  to Digital CashBook",
                  ),
                ),
                const SizedBox(
                  height: 30,
                ),
                Form(
                  key: _formKey,
                  child: Column(children: [
                    TextFormField(
                      controller: fullNamecontroller,
                      textAlign: TextAlign.start,
                      textInputAction: TextInputAction.none,
                      style: GoogleFonts.poppins(
                          color: Colors.black, fontSize: 14),
                      decoration: InputDecoration(
                        fillColor: const Color(0xffE7E7F2),
                        filled: true,
                        prefixIcon: const Icon(
                          Icons.alternate_email,
                          size: 15,
                        ),
                        label: const Text("Full Name"),
                        labelStyle: GoogleFonts.poppins(
                            color: Colors.black, fontSize: 14),
                        floatingLabelBehavior: FloatingLabelBehavior.never,
                        border: OutlineInputBorder(
                          borderSide: BorderSide.none,
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Please enter your full name';
                        }
                        return null;
                      },
                    ),
                    // Add other form fields here

                    const SizedBox(
                      height: 15,
                    ),
                    TextFormField(
                      controller: emailcontroller,
                      textAlign: TextAlign.start,
                      style: GoogleFonts.poppins(
                          color: Colors.black, fontSize: 14),
                      decoration: InputDecoration(
                        fillColor: const Color(0xffE7E7F2),
                        filled: true,
                        prefixIcon: const Icon(
                          Icons.alternate_email,
                          size: 15,
                        ),
                        label: const Text("Email"),
                        labelStyle: GoogleFonts.poppins(
                            color: Colors.black, fontSize: 14),
                        floatingLabelBehavior: FloatingLabelBehavior.never,
                        border: OutlineInputBorder(
                          borderSide: BorderSide.none,
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'enter email';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(
                      height: 15,
                    ),
                    TextField(
                      controller: passwordcontroller,
                      textAlign: TextAlign.start,
                      textInputAction: TextInputAction.none,
                      keyboardType: TextInputType.text,
                      style: GoogleFonts.poppins(
                          color: Colors.black, fontSize: 14),
                      obscureText: true,
                      decoration: InputDecoration(
                        fillColor: const Color(0xffE7E7F2),
                        filled: true,
                        prefixIcon: const Icon(
                          Icons.password,
                          size: 15,
                        ),
                        label: const Text(
                          "Passwordd",
                        ),
                        labelStyle: GoogleFonts.poppins(
                            color: Colors.black, fontSize: 14),
                        floatingLabelBehavior: FloatingLabelBehavior.never,
                        border: OutlineInputBorder(
                          borderSide: BorderSide.none,
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                    ),
                    const SizedBox(
                      height: 15,
                    ),
                    TextField(
                      controller: confirmpasswordcontroller,
                      textAlign: TextAlign.start,
                      textInputAction: TextInputAction.none,
                      keyboardType: TextInputType.text,
                      style: GoogleFonts.poppins(
                          color: Colors.black, fontSize: 14),
                      obscureText: true,
                      decoration: InputDecoration(
                        fillColor: const Color(0xffE7E7F2),
                        filled: true,
                        prefixIcon: const Icon(
                          Icons.password,
                          size: 15,
                        ),
                        label: const Text(
                          "Confirm Password",
                        ),
                        labelStyle: GoogleFonts.poppins(
                            color: Colors.black, fontSize: 14),
                        floatingLabelBehavior: FloatingLabelBehavior.never,
                        border: OutlineInputBorder(
                          borderSide: BorderSide.none,
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                    ),
                    const SizedBox(
                      height: 20,
                    ),

                    const SizedBox(
                      height: 20,
                    ),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: theme.primaryColor,
                          padding: const EdgeInsets.symmetric(vertical: 15),
                          textStyle: const TextStyle(fontSize: 18),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                        onPressed: () {},
                        child: Text("Signup"),
                      ),
                    ),
                  ]),
                ),
                const SizedBox(
                  height: 20,
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Text("Back To Login"),
                    TextButton(
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => LoginScreen(),
                          ),
                        );
                      },
                      child: const Text("Login"),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ));
  }
}
