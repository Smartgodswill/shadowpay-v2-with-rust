import 'dart:async';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:pin_code_fields/pin_code_fields.dart';
import 'package:ratel_wallet/customutils/utils.dart';
import 'package:ratel_wallet/models/walletmodels.dart';
import 'package:ratel_wallet/statemanagement/bitcoinstatemanagement/walletcontrol/bloc/loadbitcoin_wallet_bloc.dart';
import 'package:ratel_wallet/theme/colors.dart';
import 'package:ratel_wallet/ui/bitcoinwallet/bitcoinhomepage.dart';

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

    context.read<LoadbitcoinWalletBloc>().add(
      SetWalletPasscodeEvent(
        walletAddress: widget.walletAddress,
        passcode: confirmedPin!,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(backgroundColor: kblackcolor),
      backgroundColor: kblackcolor,
      body: SafeArea(
        child: BlocListener<LoadbitcoinWalletBloc, LoadbitcoinWalletState>(
          listener: (context, state) {
            if (state is LoadbitcoinWalletLoadingState) {
              if (!mounted) return;
              showDialog(
                context: context,
                barrierDismissible: false,
                builder: (_) => Center(
                  child: CircularProgressIndicator(color: kgreencolor),
                ),
              );
            } else if (state is LoadbitcoinWalletErrorState) {
              if (mounted && Navigator.canPop(context)) {
                Navigator.pop(context);
              }
              if (mounted) {
                showCustomSnackBar(
                  context,
                  'Failed to save passcode. Please try again.',
                );
              }
            } else if (state is LoadbitcoinWalletSuccessState) {
              if (mounted && Navigator.canPop(context)) Navigator.pop(context);
              if (!mounted) return;

              final wallet = state.walletData;
              showCustomSnackBar(context, tr('passcode_set_successfully_text'));
              Navigator.of(context).pushAndRemoveUntil(
                PageRouteBuilder(
                  pageBuilder: (context, animation, secondaryAnimation) =>
                      BitcoinHomepage(wallet: wallet,),
                  transitionsBuilder:
                      (context, animation, secondaryAnimation, child) {
                        const begin = Offset(0.0, 1.0);
                        const end = Offset.zero;
                        final tween = Tween(
                          begin: begin,
                          end: end,
                        ).chain(CurveTween(curve: Curves.easeOut));
                        final offsetAnimation = animation.drive(tween);
                        return SlideTransition(
                          position: offsetAnimation,
                          child: child,
                        );
                      },
                  transitionDuration: const Duration(
                    milliseconds: 500,
                  ),
                ),
                (route) => false, 
              );
            }
          },
          child: SingleChildScrollView(
            child: Column(
              children: [
                const SizedBox(height: 10),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      isConfirming ? tr('confirm_text') : tr('set_text'),
                      style: TextStyle(color: kBtcColor, fontSize: 23),
                    ),
                    Text(
                      tr('passcode_text'),
                      style: TextStyle(color: kwhitecolor, fontSize: 23),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 15,
                  ),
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
                          color: kBtcColor,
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
                          activeColor: kBtcColor,
                          inactiveColor: kgreycolor,
                          selectedColor: kBtcColor,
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
}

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
        height: 390,
        child: Padding(
          padding: const EdgeInsets.only(left: 25, right: 25, top: 40),
          child: GridView.builder(
            shrinkWrap: true,
            itemCount: buttons.length,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 3,
              mainAxisSpacing: 20,
              crossAxisSpacing: 40,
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
                    border: Border.all(color: kBtcColor.withOpacity(0.4)),
                  ),
                  child: Center(
                    child: isDel
                        ? const Icon(Icons.backspace, color: Colors.white)
                        : Text(
                            value,
                            style: TextStyle(
                              color: isOk ? kBtcColor : Colors.white,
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
