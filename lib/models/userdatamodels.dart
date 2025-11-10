// ignore_for_file: non_constant_identifier_names
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:ratel_wallet/providers/bitcoinwalletserviceprovider.dart';

class WalletData {
  final String network;
  final String mnemonic;
  final String address;
  final String externalDescriptor;
  final String internalDescriptor;
  final List<Map<String, dynamic>> transactionsHistory;
  final String balance;
  final String? passcode;
  final String selectedLanguage;
  final WalletType type;

  WalletData({
    required this.mnemonic,
    required this.address,
    required this.externalDescriptor,
    required this.internalDescriptor,
    required this.transactionsHistory,
    required this.balance,
    required this.network,
    required this.type,
    this.passcode,
    this.selectedLanguage = 'en',
  });

  WalletData copyWith({
    String? mnemonic,
    String? address,
    String? externalDescriptor,
    String? internalDescriptor,
    List<Map<String, dynamic>>? transactionsHistory,
    String? balance,
    String? network,
    String? passcode,
    String? selectedLanguage,
    WalletType? type,
  }) {
    return WalletData(
      mnemonic: mnemonic ?? this.mnemonic,
      address: address ?? this.address,
      externalDescriptor: externalDescriptor ?? this.externalDescriptor,
      internalDescriptor: internalDescriptor ?? this.internalDescriptor,
      transactionsHistory: transactionsHistory ?? this.transactionsHistory,
      balance: balance ?? this.balance,
      network: network ?? this.network,
      type: type ?? this.type,
      passcode: passcode ?? this.passcode,
      selectedLanguage: selectedLanguage ?? this.selectedLanguage,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'mnemonic': mnemonic,
      'address': address,
      'externalDescriptor': externalDescriptor,
      'internalDescriptor': internalDescriptor,
      'transactionsHistory': transactionsHistory,
      'balance': balance,
      'network': network,
      'type': type.name,
      'passcode': passcode,
      'selectedLanguage': selectedLanguage,
    };
  }

  factory WalletData.fromMap(Map<String, dynamic> map) {
    return WalletData(
      mnemonic: map['mnemonic'],
      address: map['address'],
      externalDescriptor: map['externalDescriptor'] ?? '',
      internalDescriptor: map['internalDescriptor'] ?? '',
      transactionsHistory: List<Map<String, dynamic>>.from(map['transactionsHistory'] ?? []),
      balance: map['balance']?.toString() ?? '0',
      network: map['network'] ?? '',
      type: WalletType.values.firstWhere(
        (e) => e.name == map['type'],
        orElse: () => WalletType.bitcoin,
      ),
      passcode: map['passcode']?.toString(),
      selectedLanguage: map['selectedLanguage'] ?? 'en',
    );
  }
}

/* --------------------------------------------------------------
   Usersdatamodels – now with Silent-Payments scanning keys
   -------------------------------------------------------------- */
class Usersdatamodels {
  final String network;
  final String mnemonic;
  final String bitcoin_address;
  final String sp_address;
  final String bitcoin_externaldescriptor;
  final String bitcoin_internaldescriptor;
  final List<Map<String, dynamic>> bitcoin_transactions_history;
  final String bitcoin_bal;
  final String? passcode;
  final String selectedLanguage;
  final WalletType type;

  // ---- NEW: keys required for sp_scan_for_received_outputs ----
  final String? scanPrivHex;   // from Rust → "scan_priv"
  final String? spendPubHex;   // from Rust → "internal_pubkey"

  Usersdatamodels(
    this.mnemonic,
    this.bitcoin_address,
    this.bitcoin_externaldescriptor,
    this.bitcoin_internaldescriptor,
    this.bitcoin_transactions_history,
    this.bitcoin_bal,
    this.sp_address,
    this.network, {
    this.passcode,
    this.selectedLanguage = 'en',
    required this.type,
    this.scanPrivHex,
    this.spendPubHex,
  });

  Usersdatamodels copyWith({
    String? mnemonic,
    String? bitcoin_address,
    String? bitcoin_externaldescriptor,
    String? bitcoin_internaldescriptor,
    List<Map<String, dynamic>>? bitcoin_transactions_history,
    String? bitcoin_bal,
    String? sp_address,
    String? network,
    String? passcode,
    String? selectedLanguage,
    WalletType? type,
    String? scanPrivHex,
    String? spendPubHex,
  }) {
    return Usersdatamodels(
      mnemonic ?? this.mnemonic,
      bitcoin_address ?? this.bitcoin_address,
      bitcoin_externaldescriptor ?? this.bitcoin_externaldescriptor,
      bitcoin_internaldescriptor ?? this.bitcoin_internaldescriptor,
      bitcoin_transactions_history ?? this.bitcoin_transactions_history,
      bitcoin_bal ?? this.bitcoin_bal,
      sp_address ?? this.sp_address,
      network ?? this.network,
      passcode: passcode ?? this.passcode,
      selectedLanguage: selectedLanguage ?? this.selectedLanguage,
      type: type ?? this.type,
      scanPrivHex: scanPrivHex ?? this.scanPrivHex,
      spendPubHex: spendPubHex ?? this.spendPubHex,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'mnemonic': mnemonic,
      'bitcoin_address': bitcoin_address,
      'bitcoin_externaldescriptor': bitcoin_externaldescriptor,
      'bitcoin_internaldescriptor': bitcoin_internaldescriptor,
      'bitcoin_transactions_history': bitcoin_transactions_history,
      'bitcoin_bal': bitcoin_bal,
      'sp_address': sp_address,
      'network': network,
      'passcode': passcode,
      'selectedLanguage': selectedLanguage,
      'type': type.name,
      'scan_priv': scanPrivHex,   // persisted for scanning
      'spend_pub': spendPubHex,   // persisted for scanning
    };
  }

  factory Usersdatamodels.fromMap(Map<String, dynamic> map) {
    return Usersdatamodels(
      map['mnemonic'] as String,
      map['bitcoin_address'] as String,
      map['xpub_spend'] ?? map['bitcoin_externaldescriptor'] as String,
      map['xpub_scan'] ?? map['bitcoin_internaldescriptor'] as String,
      List<Map<String, dynamic>>.from(
        (map['transaction_history'] ?? map['bitcoin_transactions_history'] ?? []).map((e) {
          if (e is Map<String, dynamic>) return Map<String, dynamic>.from(e);
          if (e is String) throw FormatException('Transaction entry is String, expected Map: $e');
          throw FormatException('Invalid transaction entry type: ${e.runtimeType}');
        }),
      ),
      map['balance_sats']?.toString() ?? map['bitcoin_bal']?.toString() ?? '0',
      map['sp_address']?.toString() ?? '',
      map['network'] as String,
      passcode: map['passcode']?.toString(),
      selectedLanguage: map['selectedLanguage']?.toString() ?? 'en',
      type: WalletTypeExtension.fromString(map['type']?.toString() ?? 'bitcoin'),
      scanPrivHex: map['scan_priv']?.toString(),
      spendPubHex: map['spend_pub']?.toString(),
    );
  }

  String encodeToJsonString() => json.encode(toJson());
  factory Usersdatamodels.decodeFromJsonString(String source) =>
      Usersdatamodels.fromMap(json.decode(source));

  @override
  String toString() {
    return 'Usersdatamodels('
        'btc: $bitcoin_address, '
        'sp: $sp_address, '
        'bal: $bitcoin_bal, '
        'scanPriv: ${scanPrivHex != null}, '
        'spendPub: ${spendPubHex != null}, '
        'type: ${type.name})';
  }

  @override
  bool operator ==(covariant Usersdatamodels other) {
    if (identical(this, other)) return true;
    return other.mnemonic == mnemonic &&
        other.bitcoin_address == bitcoin_address &&
        other.bitcoin_externaldescriptor == bitcoin_externaldescriptor &&
        other.bitcoin_internaldescriptor == bitcoin_internaldescriptor &&
        listEquals(other.bitcoin_transactions_history, bitcoin_transactions_history) &&
        other.bitcoin_bal == bitcoin_bal &&
        other.sp_address == sp_address &&
        other.passcode == passcode &&
        other.selectedLanguage == selectedLanguage &&
        other.type == type &&
        other.scanPrivHex == scanPrivHex &&
        other.spendPubHex == spendPubHex;
  }

  @override
  int get hashCode {
    return mnemonic.hashCode ^
        bitcoin_address.hashCode ^
        bitcoin_externaldescriptor.hashCode ^
        bitcoin_internaldescriptor.hashCode ^
        bitcoin_transactions_history.hashCode ^
        bitcoin_bal.hashCode ^
        sp_address.hashCode ^
        (passcode?.hashCode ?? 0) ^
        selectedLanguage.hashCode ^
        type.hashCode ^
        (scanPrivHex?.hashCode ?? 0) ^
        (spendPubHex?.hashCode ?? 0);
  }
}