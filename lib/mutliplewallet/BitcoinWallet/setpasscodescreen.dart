import 'package:flutter/material.dart';
import 'package:pin_code_fields/pin_code_fields.dart';
import 'package:ratel_wallet/customutils/utils.dart';
import 'package:ratel_wallet/mutliplewallet/BitcoinWallet/dashboard/bitcoinhomescreen.dart';
import 'package:ratel_wallet/theme/colors.dart';

class SetBitcoinWalletPassCodeScreen extends StatefulWidget {
  const SetBitcoinWalletPassCodeScreen({super.key});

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

  String pinCode = "";
  String? confirmedPin;
  bool isConfirming = false;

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

    Future.delayed(const Duration(milliseconds: 200), () {
      _controller.forward();
    });
  }

  @override
  void dispose() {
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

  void _onOkPressed() {
    if (pinCode.length != 6) {
      showCustomSnackBar(context, "Please enter a 6 digit passcode.");
      return;
    }

    if (!isConfirming) {  confirmedPin = pinCode;
      pinCode = "";
      _pinController.clear();
      isConfirming = true;
      showCustomSnackBar(context, "Please re-enter your passcode to confirm.");
    } else {
      if (confirmedPin == pinCode) {
        showCustomSnackBar(context, "Passcode set successfully!");
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) {
              return BitcoinWalletHomeScreen();
            },
          ),
        );
      } else {
        showCustomSnackBar(context, "Passcodes do not match. Try again.");
        pinCode = "";
        _pinController.clear();
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kblackcolor,
      body: SafeArea(
        child: Column(
          children: [
            const SizedBox(height: 100),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  'Set ',
                  style: TextStyle(color: kgreencolor, fontSize: 23),
                ),
                Text(
                  'Passcode',
                  style: TextStyle(color: kwhitecolor, fontSize: 23),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Padding(
              padding: const EdgeInsets.all(25.0),
              child: Text(
                'Set a passcode for your Bitcoin wallet. This passcode will be required to access your wallet and perform transactions, adding an extra layer of protection.',
                style: TextStyle(color: kgreycolor, fontSize: 16),
                textAlign: TextAlign.center,
              ),
            ),
            const SizedBox(height: 30),
            SlideTransition(
              position: _slideAnimation,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 35),
                child: AbsorbPointer(
                  child: SizedBox(
                    width: double.infinity,
                    child: PinCodeTextField(
                      appContext: context,
                      controller: _pinController,
                      length: 6,
                      obscureText: true,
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
                        inactiveColor: kgreycolor,
                        selectedColor: kgreencolor,
                        activeFillColor: const Color.fromARGB(255, 33, 33, 33),
                        inactiveFillColor: const Color.fromARGB(
                          255,
                          33,
                          33,
                          33,
                        ),
                        selectedFillColor: kgreencolor.withOpacity(0.2),
                      ),
                      cursorColor: kgreencolor,
                      animationDuration: const Duration(milliseconds: 300),
                      enableActiveFill: true,
                      onChanged: (value) {
                        pinCode = value;
                      },
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 20),
            CustomNumericPad(
              onNumberSelected: _onNumberPressed,
              onBackspace: _onBackspacePressed,
              onOkPressed: _onOkPressed,
            ),
          ],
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

    return LayoutBuilder(
      builder: (context, constraints) {
        return Container(
          decoration: BoxDecoration(
            color: const Color.fromARGB(255, 21, 21, 21),
            borderRadius: BorderRadius.circular(20),
          ),
          child: SizedBox(
            width: 350,
            height: 420,
            child: Padding(
              padding: const EdgeInsets.all(26.0),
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
                        border: Border.all(color: Colors.grey.withOpacity(0.4)),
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
      },
    );
  }
}
