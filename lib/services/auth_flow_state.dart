import 'package:flutter/foundation.dart';

class AuthFlowState {
  AuthFlowState._();

  static final ValueNotifier<bool> requireManualLogin = ValueNotifier<bool>(
    false,
  );
}
