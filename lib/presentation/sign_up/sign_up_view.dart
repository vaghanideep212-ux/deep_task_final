import 'package:flutter/material.dart';
import '../auth/welcome_view.dart';
import '../auth/widgets/auth_text_field.dart';
import '../auth/widgets/primary_button.dart';

class SignUpView extends StatefulWidget {
  const SignUpView({super.key});

  @override
  State<SignUpView> createState() => _SignUpViewState();
}

class _SignUpViewState extends State<SignUpView> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _usernameController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final ValueNotifier<bool> _rememberMeNotifier = ValueNotifier<bool>(true);

  @override
  void dispose() {
    _usernameController.dispose();
    _passwordController.dispose();
    _emailController.dispose();
    _rememberMeNotifier.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Form(
          key: _formKey,
          autovalidateMode: AutovalidateMode.onUserInteraction,
          child: Column(
            children: [
              // Top Back Button
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 10.0),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: Navigator.canPop(context)
                      ? GestureDetector(
                          onTap: () => Navigator.pop(context),
                          child: Container(
                            width: 45,
                            height: 45,
                            decoration: BoxDecoration(
                              color: Colors.grey.shade100,
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.arrow_back,
                              color: Colors.black87,
                              size: 22,
                            ),
                          ),
                        )
                      : const SizedBox(height: 45),
                ),
              ),

              // Scrollable Body Content
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(horizontal: 24.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 20),
                      const Center(
                        child: Text(
                          "Sign Up",
                          style: TextStyle(
                            fontSize: 28,
                            fontWeight: FontWeight.bold,
                            color: Colors.black87,
                          ),
                        ),
                      ),
                      const SizedBox(height: 40),

                      // Username
                      AuthTextField(
                        label: "Username",
                        controller: _usernameController,
                        hintText: "Enter your username",
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return "Username is required";
                          }
                          if (value.trim().length < 3) {
                            return "Username must be at least 3 characters";
                          }
                          return null;
                        },
                        suffix: const Icon(
                          Icons.check,
                          color: Colors.green,
                          size: 18,
                        ),
                      ),
                      const SizedBox(height: 20),

                      // Password
                      AuthTextField(
                        label: "Password",
                        controller: _passwordController,
                        obscureText: true,
                        hintText: "Enter your password",
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return "Password is required";
                          }
                          if (value.length < 6) {
                            return "Password must be at least 6 characters";
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 20),

                      // Email Address
                      AuthTextField(
                        label: "Email Address",
                        controller: _emailController,
                        keyboardType: TextInputType.emailAddress,
                        hintText: "Enter your email address",
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return "Email address is required";
                          }
                          final emailRegex = RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$');
                          if (!emailRegex.hasMatch(value.trim())) {
                            return "Please enter a valid email address";
                          }
                          return null;
                        },
                        suffix: const Icon(
                          Icons.mail_outline,
                          color: Colors.grey,
                          size: 18,
                        ),
                      ),
                      const SizedBox(height: 25),

                      // Remember me switch
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            "Remember me",
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w500,
                              color: Colors.black87,
                            ),
                          ),
                          ValueListenableBuilder<bool>(
                            valueListenable: _rememberMeNotifier,
                            builder: (context, rememberMe, child) {
                              return Switch(
                                value: rememberMe,
                                activeTrackColor: Colors.green,
                                inactiveThumbColor: Colors.grey.shade400,
                                inactiveTrackColor: Colors.grey.shade200,
                                onChanged: (value) {
                                  _rememberMeNotifier.value = value;
                                },
                              );
                            },
                          ),
                        ],
                      ),
                      const SizedBox(height: 40),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
      // Anchored Action Buttons at Bottom
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 10.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              PrimaryButton(
                text: "Sign Up",
                onPressed: () {
                  if (_formKey.currentState!.validate()) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text("Account created successfully! Please log in."),
                        backgroundColor: Color(0xff8E67FF),
                        behavior: SnackBarBehavior.floating,
                      ),
                    );
                    Navigator.pushReplacement(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const WelcomeView(),
                        settings: const RouteSettings(name: 'WelcomeView'),
                      ),
                    );
                  }
                },
              ),
              const SizedBox(height: 15),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text(
                    "Already have an account? ",
                    style: TextStyle(color: Colors.grey),
                  ),
                  GestureDetector(
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const WelcomeView(),
                          settings: const RouteSettings(name: 'WelcomeView'),
                        ),
                      );
                    },
                    child: const Text(
                      "Login",
                      style: TextStyle(
                        color: Color(0xff8E67FF),
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
            ],
          ),
        ),
      ),
    );
  }
}