import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

final globalShortcutsProvider =
    Provider.autoDispose<Map<ShortcutActivator, Intent>>((final ref) => {});
