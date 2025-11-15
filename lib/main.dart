import 'dart:ffi';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/services.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:ratel_wallet/statemanagement/bitcoinstatemanagement/bloc/bitcoin_wallet_bloc.dart';
import 'package:ratel_wallet/statemanagement/bitcoinstatemanagement/walletcontrol/bloc/loadbitcoin_wallet_bloc.dart';
import 'package:ratel_wallet/theme/colors.dart';
import 'package:ratel_wallet/ui/splashscreen.dart';
import 'firebase_options.dart';
import 'bridge_generated.dart';
import 'bridge_definition.dart';
import 'package:flutter_rust_bridge/flutter_rust_bridge.dart';

ExternalLibrary? dylib;
late final Ratelwallet api;
const libName = 'libratelwallet.so';

void initBridge() {
  if (Platform.isAndroid) {
    dylib = DynamicLibrary.open(libName);
  } else if (Platform.isIOS) {
    dylib = DynamicLibrary.process();
  } else {
    throw UnsupportedError("Unsupported platform for Rust bridge");
  }
  if (dylib == null) {
    throw Exception('Failed to load native library "$libName"');
  }

  api = RatelwalletImpl(dylib!);
}

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await EasyLocalization.ensureInitialized();

  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  initBridge();
  String rustGreeting = 'Fallback: Not loaded';
  try {
    rustGreeting = await api.greetingFromRust();
    print('Flutter-Rust Test: $rustGreeting');
  } catch (e) {
    print(' Rust bridge test failed: $e');
  }

  runApp(
    EasyLocalization(
      supportedLocales: const [Locale('en'), Locale('fr'), Locale('es')],
      path: 'lib/l10n',
      fallbackLocale: const Locale('en'),
      child: MultiBlocProvider(
        providers: [
          BlocProvider(create: (_) => BitcoinWalletBloc(api)),
          BlocProvider(create: (_) => LoadbitcoinWalletBloc()),
        ],
        child: const MyApp(),
      ),
    ),
  );
}

class MyApp extends StatelessWidget {
  final String? greeting;
  const MyApp({super.key, this.greeting});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      localizationsDelegates: context.localizationDelegates,
      supportedLocales: context.supportedLocales,
      locale: context.locale,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
      ),
      home: WalletHome(),
    );
  }
}

class WalletHome extends StatefulWidget {
  const WalletHome({super.key});

  @override
  State<WalletHome> createState() => _WalletHomeState();
}

class _WalletHomeState extends State<WalletHome> {
  @override
  void initState() {
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(backgroundColor: kgreencolor, body: Splashscreen());
  }
}
