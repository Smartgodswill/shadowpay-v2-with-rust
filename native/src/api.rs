#![allow(clippy::unwrap_used, dead_code)]

use bip39::{Language, Mnemonic};
use bitcoin::bip32::{DerivationPath, ExtendedPrivKey};
use bitcoin::secp256k1::{
    ecdh::SharedSecret, Parity, PublicKey as SecpPublicKey, Secp256k1, SecretKey, XOnlyPublicKey,
};
use bitcoin::{
    blockdata::transaction::OutPoint, Network, Transaction,
};
use flutter_rust_bridge::frb;
use hex;
#[cfg(test)]
use rand::rngs::OsRng;
use serde::{Deserialize, Serialize};
use serde_json;
use sha2::{Digest, Sha256};

// --- Missing Bitcoin I/O helpers ---

/// Serializes a bitcoin type (like OutPoint or Transaction) to Vec<u8>
fn serialize<T: bitcoin::consensus::Encodable>(data: &T) -> Vec<u8> {
    let mut encoded = Vec::new();
    data.consensus_encode(&mut encoded)
        .expect("Failed to serialize bitcoin object");
    encoded
}

/// Deserializes a bitcoin type (like Transaction) from a slice
fn deserialize<T: bitcoin::consensus::Decodable>(data: &[u8]) -> Result<T, bitcoin::consensus::encode::Error> {
    bitcoin::consensus::deserialize(data)
}

// --- STRUCTS ---

#[frb]
#[derive(Clone,Serialize, Deserialize)]
#[serde(rename_all = "camelCase")]
pub struct SilentPaymentAddress {
    pub address: String,
    pub scan_pubkey: String,
    pub spend_pubkey: String,
    pub network: String,
}

#[frb]
#[derive(Clone,Serialize, Deserialize)]
#[serde(rename_all = "camelCase")]
pub struct SilentPaymentOutput {
    pub ephemeral_pubkey: String,
    pub output_pubkey: String,
    pub tweaked_output_key: String,
    pub sp_address: String,
    pub network: String,
}

#[frb]
#[derive(Clone,Serialize, Deserialize)]
#[serde(rename_all = "camelCase")]
pub struct WalletKeys {
    pub spend_priv: String,
    pub scan_priv: String,
    pub spend_pub: String,
    pub scan_pub: String,
    pub network: String,
}

#[frb]
#[derive(Clone,Serialize)]
#[serde(rename_all = "camelCase")]
pub struct TransactionResult {
    pub psbt_base64: String,
    pub raw_tx_hex: String,
    pub txid: String,
    pub network: String,
}

#[frb]
#[derive(Clone,Serialize)]
#[serde(rename_all = "camelCase")]
pub struct ScannedOutput {
    pub output_pubkey: String,
    pub value: u64,
    pub txid: String,
    pub vout: u32,
    pub tweak_data: String,
}
#[frb]
#[derive(Clone,Serialize)]
#[serde(rename_all = "camelCase")]
pub struct SPAddressResult {
    pub success: bool,
    pub address: Option<SilentPaymentAddress>,
    pub error: Option<String>,
}
#[frb]
#[derive(Clone,Serialize)]
#[serde(rename_all = "camelCase")]
pub struct SPOutputResult {
    pub success: bool,
    pub output: Option<SilentPaymentOutput>,
    pub error: Option<String>,
}
#[frb]
#[derive(Clone,Serialize)]
#[serde(rename_all = "camelCase")]
pub struct SPScanResult {
    pub success: bool,
    pub results: Option<Vec<ScannedOutput>>,
    pub error: Option<String>,
}

#[frb(sync)]
pub fn greeting_from_rust() -> String {
    "Hello World".to_string()
}
// --- INTERNAL HELPERS ---

fn pubkey_to_hex(pk: &SecpPublicKey) -> String {
    hex::encode(pk.serialize())
}

fn derive_xprv_from_mnemonic(
    mnemonic_str: &str,
    passphrase: &str,
    derivation_path: &str,
    network: Network,
) -> Result<ExtendedPrivKey, String> {
    let mnemonic = Mnemonic::parse_in(Language::English, mnemonic_str)
        .map_err(|e| format!("invalid mnemonic: {}", e))?;
    let seed = mnemonic.to_seed(passphrase);
    let xprv = ExtendedPrivKey::new_master(network, &seed)
        .map_err(|e| format!("master key generation failed: {}", e))?;
    let path = derivation_path
        .parse::<DerivationPath>()
        .map_err(|e| format!("invalid derivation path: {}", e))?;
    let secp = Secp256k1::new();
    xprv.derive_priv(&secp, &path)
        .map_err(|e| format!("key derivation failed: {}", e))
}

fn tagged_hash(tag: &str, msg: &[u8]) -> [u8; 32] {
    let tag_hash = Sha256::digest(tag.as_bytes());
    let mut hasher = Sha256::new();
    hasher.update(&tag_hash);
    hasher.update(&tag_hash);
    hasher.update(msg);
    let out = hasher.finalize();
    let mut arr = [0u8; 32];
    arr.copy_from_slice(&out);
    arr
}

fn encode_silent_payment_address(
    scan_pubkey: &SecpPublicKey,
    spend_pubkey: &SecpPublicKey,
    is_testnet: bool,
) -> Result<String, String> {
    let version = if is_testnet { 0x02 } else { 0x01 };
    let mut data = Vec::with_capacity(67);
    data.push(version);
    data.extend_from_slice(&scan_pubkey.serialize());
    data.extend_from_slice(&spend_pubkey.serialize());
    let prefix = if is_testnet { "tsp1" } else { "sp1" };
    Ok(format!("{}{}", prefix, hex::encode(&data)))
}

fn decode_silent_payment_address(address: &str) -> Result<(SecpPublicKey, SecpPublicKey), String> {
    let (expected_version, hex_data) = if let Some(stripped) = address.strip_prefix("sp1") {
        (0x01, stripped)
    } else if let Some(stripped) = address.strip_prefix("tsp1") {
        (0x02, stripped)
    } else {
        return Err("invalid silent payment address prefix".to_string());
    };
    let data = hex::decode(hex_data).map_err(|_| "invalid hex encoding".to_string())?;
    if data.len() != 67 {
        return Err(format!(
            "invalid address length: expected 67, got {}",
            data.len()
        ));
    }
    if data[0] != expected_version {
        return Err("version mismatch".to_string());
    }
    let scan_pubkey = SecpPublicKey::from_slice(&data[1..34])
        .map_err(|e| format!("invalid scan pubkey: {}", e))?;
    let spend_pubkey = SecpPublicKey::from_slice(&data[34..67])
        .map_err(|e| format!("invalid spend pubkey: {}", e))?;
    Ok((scan_pubkey, spend_pubkey))
}

// --- SENDER-SIDE BIP-352 LOGIC ---

/// Combines the ECDH shared secret and the InputHash to create S.
fn generate_shared_secret_s(
    input_privkey: &SecretKey,
    scan_pubkey: &SecpPublicKey,
    input_hash_bytes: &[u8; 32], // Now requires the pre-calculated InputHash
) -> Result<[u8; 32], String> {
    let ecdh_shared = SharedSecret::new(scan_pubkey, input_privkey);
    
    // S = Hash(ECDH(e, B_scan) || InputHash)
    let mut msg = Vec::new();
    msg.extend_from_slice(ecdh_shared.as_ref());
    msg.extend_from_slice(input_hash_bytes);
    
    Ok(tagged_hash("BIP0352/SharedSecret", &msg))
}

fn create_silent_payment_output_full(
    input_privkey: &SecretKey,
    scan_pubkey: &SecpPublicKey,
    spend_pubkey: &SecpPublicKey,
    input_hash_bytes: &[u8; 32], // New required parameter
    output_index: u32,
) -> Result<(XOnlyPublicKey, [u8; 32]), String> {
    let secp = Secp256k1::new();
    
    // Use the corrected shared secret generation
    let shared_secret = generate_shared_secret_s(input_privkey, scan_pubkey, input_hash_bytes)?;
    
    // Tweak calculation (same as before)
    let mut tweak_data = Vec::from(shared_secret);
    tweak_data.extend_from_slice(&output_index.to_le_bytes());
    let tweak_hash = tagged_hash("BIP0352/Tweak", &tweak_data);
    
    let tweak_scalar = SecretKey::from_slice(&tweak_hash).map_err(|_| "invalid tweak scalar".to_string())?;
    let tweak_point = SecpPublicKey::from_secret_key(&secp, &tweak_scalar);
    
    // Output Key P = B_spend + Tweak * G
    let output_pubkey = spend_pubkey
        .combine(&tweak_point)
        .map_err(|_| "failed to create output pubkey".to_string())?;
    
    // XOnly key
    let xonly = XOnlyPublicKey::from_slice(&output_pubkey.serialize()[1..33])
        .map_err(|_| "failed to create x-only pubkey".to_string())?;
        
    Ok((xonly, tweak_hash))
}

// --- FFI IMPLEMENTATION: Address Generation ---

/// Generate Silent Payment address from mnemonic (converted from FFI)
#[frb]
pub fn sp_generate_address_from_mnemonic(
    mnemonic: String,
    spend_path: String,
    scan_path: String,
    passphrase: String,
    is_testnet: bool,
) -> SPAddressResult {
    match (|| -> Result<SilentPaymentAddress, String> {
        let spend_path = if spend_path.is_empty() {
            "m/352h/0h/0h/0/0".to_string()
        } else {
            spend_path
        };
        let scan_path = if scan_path.is_empty() {
            "m/352h/0h/0h/1/0".to_string()
        } else {
            scan_path
        };
        let network = if is_testnet { Network::Testnet } else { Network::Bitcoin };
        let secp = Secp256k1::new();
        
        let spend_xprv = derive_xprv_from_mnemonic(&mnemonic, &passphrase, &spend_path, network)?;
        let scan_xprv = derive_xprv_from_mnemonic(&mnemonic, &passphrase, &scan_path, network)?;
        
        let spend_pubkey = SecpPublicKey::from_secret_key(&secp, &spend_xprv.private_key);
        let scan_pubkey = SecpPublicKey::from_secret_key(&secp, &scan_xprv.private_key);
        
        let address = encode_silent_payment_address(&scan_pubkey, &spend_pubkey, is_testnet)?;
        
        Ok(SilentPaymentAddress {
            address,
            scan_pubkey: pubkey_to_hex(&scan_pubkey),
            spend_pubkey: pubkey_to_hex(&spend_pubkey),
            network: format!("{:?}", network),
        })
    })() {
        Ok(addr) => SPAddressResult {
            success: true,
            address: Some(addr),
            error: None,
        },
        Err(err) => SPAddressResult {
            success: false,
            address: None,
            error: Some(err),
        },
    }
}


// --- FFI IMPLEMENTATION: SENDER SIDE (`sp_create_output`) ---

#[frb(sync)]
pub fn sp_create_output(
    recipient_address: String,
    input_privkey_hex: String,
    input_pubkeys_json: String,
    smallest_outpoint_hex: String, 
    output_index: u32,
    is_testnet: bool,
) -> SPOutputResult {
    match (|| -> Result<SilentPaymentOutput, String> {
        let (scan_pubkey, spend_pubkey) = decode_silent_payment_address(&recipient_address)?;
        let input_privkey_bytes = hex::decode(&input_privkey_hex).map_err(|e| e.to_string())?;
        let input_privkey = SecretKey::from_slice(&input_privkey_bytes).map_err(|e| e.to_string())?;
        let input_pubkeys_arr: Vec<String> =
            serde_json::from_str(&input_pubkeys_json).map_err(|e| e.to_string())?;

        // Aggregate A (Sum of all input public keys)
        let mut input_pubkeys = Vec::new();
        for hex_str in input_pubkeys_arr {
            let bytes = hex::decode(&hex_str).map_err(|e| e.to_string())?;
            let pubkey = SecpPublicKey::from_slice(&bytes).map_err(|e| e.to_string())?;
            input_pubkeys.push(pubkey);
        }
        if input_pubkeys.is_empty() { return Err("no input pubkeys provided".to_string()); }

        let a_sum = input_pubkeys
            .iter()
            .cloned()
            .reduce(|acc, pk| acc.combine(&pk).unwrap())
            .expect("should have at least one pubkey");

        // Input Hash (TaggedHash(smallest_outpoint || A))
        let smallest_outpoint_bytes = hex::decode(&smallest_outpoint_hex).map_err(|e| e.to_string())?;
        let smallest_outpoint: OutPoint = deserialize(&smallest_outpoint_bytes)
            .map_err(|_| "invalid smallest outpoint structure".to_string())?;

        let mut input_data = serialize(&smallest_outpoint);
        input_data.extend_from_slice(&a_sum.serialize());
        let input_hash_bytes = tagged_hash("BIP0352/Inputs", &input_data);
        let (output_xonly, _tweak) = create_silent_payment_output_full(
            &input_privkey,
            &scan_pubkey,
            &spend_pubkey,
            &input_hash_bytes,
            output_index,
        )?;

        let secp = Secp256k1::new();
        let ephemeral_pubkey = SecpPublicKey::from_secret_key(&secp, &input_privkey);
        let network = if is_testnet { Network::Testnet } else { Network::Bitcoin };

        Ok(SilentPaymentOutput {
            ephemeral_pubkey: pubkey_to_hex(&ephemeral_pubkey),
            output_pubkey: hex::encode(output_xonly.serialize()),
            tweaked_output_key: hex::encode(output_xonly.serialize()), 
            sp_address: recipient_address,
            network: format!("{:?}", network),
        })
    })() {
        Ok(output) => SPOutputResult {
            success: true,
            output: Some(output),
            error: None,
        },
        Err(err) => SPOutputResult {
            success: false,
            output: None,
            error: Some(err),
        },
    }
}

// --- RECEIVER-SIDE BIP-352 LOGIC (SCANNING) ---

/// Placeholder for real UTXO fetching logic.
fn get_eligible_input_pubkeys(tx: &Transaction) -> Result<Vec<SecpPublicKey>, String> {
    if tx.input.is_empty() {
        return Ok(Vec::new());
    }
    // This is DUMMY DATA and MUST BE REPLACED with a BDK/Electrum lookup.
    let mut pubkeys = Vec::new();
    let secp = Secp256k1::new();
    for input in tx.input.iter() {
        let dummy_key_bytes = input.previous_output.txid.as_ref();
        let dummy_secret = SecretKey::from_slice(dummy_key_bytes)
            .map_err(|_| "UTXO lookup failure or ineligible input".to_string())?;
        let dummy_pub = SecpPublicKey::from_secret_key(&secp, &dummy_secret);
        pubkeys.push(dummy_pub);
    }
    Ok(pubkeys)
}

/// Scan transactions for Silent Payments matches (BIP-352 receiver logic)
#[frb(sync)]
pub fn sp_scan_transactions(
    scan_privkey_hex: String,
    spend_pubkey_hex: String,
    tx_hexes: Vec<String>, // Batch of tx hex for efficiency
) -> SPScanResult {
    match (|| -> Result<Vec<ScannedOutput>, String> {
        // --- 1. Key Parsing ---
        let scan_bytes =
            hex::decode(&scan_privkey_hex).map_err(|e| format!("invalid scan priv hex: {}", e))?;
        let scan_priv =
            SecretKey::from_slice(&scan_bytes).map_err(|e| format!("invalid scan priv key: {}", e))?;
        let spend_bytes =
            hex::decode(&spend_pubkey_hex).map_err(|e| format!("invalid spend pub hex: {}", e))?;
        let spend_pub = SecpPublicKey::from_slice(&spend_bytes)
            .map_err(|e| format!("invalid spend pub key: {}", e))?;

        let mut results = Vec::new();
        let secp = Secp256k1::new();

        for tx_hex in tx_hexes {
            let tx_bytes = match hex::decode(&tx_hex) {
                Ok(b) => b,
                Err(_) => continue,
            };

            let tx: Transaction = match deserialize(&tx_bytes) {
                Ok(tx) => tx,
                Err(_) => continue,
            };

            let txid = tx.txid().to_string();

            // 1. Eligibility Check: Must have a Taproot output
            if !tx.output.iter().any(|o| o.script_pubkey.is_v1_p2tr()) {
                continue;
            }

            // 2. Aggregate A (Placeholder for UTXO lookups)
            let input_pubkeys = match get_eligible_input_pubkeys(&tx) {
                Ok(keys) if !keys.is_empty() => keys,
                _ => continue,
            };

            // Combine all eligible input public keys to get the aggregate A
            let a_sum = match input_pubkeys
                .iter()
                .cloned()
                .reduce(|acc, pk| acc.combine(&pk).unwrap())
            {
                Some(sum) => sum,
                None => continue,
            };

            // 3. Input Hash: TaggedHash(smallest_outpoint || A)
            let mut outpoints = tx
                .input
                .iter()
                .map(|i| i.previous_output.clone())
                .collect::<Vec<_>>();
            outpoints.sort_by(|a, b| a.cmp(b));
            if outpoints.is_empty() {
                continue;
            }
            let smallest_outpoint = &outpoints[0];

            let mut input_data = serialize(smallest_outpoint);
            input_data.extend_from_slice(&a_sum.serialize());
            let input_hash_bytes = tagged_hash("BIP0352/Inputs", &input_data);

            // 4. Shared Secret S = Hash(ECDH(b_scan, A) || InputHash)
            let ecdh_shared = SharedSecret::new(&a_sum, &scan_priv); // b_scan * A
            let mut shared_msg = ecdh_shared.as_ref().to_vec();
            shared_msg.extend_from_slice(&input_hash_bytes);
            let s_bytes = tagged_hash("BIP0352/SharedSecret", &shared_msg);

            // 5. Iterate k for outputs (Derive P_k)
            let mut k = 0u32;
            while k < 10u32 {
                let mut tweak_data = s_bytes.to_vec();
                tweak_data.extend_from_slice(&k.to_le_bytes());

                let tweak = tagged_hash("BIP0352/Tweak", &tweak_data);
                let tweak_scalar = SecretKey::from_slice(&tweak)
                    .map_err(|_| format!("invalid tweak scalar for k={}", k))?;

                let tweak_point = SecpPublicKey::from_secret_key(&secp, &tweak_scalar);

                // Expected Key: P_k = B_spend + Tweak * G
                let expected_pub = spend_pub
                    .combine(&tweak_point)
                    .map_err(|_| format!("failed to compute expected pub for k={}", k))?;

                // Extract XOnly key (P_k)
                let expected_xonly = XOnlyPublicKey::from_slice(&expected_pub.serialize()[1..33])
                    .map_err(|_| format!("invalid expected xonly for k={}", k))?;

                // 6. Check against all P2TR outputs in the transaction
                for (j, output) in tx.output.iter().enumerate() {
                    if !output.script_pubkey.is_v1_p2tr() {
                        continue;
                    }

                    let out_script = &output.script_pubkey.as_bytes();
                    if out_script.len() < 34 { continue; }
                    let out_xonly_bytes = &out_script[2..34];
                    let out_xonly = XOnlyPublicKey::from_slice(out_xonly_bytes)
                        .map_err(|e| format!("invalid output xonly: {}", e))?;

                    // --- CORRECTED PARITY CHECK ---
                    
                    // 1. Get the full public key assuming Even parity (0).
                    let out_full = out_xonly.public_key(Parity::Even); 

                    // 2. Negate the full point (flips the Y-coordinate).
                    let negated_out_full = out_full.negate(&secp);

                    // 3. Convert the negated key back to XOnlyPublicKey for comparison.
                    let negated_out_xonly = negated_out_full.x_only_public_key().0;
                    // --- END CORRECTED PARITY CHECK ---

                    if out_xonly == expected_xonly || negated_out_xonly == expected_xonly {
                        // Match found!
                        results.push(ScannedOutput {
                            output_pubkey: hex::encode(out_xonly_bytes),
                            value: output.value,
                            txid: txid.clone(),
                            vout: j as u32,
                            tweak_data: hex::encode(tweak),
                        });
                        break;
                    }
                }
                k += 1;
            }
        }
        Ok(results)
    })() {
        Ok(results) => SPScanResult {
            success: true,
            results: Some(results),
            error: None,
        },
        Err(err) => SPScanResult {
            success: false,
            results: None,
            error: Some(err),
        },
    }
}

// --- TESTS (UNCHANGED) ---

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn test_address_encoding_decoding() {
        let secp = Secp256k1::new();
        let mut rng = OsRng;
        let scan_sk = SecretKey::new(&mut rng);
        let spend_sk = SecretKey::new(&mut rng);
        let scan_pk = SecpPublicKey::from_secret_key(&secp, &scan_sk);
        let spend_pk = SecpPublicKey::from_secret_key(&secp, &spend_sk);
        let address = encode_silent_payment_address(&scan_pk, &spend_pk, false).unwrap();
        let (decoded_scan, decoded_spend) = decode_silent_payment_address(&address).unwrap();
        assert_eq!(scan_pk, decoded_scan);
        assert_eq!(spend_pk, decoded_spend);
    }

    #[test]
    fn test_output_creation_and_scanning_bip352_corrected() {
        let secp = Secp256k1::new();
        let mut rng = OsRng;
        let scan_sk = SecretKey::new(&mut rng);
        let spend_sk = SecretKey::new(&mut rng);
        let scan_pk = SecpPublicKey::from_secret_key(&secp, &scan_sk);
        let spend_pk = SecpPublicKey::from_secret_key(&secp, &spend_sk);
        let input_sk = SecretKey::new(&mut rng);
        let input_pk = SecpPublicKey::from_secret_key(&secp, &input_sk);
        
        // 1. Setup InputHash (Mock data for test)
        let input_pubkeys = vec![input_pk];
        let a_sum = input_pubkeys[0]; // Only one input in this simple test
        
        let smallest_outpoint = OutPoint::default();
        let mut input_data = serialize(&smallest_outpoint);
        input_data.extend_from_slice(&a_sum.serialize());
        let input_hash_bytes = tagged_hash("BIP0352/Inputs", &input_data);


        // 2. Sender: Create Output with the correct InputHash
        let (output_xonly, _) =
            create_silent_payment_output_full(&input_sk, &scan_pk, &spend_pk, &input_hash_bytes, 0)
                .unwrap();
        let outputs = vec![(output_xonly, 100_000)];
        
        // 3. Receiver: Scan for Output
        let shared_secret = generate_shared_secret_s(&scan_sk, &input_pk, &input_hash_bytes).unwrap();
        let mut matches = Vec::new();
        for (idx, (output_xonly, _value)) in outputs.iter().enumerate() {
            let mut tweak_data = Vec::from(shared_secret);
            tweak_data.extend_from_slice(&(idx as u32).to_le_bytes());
            let tweak_hash = tagged_hash("BIP0352/Tweak", &tweak_data);
            let tweak_scalar = SecretKey::from_slice(&tweak_hash).unwrap();
            
            let tweak_point = SecpPublicKey::from_secret_key(&secp, &tweak_scalar);
            let expected_pubkey = spend_pk.combine(&tweak_point).unwrap();
            let expected_xonly = XOnlyPublicKey::from_slice(&expected_pubkey.serialize()[1..33]).unwrap();
            
            // Check original and negated parity (Test for correctness)
            let out_full = output_xonly.public_key(Parity::Even); 
            let negated_out_full = out_full.negate(&secp);
            let negated_out_xonly = negated_out_full.x_only_public_key().0;

            if output_xonly == &expected_xonly || negated_out_xonly == expected_xonly {
                 matches.push((idx, tweak_hash));
            }
        }
        
        assert_eq!(matches.len(), 1);
        assert_eq!(matches[0].0, 0);
    }
}