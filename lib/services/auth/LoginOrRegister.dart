import 'package:flutter/material.dart';
import '../../pages/loginPage.dart';
import '../../pages/registerPage.dart';

class LoginOrRegister extends StatefulWidget {
  const LoginOrRegister({super.key});
  @override
  State<LoginOrRegister> createState() => _LoginOrRegisterState();
}

class _LoginOrRegisterState extends State<LoginOrRegister> {
  // Initially, show the login form
  bool showLoginForm = true;

  void toggleForm() {
    setState(() {
      showLoginForm = !showLoginForm;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (showLoginForm) {
      return LoginPage(onTap: toggleForm);
    } else {
      return Register(onTap: toggleForm);
    }
  }
}
