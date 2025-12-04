import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';

mixin TextEditingControllerUtilMixin {
  /// riverpodで管理している値と[TextEditingController]の値を同期させる。
  ///
  /// [controller]の値が変更された場合、
  /// [currentValue]を更新する処理はonChangedなどの役
  void watchControllerValue({
    required final TextEditingController controller,
    required final String? currentValue, // watchで取得する現在の値
  }) {
    useEffect(
      () {
        // onChangedなどを使ってcontrollerの値が変わったときに
        // riverpodで管理している値も更新されているなら、controllerの値を上書きしない
        if (controller.text == currentValue) {
          return null;
        }
        // 内容を更新して、カーソルを末尾に移動させる
        WidgetsBinding.instance.addPostFrameCallback((final _) {
          controller
            ..text = currentValue ?? ''
            ..selection = TextSelection.fromPosition(
              TextPosition(offset: controller.text.length),
            );
        });
        return null;
      },
      // 監視対象が変わったときに実行するように設定
      [currentValue],
    );
  }
}
