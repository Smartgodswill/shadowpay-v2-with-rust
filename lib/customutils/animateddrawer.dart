import 'package:flutter/material.dart';
import 'package:ratel_wallet/theme/colors.dart';

class AnimatedDrawer extends StatefulWidget {
  final Widget child; // The main screen content

  const AnimatedDrawer({super.key, required this.child});

  @override
  State<AnimatedDrawer> createState() => AnimatedDrawerState();
}

class AnimatedDrawerState extends State<AnimatedDrawer>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;
  bool isOpen = false;

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    );

    _animation = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );
  }

  void toggleDrawer() {
    setState(() {
      if (isOpen) {
        _controller.reverse();
      } else {
        _controller.forward();
      }
      isOpen = !isOpen;
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;

    return Stack(
      children: [
        widget.child, // Main content
        AnimatedBuilder(
          animation: _animation,
          builder: (context, child) {
            return Transform.translate(
              offset: Offset(-screenWidth * (1 - _animation.value), 0),
              child: child,
            );
          },
          // Wrap the drawer content with Material
          child: Material(
            color: kblackcolor,
            child: SizedBox(
              width: screenWidth * 0.7, // Drawer width
              child: Column(
                children: [
                  const SizedBox(height: 80),
                  ListTile(
                    leading: const Icon(Icons.home, color: Colors.white),
                    title: const Text('Dashboard',
                        style: TextStyle(color: Colors.white)),
                    onTap: () {},
                  ),
                  ListTile(
                    leading: const Icon(Icons.send, color: Colors.white),
                    title: const Text('Send',
                        style: TextStyle(color: Colors.white)),
                    onTap: () {},
                  ),
                  ListTile(
                    leading: const Icon(Icons.account_balance_wallet,
                        color: Colors.white),
                    title: const Text('Receive',
                        style: TextStyle(color: Colors.white)),
                    onTap: () {},
                  ),
                  ListTile(
                    leading: const Icon(Icons.shopping_cart, color: Colors.white),
                    title:
                        const Text('Buy', style: TextStyle(color: Colors.white)),
                    onTap: () {},
                  ),
                ],
              ),
            ),
          ),
        ),
        if (isOpen)
          GestureDetector(
            onTap: toggleDrawer,
            child: Container(
              color: Colors.black.withOpacity(0.5),
            ),
          ),
      ],
    );
  }
}
