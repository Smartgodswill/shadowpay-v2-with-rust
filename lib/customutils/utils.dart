import 'dart:math';

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:ratel_wallet/theme/colors.dart';
import 'package:encrypt/encrypt.dart' as encrypt;


Widget customContainer(
  double height,
  double width,
  Decoration boxdecoration,
  Widget? child,
) {
  return Container(
    height: height,
    width: width,
    decoration: boxdecoration,
    child: child,
  );
}

void showCustomSnackBar(
  BuildContext context,
  String message, {
  Color backgroundColor = Colors.black87,
  Color textColor = Colors.white,
  int durationSeconds = 3,
}) {
  final snackBar = SnackBar(
    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
    content: Text(message, style: TextStyle(color: textColor, fontSize: 16)),
    backgroundColor: backgroundColor,
    behavior: SnackBarBehavior.floating,
    margin: const EdgeInsets.all(16),
    duration: Duration(seconds: durationSeconds),
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
  );

  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(snackBar);
}

   void_showNameDialog(BuildContext context) async {
  final controller = TextEditingController();
  return showDialog<String>(
    context: context,
    builder: (context) {
      return AlertDialog(
        backgroundColor: kblackcolor,
        title: Text(
          'Name your wallet',
          style: GoogleFonts.poppins(color: kwhitecolor),
        ),
        content: TextField(
          controller: controller,
          style: const TextStyle(color: Colors.white),
          decoration: InputDecoration(
            hintText: 'e.g. My BTC Wallet',
            hintStyle: TextStyle(color: Colors.white54),
            filled: true,
            fillColor: Colors.black87,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(null),
            child: Text(
              'Cancel',
              style: GoogleFonts.poppins(color: kgreencolor),
            ),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(controller.text),
            child: Text('Next', style: GoogleFonts.poppins(color: kgreencolor)),
          ),
        ],
      );
    },
  );
}


String encryptMnemonic(String mnemonic, String secretKey) {
  final key = encrypt.Key.fromUtf8(secretKey.padRight(32, '0').substring(0, 32)); 
  final iv = encrypt.IV.fromLength(16); 
  final encrypter = encrypt.Encrypter(encrypt.AES(key));
  
  final encrypted = encrypter.encrypt(mnemonic, iv: iv);
  return encrypted.base64;
}


String decryptMnemonic(String encryptedMnemonic, String secretKey) {
  final key = encrypt.Key.fromUtf8(secretKey.padRight(32, '0').substring(0, 32));
  final iv = encrypt.IV.fromLength(16);
  final encrypter = encrypt.Encrypter(encrypt.AES(key));
  final decrypted = encrypter.decrypt64(encryptedMnemonic, iv: iv);
  return decrypted;
}



Widget ratelLoadingIndicator({
  double size = 40,
  double strokeWidth = 3,
  Color color = Colors.white,
}) {
  return _RatelLoadingIndicatorWidget(
    size: size,
    strokeWidth: strokeWidth,
    color: color,
  );
}

/// Internal stateful widget (for animation)
class _RatelLoadingIndicatorWidget extends StatefulWidget {
  final double size;
  final double strokeWidth;
  final Color color;

  const _RatelLoadingIndicatorWidget({
    required this.size,
    required this.strokeWidth,
    required this.color,
  });

  @override
  State<_RatelLoadingIndicatorWidget> createState() =>
      _RatelLoadingIndicatorWidgetState();
}

class _RatelLoadingIndicatorWidgetState
    extends State<_RatelLoadingIndicatorWidget>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 1),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: widget.size,
      height: widget.size,
      child: AnimatedBuilder(
        animation: _controller,
        builder: (_, __) {
          return Transform.rotate(
            angle: _controller.value * 2 * pi,
            child: CustomPaint(
              painter: _CirclePainter(
                color: widget.color,
                strokeWidth: widget.strokeWidth,
              ),
            ),
          );
        },
      ),
    );
  }
}

class _CirclePainter extends CustomPainter {
  final Color color;
  final double strokeWidth;

  _CirclePainter({
    required this.color,
    required this.strokeWidth,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final Paint paint = Paint()
      ..strokeWidth = strokeWidth
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..shader = SweepGradient(
        colors: [
          color.withOpacity(0.2),
          color,
        ],
      ).createShader(Rect.fromLTWH(0, 0, size.width, size.height));

    final center = Offset(size.width / 2, size.height / 2);
    final radius = (size.width / 2) - (strokeWidth / 2);
    canvas.drawArc(Rect.fromCircle(center: center, radius: radius), 0,
        3 * pi / 2, false, paint);
  }

  @override
  bool shouldRepaint(CustomPainter oldDelegate) => true;
}


class CustomNumericPad extends StatelessWidget {
  final Function(String) onNumberSelected;
  final Function() onBackspace;

  const CustomNumericPad({
    super.key,
    required this.onNumberSelected,
    required this.onBackspace,
  });

  @override
  Widget build(BuildContext context) {
    final buttons = [
      '1', '2', '3',
      '4', '5', '6',
      '7', '8', '9',
      'del', '0', 'ok'
    ];

    return LayoutBuilder(
      builder: (context, constraints) {
        double horizontalPadding = constraints.maxWidth * 0.2; // 10% of screen width
        return Container(
          decoration: BoxDecoration(color: const Color.fromARGB(255, 21, 21, 21),borderRadius: BorderRadius.circular(20)),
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
                      } else if (!isOk) {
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
                                  color: isOk ? Colors.green : Colors.white,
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

