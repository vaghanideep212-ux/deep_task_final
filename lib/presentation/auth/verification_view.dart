import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'bloc/auth_bloc.dart';
import 'bloc/auth_event.dart';
import 'bloc/auth_state.dart';
import 'new_password_view.dart';
import 'widgets/primary_button.dart';

class VerificationView extends StatefulWidget {
  const VerificationView({super.key});

  @override
  State<VerificationView> createState() => _VerificationViewState();
}

class _VerificationViewState extends State<VerificationView> {
  String _code = "7423";

  @override
  Widget build(BuildContext context) {
    return BlocListener<AuthBloc, AuthState>(
      listener: (context, state) {
        if (state is VerificationSuccess) {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => const NewPasswordView(),
            ),
          );
        } else if (state is AuthFailure) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.error),
              backgroundColor: Colors.redAccent,
              behavior: SnackBarBehavior.floating,
            ),
          );
        }
      },
      child: Scaffold(
        backgroundColor: Colors.white,
        body: SafeArea(
          child: Column(
            children: [
              // Top Bar with Back Button
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 10.0),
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

              // Scrollable Content
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(horizontal: 24.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const SizedBox(height: 10),
                      const Center(
                        child: Text(
                          "Verification Code",
                          style: TextStyle(
                            fontSize: 28,
                            fontWeight: FontWeight.bold,
                            color: Colors.black87,
                          ),
                        ),
                      ),
                      const SizedBox(height: 30),

                      // Illustration Image (Local asset)
                      Center(
                        child: Image.asset(
                          "assets/images/cloud_lock.png",
                          height: 160,
                          fit: BoxFit.contain,
                          errorBuilder: (context, error, stackTrace) {
                            return Container(
                              height: 160,
                              width: 160,
                              decoration: BoxDecoration(
                                color: const Color(0xffF2EEFF),
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: const Icon(
                                Icons.lock_reset,
                                size: 80,
                                color: Color(0xff8E67FF),
                              ),
                            );
                          },
                        ),
                      ),
                      const SizedBox(height: 40),

                      // Code Fields Row
                      OTPInputRow(
                        onCodeChanged: (code) {
                          _code = code;
                        },
                      ),
                      const SizedBox(height: 60),

                      // Timer & Resend
                      BlocBuilder<AuthBloc, AuthState>(
                        buildWhen: (previous, current) =>
                            current is VerificationPending,
                        builder: (context, state) {
                          int secondsRemaining = 20;
                          bool isResendEnabled = false;
                          String email = '';

                          if (state is VerificationPending) {
                            secondsRemaining = state.secondsRemaining;
                            isResendEnabled = state.isResendEnabled;
                            email = state.email;
                          }

                          final minutes = (secondsRemaining ~/ 60)
                              .toString()
                              .padLeft(2, '0');
                          final seconds = (secondsRemaining % 60)
                              .toString()
                              .padLeft(2, '0');
                          final timeStr = "$minutes:$seconds";

                          return Center(
                            child: isResendEnabled
                                ? GestureDetector(
                                    onTap: () {
                                      context.read<AuthBloc>().add(
                                            ResendCodeRequested(email: email),
                                          );
                                    },
                                    child: const Text(
                                      "Resend confirmation code.",
                                      style: TextStyle(
                                        color: Color(0xff8E67FF),
                                        fontSize: 14,
                                        fontWeight: FontWeight.bold,
                                        decoration: TextDecoration.underline,
                                      ),
                                    ),
                                  )
                                : RichText(
                                    text: TextSpan(
                                      style: const TextStyle(
                                        color: Colors.grey,
                                        fontSize: 14,
                                      ),
                                      children: [
                                        TextSpan(
                                          text: "$timeStr ",
                                          style: const TextStyle(
                                            fontWeight: FontWeight.bold,
                                            color: Colors.black87,
                                          ),
                                        ),
                                        const TextSpan(
                                          text: "resend confirmation code.",
                                        ),
                                      ],
                                    ),
                                  ),
                          );
                        },
                      ),
                      const SizedBox(height: 20),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
        // Anchored Confirm Code Button
        bottomNavigationBar: BlocBuilder<AuthBloc, AuthState>(
          builder: (context, state) {
            final isLoading = state is AuthLoading;
            return Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 15.0),
              child: PrimaryButton(
                text: "Confirm Code",
                isLoading: isLoading,
                borderRadius: BorderRadius.zero, // Match flat footer
                onPressed: () {
                  if (_code.length < 4) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text("Please enter a 4-digit code"),
                        backgroundColor: Colors.redAccent,
                        behavior: SnackBarBehavior.floating,
                      ),
                    );
                    return;
                  }
                  context.read<AuthBloc>().add(
                        VerificationCodeSubmitted(code: _code),
                      );
                },
              ),
            );
          },
        ),
      ),
    );
  }
}

class OTPInputRow extends StatefulWidget {
  final ValueChanged<String> onCodeChanged;

  const OTPInputRow({super.key, required this.onCodeChanged});

  @override
  State<OTPInputRow> createState() => _OTPInputRowState();
}

class _OTPInputRowState extends State<OTPInputRow> {
  final List<TextEditingController> _controllers =
      List.generate(4, (_) => TextEditingController());
  final List<FocusNode> _focusNodes = List.generate(4, (_) => FocusNode());

  @override
  void initState() {
    super.initState();
    _controllers[0].text = "7";
    _controllers[1].text = "4";
    _controllers[2].text = "2";
    _controllers[3].text = "3";

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _updateCode();
    });
  }

  void _updateCode() {
    final code = _controllers.map((c) => c.text).join();
    widget.onCodeChanged(code);
  }

  @override
  void dispose() {
    for (var controller in _controllers) {
      controller.dispose();
    }
    for (var node in _focusNodes) {
      node.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: List.generate(4, (index) {
        return Container(
          width: 60,
          height: 65,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: Colors.grey.shade200,
              width: 1.5,
            ),
          ),
          child: Center(
            child: TextField(
              controller: _controllers[index],
              focusNode: _focusNodes[index],
              keyboardType: TextInputType.number,
              textAlign: TextAlign.center,
              maxLength: 1,
              style: const TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: Colors.black87,
              ),
              decoration: const InputDecoration(
                counterText: "",
                border: InputBorder.none,
                contentPadding: EdgeInsets.zero,
              ),
              onChanged: (value) {
                _updateCode();
                if (value.isNotEmpty && index < 3) {
                  _focusNodes[index + 1].requestFocus();
                } else if (value.isEmpty && index > 0) {
                  _focusNodes[index - 1].requestFocus();
                }
              },
            ),
          ),
        );
      }),
    );
  }
}
