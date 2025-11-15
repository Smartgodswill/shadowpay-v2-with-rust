import 'package:flutter/material.dart';
import 'package:ratel_wallet/customutils/utils.dart';
import 'package:ratel_wallet/theme/colors.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:ratel_wallet/ui/bitcoinwallet/bitcoinnamescreen.dart';

enum WalletType { bitcoin, lightning, trx, cngn }

class WalletItem {
  final String name;
  final String? svgIconPath;
  final String? imageIconPath;
  final WalletType type;

  WalletItem({
    required this.name,
    required this.type,
    this.svgIconPath,
    this.imageIconPath,
  });
}

class DifferentWalletScreen extends StatefulWidget {
  const DifferentWalletScreen({super.key});

  @override
  State<DifferentWalletScreen> createState() => _DifferentWalletScreenState();
}

class _DifferentWalletScreenState extends State<DifferentWalletScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late TextEditingController _searchController;

  List<WalletItem> allWallets = [
    WalletItem(
      name: 'Bitcoin Wallet',
      type: WalletType.bitcoin,
      imageIconPath: 'assets/bitcoin.png',
    ),
  /*  WalletItem(
      name: 'TRX Wallet',
      type: WalletType.trx,
      svgIconPath: 'assets/trx.svg',
    ),*/
    WalletItem(
      name: 'Lightning Wallet',
      type: WalletType.lightning,
      imageIconPath: 'assets/lit.png',
    ),
  /*  WalletItem(
      name: 'CNGN Wallet',
      type: WalletType.cngn,
      imageIconPath: 'assets/cngn.jpg',
    ),*/
  ];

  List<WalletItem> filteredWallets = [];
  String searchQuery = '';

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this);
    _searchController = TextEditingController();
    _searchController.addListener(_onSearchChanged);
    filteredWallets = List.from(allWallets);
  }

  void _onSearchChanged() {
    setState(() {
      searchQuery = _searchController.text.toLowerCase();
      filteredWallets = allWallets
          .where((wallet) => wallet.name.toLowerCase().contains(searchQuery))
          .toList();
    });
  }

  void _navigateToWalletCreation(WalletItem wallet) {
    switch (wallet.type) {
      case WalletType.bitcoin:
        Navigator.push(
              context,
              PageRouteBuilder(
                transitionDuration: const Duration(milliseconds: 600),
                pageBuilder: (_, __, ___) => BitcoinNameWalletScreen(),
                transitionsBuilder: (_, animation, __, child) {
                  final tween = Tween(
                    begin: const Offset(0, 1),
                    end: Offset.zero,
                  ).chain(CurveTween(curve: Curves.easeOutCubic));
                  return SlideTransition(
                    position: animation.drive(tween),
                    child: child,
                  );
                },
              ),
            );
        break;
      case WalletType.trx:
        _showPlaceholderDialog('TRX Wallet ', 'We are working on it .');
        break;
      case WalletType.lightning:
        _showPlaceholderDialog('Lightning Wallet', 'We are working on it .');
        break;
      case WalletType.cngn:
        _showPlaceholderDialog('CNGN Wallet', 'We are working on it .');
        break;
    }
  }

  void _showPlaceholderDialog(String title, String message) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: kblackcolor,
        title: Text(title, style: TextStyle(color: kwhitecolor)),
        content: Text(message, style: TextStyle(color: kwhitecolor)),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text('OK', style: TextStyle(color: kgreencolor)),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    _searchController.dispose();
    super.dispose();
  }

  Widget _buildWalletItem(WalletItem wallet) {
    final size = MediaQuery.of(context).size;
    return Padding(
      padding: const EdgeInsets.all(10.0),
      child: GestureDetector(
        onTap: () => _navigateToWalletCreation(wallet),
        child: customContainer(
          60,
          size.width * 0.8,
          BoxDecoration(
            color: kdarkblackcolor,
            borderRadius: BorderRadius.circular(15),
          ),
          Row(
            children: [
              Padding(
                padding: const EdgeInsets.only(left: 20),
                child: CircleAvatar(
                  radius: 35,
                  backgroundColor: Colors.transparent,
                  child: wallet.svgIconPath != null
                      ? SvgPicture.asset(wallet.svgIconPath!, height: 45)
                      : ClipOval(
                          child: Image.asset(
                            wallet.imageIconPath!,
                            height: 45,
                            width: 45,
                            fit: BoxFit.cover,
                          ),
                        ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(8.0),
                child: Text(
                  wallet.name,
                  style: TextStyle(color: kwhitecolor, fontSize: 18),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildNoResultsMessage() {
    return Padding(
      padding: const EdgeInsets.all(20.0),
      child: Column(
        children: [
          Icon(Icons.search_off, size: 64, color: Colors.grey[600]),
          const SizedBox(height: 16),
          Text(
            'No wallets found',
            style: TextStyle(
              color: Colors.grey[600],
              fontSize: 18,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Sorry, no wallets match your search. Try a different keyword!',
            style: TextStyle(color: Colors.grey[500], fontSize: 14),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    return Scaffold(
      backgroundColor: kblackcolor,
      body: SingleChildScrollView(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.only(top: 40),
              child: customContainer(
                69,
                size.width,
                BoxDecoration(color: kblackcolor),
                Row(
                  children: [
                    Padding(
                      padding: const EdgeInsets.all(10.0),
                      child: IconButton(
                        onPressed: () {
                          Navigator.pop(context);
                        },
                        icon: Icon(Icons.arrow_back_ios, color: kwhitecolor),
                      ),
                    ),
                    const SizedBox(width: 1),
                    Text(
                      'Create a wallet',
                      style: TextStyle(color: kwhitecolor, fontSize: 18),
                    ),
                    const SizedBox(width: 120),
                    Padding(
                      padding: const EdgeInsets.all(10.0),
                      child: IconButton(
                        onPressed: () {},
                        icon: Icon(Icons.more_vert, color: kwhitecolor),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 30),
         /*   Padding(
              padding: const EdgeInsets.only(left: 25, right: 25),
              child: TextFormField(
                controller: _searchController,
                decoration: InputDecoration(
                  hintText: 'Search',
                  suffixIcon: Icon(Icons.search, color: kwhitecolor),
                  filled: true,
                  fillColor: Colors.grey[900],
                  hintStyle: TextStyle(color: kgreycolor),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: BorderSide(color: kgreycolor, width: 1.5),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: BorderSide(color: kgreycolor, width: 2),
                  ),
                ),
                style: TextStyle(color: kwhitecolor),
              ),
            ),*/
            const SizedBox(height: 45),

            if (searchQuery.isEmpty)
              ...allWallets.map((wallet) => _buildWalletItem(wallet))
            else if (filteredWallets.isNotEmpty)
              ...filteredWallets.map((wallet) => _buildWalletItem(wallet))
            else
              _buildNoResultsMessage(),
          ],
        ),
      ),
    );
  }
}
