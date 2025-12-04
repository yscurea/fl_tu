import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

/// ScaffoldMessengerのGlobalKeyを提供するProvider。
final messengerKeyProvider = Provider.autoDispose(
  (final ref) => GlobalKey<ScaffoldMessengerState>(),
);
