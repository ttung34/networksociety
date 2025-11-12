import 'package:flutter/material.dart';
import 'package:networksociety/components/button/my_button.dart';
import 'package:networksociety/components/my_load_circle.dart';
import 'package:networksociety/components/text/my_text_field.dart';
import 'package:networksociety/service/auth/auth_service.dart';
import 'package:networksociety/service/data/firestore_service.dart';

class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key, required this.onTap});

  final void Function()? onTap;

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  final TextEditingController emailController = TextEditingController();
  final TextEditingController nameController = TextEditingController();
  final TextEditingController pwController = TextEditingController();
  final TextEditingController confirmPwController = TextEditingController();
  bool obscurePw = true;
  bool confirmObscurePw = true;

  final auth = AuthService();
  final firestore = FirestoreService();

  void register() async {
    if (pwController.text.trim() == confirmPwController.text.trim()) {
      showLoadingCircle(context);

      try {
        await auth.register(
          emailController.text.trim(),
          pwController.text.trim(),
        );
        if (mounted) hideLoadingCircle(context);
        await firestore.saveUserInfoInFirebase(
          name: nameController.text.trim(),
          email: emailController.text.trim(),
        );
      } catch (e) {
        if (mounted) hideLoadingCircle(context);
        if (mounted) {
          showDialog(
            context: context,
            builder: (context) => AlertDialog(title: Text(e.toString())),
          );
        }
      }
    } else {
      showDialog(
        context: context,
        builder: (context) => AlertDialog(title: Text("Password don't match!")),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).colorScheme.surface,
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 25.0),
        child: SafeArea(
          child: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const SizedBox(height: 50),
                Icon(
                  Icons.lock_open_rounded,
                  size: 72,
                  color: Theme.of(context).colorScheme.primary,
                ),

                const SizedBox(height: 50),
                Text(
                  "Let's created an account for you",
                  style: TextStyle(
                    color: Theme.of(context).colorScheme.primary,
                    fontSize: 16,
                  ),
                ),
                const SizedBox(height: 25),
                MyTextField(
                  hintText: "Name",
                  controller: nameController,
                  obscureText: false,
                ),
                const SizedBox(height: 25),
                MyTextField(
                  hintText: "Email",
                  controller: emailController,
                  obscureText: false,
                ),
                const SizedBox(height: 25),
                MyTextField(
                  hintText: "Password",
                  controller: pwController,
                  obscureText: obscurePw,
                  icon: obscurePw
                      ? Icons.visibility_off
                      : Icons.visibility, // đổi icon theo trạng thái
                  onTap: () {
                    setState(() {
                      obscurePw = !obscurePw; // đổi trạng thái khi bấm icon
                    });
                  },
                ),
                const SizedBox(height: 25),
                MyTextField(
                  hintText: "Confirm Password",
                  controller: confirmPwController,
                  obscureText: confirmObscurePw,
                  icon: confirmObscurePw
                      ? Icons.visibility_off
                      : Icons.visibility, // đổi icon theo trạng thái
                  onTap: () {
                    setState(() {
                      confirmObscurePw =
                          !confirmObscurePw; // đổi trạng thái khi bấm icon
                    });
                  },
                ),
                const SizedBox(height: 16),
                MyButton(text: 'Register', onTap: register),

                const SizedBox(height: 50),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      "Already a member?",
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.primary,
                      ),
                    ),
                    const SizedBox(width: 5),
                    GestureDetector(
                      onTap: widget.onTap,
                      child: Text(
                        "Login now",
                        style: TextStyle(
                          color: Theme.of(context).colorScheme.primary,
                          fontWeight: FontWeight.bold,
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
}
