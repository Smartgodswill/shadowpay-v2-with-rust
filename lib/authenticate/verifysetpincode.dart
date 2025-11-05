import 'dart:async';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:pin_code_fields/pin_code_fields.dart';
import 'package:ratel_wallet/bloc/statemanagement/walletAuth/bloc/wallet_auth_bloc.dart';
import 'package:ratel_wallet/customutils/utils.dart';
import 'package:ratel_wallet/models/userdatamodels.dart';
import 'package:ratel_wallet/mutliplewallet/BitcoinWallet/dashboard/bitcoinhomescreen.dart';
import 'package:ratel_wallet/theme/colors.dart';

class VerifysetpincodeScreen extends StatefulWidget {
  final Usersdatamodels wallet;
  const VerifysetpincodeScreen({super.key, required this.wallet});
  @override
  State<VerifysetpincodeScreen> createState() => _VerifysetpincodeScreenState();
}

class _VerifysetpincodeScreenState extends State<VerifysetpincodeScreen>
    with SingleTickerProviderStateMixin {
  final TextEditingController _pinController = TextEditingController();
  String pinCode = "";
  late Animation<Offset> _slideAnimation;
  late AnimationController _controller;
  bool isObscureText = true;
  bool _isBiometricPrompted = false;
  bool _showPIN = false;
  bool _isLoading = false; // NEW: Track PIN loading

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );
    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, -1),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOutBack));
    Timer(const Duration(milliseconds: 200), () {
      if (mounted) {
        _controller.forward();
      }
    });
    // NEW: Delay biometric prompt until after first build
    WidgetsBinding.instance.addPostFrameCallback((_) => _promptBiometricLogin());
  }

  void _promptBiometricLogin() async {
    if (_isBiometricPrompted || !mounted) return;
    final walletAddress = widget.wallet.bitcoin_address;
    if (walletAddress.isEmpty || !mounted) return;

    _isBiometricPrompted = true;

    // NEW: Guard against unmounted context
    if (!mounted) return;

    // Ask user if they want to use fingerprint login
    final enableBiometric = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: kblackcolor,
        title: Text(
          tr('use_fingerprint_login_text'),
          style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              tr('would_you_like_to_use_fingerprint_login_text'),
              style: const TextStyle(color: Colors.white70),
            ),
            const SizedBox(height: 8),
            Text(
              'Fingerprint stays on your device—no data is stored or shared.',
              style: TextStyle(color: Colors.grey, fontSize: 12),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(tr('no_text'), style: const TextStyle(color: Colors.redAccent)),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(tr('yes_text'), style: const TextStyle(color: Colors.greenAccent)),
          ),
        ],
      ),
    );

    if (!mounted) return;

    if (enableBiometric == true) {
      // Dispatch biometric login event
      context.read<WalletAuthBloc>().add(
            TryBiometricLoginEvent(walletAddress: walletAddress),
          );
    } else {
      // If user declined, show PIN input directly
      if (mounted) setState(() => _showPIN = true);
    }
  }

  void _onNumberPressed(String number) {
    if (pinCode.length < 6) {
      setState(() {
        pinCode += number;
        _pinController.text = pinCode;
      });
    }
  }

  void _onBackspacePressed() {
    if (pinCode.isNotEmpty) {
      setState(() {
        pinCode = pinCode.substring(0, pinCode.length - 1);
        _pinController.text = pinCode;
      });
    }
  }

  void _onOkPressed() async {
    final walletAddress = widget.wallet.bitcoin_address;
    if (walletAddress.isEmpty) {
      showCustomSnackBar(context, tr('Wallet_address_not_found_text'));
      return;
    }
    if (pinCode.length != 6) {
      showCustomSnackBar(context, tr('Please_enter_a_6_digit_passcode_text'));
      return;
    }

    // NEW: Set loading flag for UI
    setState(() => _isLoading = true);

    context.read<WalletAuthBloc>().add(
          VerifyWalletPasscodeEvent(
            walletAddress: walletAddress,
            inputPasscode: pinCode,
          ),
    );
  }

  @override
  void dispose() {
    _pinController.dispose();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<WalletAuthBloc, WalletAuthState>(
      listener: (context, state) {
        if (state is WalletAuthLoadingState) {
          // NEW: Optional subtle loading (e.g., disable pad during verify)
          if (mounted) setState(() => _isLoading = true);
        } else if (state is WalletAuthFailureState) {
          if (mounted) setState(() => _isLoading = false);
          print(state.message);
          String displayMsg = state.message;
          if (state.message.contains('Biometric') ||
              state.message.contains('failed') ||
              state.message.contains('unavailable')) {
            displayMsg = tr('biometric_failed_use_pin_text');
          }
          showCustomSnackBar(context, displayMsg);
          if (mounted) setState(() {
            pinCode = "";
            _pinController.clear();
            _showPIN = true;
          });
          _isBiometricPrompted = false; // Reset for retry
        } else if (state is WalletAuthSuccessState ||
            state is WalletAuthLoadedState) {
          if (mounted) setState(() => _isLoading = false);
          if (mounted) {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(
                builder: (context) => BitcoinWalletHomeScreen(wallet: widget.wallet),
              ),
            );
          }
        }
      },
      child: Scaffold(
        backgroundColor: kblackcolor,
        body: SafeArea(
          child: SingleChildScrollView(
            child: Container(
              color: kblackcolor,
              child: Column(
                children: [
                  const SizedBox(height: 60),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        tr('enter_text'),
                        style: TextStyle(color: kgreencolor, fontSize: 23),
                      ),
                      Text(
                        tr("passcode_text"),
                        style: TextStyle(color: kgreencolor, fontSize: 23),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Padding(
                    padding: const EdgeInsets.all(25.0),
                    child: Text(
                      tr("onboard_text"),
                      style: TextStyle(color: kgreencolor, fontSize: 16),
                      textAlign: TextAlign.center,
                    ),
                  ),
                  const SizedBox(height: 20),
                  if (_showPIN) ...[
                    if (_isLoading) ...[
                      const SizedBox(height: 100),
                      Center(
                        child: Column(
                          children: [
                            CircularProgressIndicator(color: kgreencolor),
                            const SizedBox(height: 16),
                            Text(
                              'Verifying...',
                              style: TextStyle(color: kgreencolor),
                            ),
                          ],
                        ),
                      ),
                    ] else ...[
                      Row(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          Padding(
                            padding: const EdgeInsets.only(right: 23),
                            child: IconButton(
                              onPressed: () {
                                setState(() {
                                  isObscureText = !isObscureText;
                                });
                              },
                              icon: Icon(
                                isObscureText
                                    ? Icons.visibility_off
                                    : Icons.visibility,
                                color: kgreencolor,
                                size: 20,
                              ),
                            ),
                          ),
                        ],
                      ),
                      SlideTransition(
                        position: _slideAnimation,
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 35),
                          child: AbsorbPointer(
                            child: PinCodeTextField(
                              appContext: context,
                              controller: _pinController,
                              length: 6,
                              obscureText: isObscureText,
                              keyboardType: TextInputType.none,
                              animationType: AnimationType.scale,
                              textStyle: const TextStyle(
                                color: Colors.white,
                                fontSize: 22,
                                fontWeight: FontWeight.bold,
                              ),
                              pinTheme: PinTheme(
                                shape: PinCodeFieldShape.box,
                                borderRadius: BorderRadius.circular(12),
                                fieldHeight: 59,
                                fieldWidth: 48,
                                activeColor: kgreencolor,
                                inactiveColor: kgreencolor,
                                selectedColor: kgreencolor,
                                activeFillColor: const Color.fromARGB(
                                  255,
                                  33,
                                  33,
                                  33,
                                ),
                                inactiveFillColor: const Color.fromARGB(
                                  255,
                                  33,
                                  33,
                                  33,
                                ),
                                selectedFillColor: kgreencolor.withOpacity(0.2),
                              ),
                              cursorColor: kgreencolor,
                              autoDisposeControllers: false,
                              animationDuration: const Duration(
                                milliseconds: 300,
                              ),
                              enableActiveFill: true,
                              onChanged: (value) {
                                pinCode = value;
                              },
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 30),
                      CustomNumericPad(
                        onNumberSelected: _onNumberPressed,
                        onBackspace: _onBackspacePressed,
                        onOkPressed: _onOkPressed,
                      ),
                    ],
                  ] else ...[
                    const SizedBox(height: 200),
                    Center(
                      child: Column(
                        children: [
                          CircularProgressIndicator(color: kgreencolor),
                          const SizedBox(height: 16),
                          Text(
                            tr('authenticating_with_biometrics_text'),
                            style: TextStyle(color: kgreencolor),
                          ),
                        ],
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// CustomNumericPad remains unchanged...
class CustomNumericPad extends StatelessWidget {
  final Function(String) onNumberSelected;
  final Function() onBackspace;
  final Function() onOkPressed;
  const CustomNumericPad({
    super.key,
    required this.onNumberSelected,
    required this.onBackspace,
    required this.onOkPressed,
  });

  @override
  Widget build(BuildContext context) {
    final buttons = [
      '1',
      '2',
      '3',
      '4',
      '5',
      '6',
      '7',
      '8',
      '9',
      'del',
      '0',
      'ok',
    ];
    return Container(
      decoration: BoxDecoration(
        color: const Color.fromARGB(255, 21, 21, 21),
        borderRadius: BorderRadius.circular(20),
      ),
      child: SizedBox(
        width: 350,
        height: 415,
        child: Padding(
          padding: const EdgeInsets.only(left: 25, right: 25, top: 40),
          child: GridView.builder(
            shrinkWrap: true,
            itemCount: buttons.length,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 3,
              mainAxisSpacing: 20,
              crossAxisSpacing: 30,
              childAspectRatio: 1.1,
            ),
            itemBuilder: (context, index) {
              final value = buttons[index];
              final isDel = value == 'del';
              final isOk = value == 'ok';
              return InkWell(
                onTap: () {
                  if (isDel) {
                    onBackspace();
                  } else if (isOk) {
                    onOkPressed();
                  } else {
                    onNumberSelected(value);
                  }
                },
                borderRadius: BorderRadius.circular(12),
                child: Container(
                  decoration: BoxDecoration(
                    color: const Color(0xFF1E1E1E),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: kgreencolor.withOpacity(0.4)),
                  ),
                  child: Center(
                    child: isDel
                        ? const Icon(Icons.backspace, color: Colors.white)
                        : Text(
                            value,
                            style: TextStyle(
                              color: isOk ? kgreencolor : Colors.white,
                              fontSize: 22,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}