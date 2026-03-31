import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

const _kThemeKey = 'is_dark_theme';

class ThemeNotifier extends StateNotifier<bool> {
  ThemeNotifier() : super(false);

  final _storage = const FlutterSecureStorage();

  Future<void> init() async {
    final val = await _storage.read(key: _kThemeKey);
    state = val == 'true';
  }

  Future<void> toggle() async {
    state = !state;
    await _storage.write(key: _kThemeKey, value: state.toString());
  }
}

final themeProvider = StateNotifierProvider<ThemeNotifier, bool>(
  (ref) => ThemeNotifier()..init(),
);
