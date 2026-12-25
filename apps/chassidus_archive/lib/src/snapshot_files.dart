import 'package:flutter/services.dart';

/// Reads a file of the bundled data, by its asset key.
typedef LoadAsset = Future<Uint8List> Function(String key);

Future<Uint8List> loadAsset(String key) async =>
    Uint8List.sublistView(await rootBundle.load(key));
