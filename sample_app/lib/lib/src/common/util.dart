import 'package:flutter/material.dart';
import 'package:fpdart/fpdart.dart';

/// copyWithでnullableな値をOptionで受け取るときに、
/// Noneを渡すと値をクリアし、何も渡さないと現在の値を維持するための拡張
extension NullableOptionValue<T> on Option<T>? {
  T? getNewValue(final T? currentValue) {
    return this?.fold(() => null, (final value) => value) ?? currentValue;
  }
}

extension FormKeyExtension on GlobalKey<FormState> {
  bool isInvalid() {
    return !(currentState?.validate() ?? false);
  }
}
