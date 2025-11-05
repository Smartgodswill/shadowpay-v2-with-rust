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

class SetBitcoinWalletPassCodeScreen extends StatefulWidget {
  final String walletAddress;

  const SetBitcoinWalletPassCodeScreen({
    super.key,
    required this.walletAddress,
  });

  @override
  State<SetBitcoinWalletPassCodeScreen> createState() =>
      _SetBitcoinWalletPassCodeScreenState();
}

class _SetBitcoinWalletPassCodeScreenState
    extends State<SetBitcoinWalletPassCodeScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<Offset> _slideAnimation;

  final TextEditingController _pinController = TextEditingController();
  Timer? _animationTimer;

  String pinCode = "";
  String? confirmedPin;
  bool isConfirming = false;
  bool isObscureText = true;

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

    _animationTimer = Timer(const Duration(milliseconds: 200), () {
      if (mounted) _controller.forward();
    });
  }

  @override
  void dispose() {
    _animationTimer?.cancel();
    _controller.dispose();
    _pinController.dispose();
    super.dispose();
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

  void _resetPasscodeSetup() {
    if (!mounted) return;
    setState(() {
      pinCode = "";
      confirmedPin = null;
      isConfirming = false;
      _pinController.clear();
    });
    showCustomSnackBar(context, tr("passcode_do_not_match_text"));
  }

  void _onOkPressed() async {
    if (pinCode.length != 6) {
      showCustomSnackBar(context, tr("Please_enter_a_6_digit_passcode_text"));
      return;
    }

    if (!isConfirming) {
      confirmedPin = pinCode;
      pinCode = "";
      _pinController.clear();
      setState(() => isConfirming = true);
      showCustomSnackBar(
        context,
        tr('Please_re-enter_your_passcode_to_confirm_text'),
      );
      return;
    }

    if (confirmedPin != pinCode) {
      _resetPasscodeSetup();
      return;
    }

    if (!mounted) return;
    context.read<WalletAuthBloc>().add(
          SetWalletPasscodeEvent(
            walletAddress: widget.walletAddress,
            passcode: pinCode,
          ),
        );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kblackcolor,
      body: SafeArea(
        child: BlocListener<WalletAuthBloc, WalletAuthState>(
          listener: (context, state) async {
            if (state is WalletAuthLoadingState) {
              if (!mounted) return;
              showDialog(
                context: context,
                barrierDismissible: false,
                builder: (_) => Center(
                  child: CircularProgressIndicator(color: kgreencolor),
                ),
              );
            } else if (state is WalletAuthFailureState) {
              if (mounted && Navigator.canPop(context)) Navigator.pop(context);
              if (mounted) {
                showCustomSnackBar(
                    context, 'Failed to save passcode. Please try again.');
              }
            } else if (state is WalletAuthSuccessState) {
              if (mounted && Navigator.canPop(context)) Navigator.pop(context);
              if (!mounted) return;

              final wallet = state.wallet;
              showCustomSnackBar(
                  context, tr('passcode_set_successfully_text'));

              if (mounted) await _showEnableBiometricDialog(wallet);
            }
          },
          child: SingleChildScrollView(
            child: Column(
              children: [
                const SizedBox(height: 80),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      isConfirming ? tr('confirm_text') : tr('set_text'),
                      style: TextStyle(color: kgreencolor, fontSize: 23),
                    ),
                    Text(
                      tr('passcode_text'),
                      style: TextStyle(color: kwhitecolor, fontSize: 23),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
                  child: Text(
                    tr('setup_headertext'),
                    style: TextStyle(color: kgreycolor, fontSize: 16),
                    textAlign: TextAlign.center,
                  ),
                ),
                const SizedBox(height: 25),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    Padding(
                      padding: const EdgeInsets.only(right: 23),
                      child: IconButton(
                        onPressed: () {
                          if (!mounted) return;
                          setState(() => isObscureText = !isObscureText);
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
                          fieldWidth: 48,
                          fieldHeight: 59,
                          activeColor: kgreencolor,
                          inactiveColor: kgreycolor,
                          selectedColor: kgreencolor,
                          activeFillColor:
                              const Color.fromARGB(255, 33, 33, 33),
                          inactiveFillColor:
                              const Color.fromARGB(255, 33, 33, 33),
                          selectedFillColor: kgreencolor.withOpacity(0.2),
                        ),
                        cursorColor: kgreencolor,
                        autoDisposeControllers: false,
                        animationDuration: const Duration(milliseconds: 300),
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
                const SizedBox(height: 15),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// Safe biometric dialog with separate dialog context
  Future<void> _showEnableBiometricDialog(Usersdatamodels wallet) async {
    if (!mounted) return;

    bool? enableBiometric;
    try {
      enableBiometric = await showDialog<bool>(
        context: context,
        barrierDismissible: false,
        builder: (dialogContext) => AlertDialog(
          backgroundColor: kblackcolor,
          title: Text(
            tr('Enable_Biometric_Login_text'),
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
            ),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                tr("Biometrics_option_text"),
                style: const TextStyle(color: Colors.white70),
              ),
              const SizedBox(height: 8),
              Text(
                'Biometrics stay on your device—no data is stored or shared.',
                style: TextStyle(color: Colors.grey, fontSize: 12),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () {
                if (Navigator.of(dialogContext).canPop()) {
                  Navigator.of(dialogContext).pop(false);
                }
              },
              child: Text(
                tr('no_text'),
                style: const TextStyle(color: Colors.redAccent),
              ),
            ),
            TextButton(
              onPressed: () {
                if (Navigator.of(dialogContext).canPop()) {
                  Navigator.of(dialogContext).pop(true);
                }
              },
              child: Text(
                tr('yes_text'),
                style: const TextStyle(color: Colors.greenAccent),
              ),
            ),
          ],
        ),
      );
    } catch (_) {
      return; // user navigated away
    }

    if (!mounted) return;

    if (enableBiometric == true) {
      context.read<WalletAuthBloc>().add(
        EnableBiometricEvent(widget.walletAddress),
      );
      showCustomSnackBar(context, "Biometric login enabled!");
    }

    if (mounted) _navigateToHome(wallet);
  }

  void _navigateToHome(Usersdatamodels wallet) {
    if (!mounted) return;
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) => BitcoinWalletHomeScreen(wallet: wallet),
      ),
    );
  }
}

// ✅ Safe Custom Numeric Pad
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
    final buttons = ['1', '2', '3', '4', '5', '6', '7', '8', '9', 'del', '0', 'ok'];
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
