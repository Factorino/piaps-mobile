import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'providers/auth_provider.dart';
import 'providers/report_provider.dart';
import 'screens/auth/login_screen.dart';
import 'screens/home_screen.dart';
import 'services/api_client.dart';
import 'services/auth_service.dart';
import 'services/directory_service.dart';
import 'services/report_service.dart';
import 'services/storage_service.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const PayrollApp());
}

class PayrollApp extends StatefulWidget {
  const PayrollApp({super.key});

  @override
  State<PayrollApp> createState() => _PayrollAppState();
}

class _PayrollAppState extends State<PayrollApp> {
  late final StorageService _storage;
  late final ApiClient _api;
  late final AuthService _authService;
  late final ReportService _reportService;
  late final DirectoryService _directoryService;
  late final AuthProvider _authProvider;
  late final ReportProvider _reportProvider;

  @override
  void initState() {
    super.initState();
    _storage = StorageService();
    _api = ApiClient(_storage);
    _authService = AuthService(_api, _storage);
    _reportService = ReportService(_api);
    _directoryService = DirectoryService(_api);

    _authProvider = AuthProvider(_authService);
    _reportProvider = ReportProvider(_reportService);

    _api.onForceLogout = () async {
      await _authProvider.logout();
    };

    _authProvider.tryRestoreSession();
  }

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: _authProvider),
        ChangeNotifierProvider.value(value: _reportProvider),
        Provider.value(value: _directoryService),
      ],
      child: MaterialApp(
        title: 'Зарплата клиники',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          colorSchemeSeed: const Color(0xFF1565C0),
          useMaterial3: true,
          brightness: Brightness.light,
        ),
        darkTheme: ThemeData(
          colorSchemeSeed: const Color(0xFF1565C0),
          useMaterial3: true,
          brightness: Brightness.dark,
        ),
        localizationsDelegates: const [
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        supportedLocales: const [Locale('ru')],
        locale: const Locale('ru'),
        home: Consumer<AuthProvider>(
          builder: (_, auth, _) {
            if (auth.isLoggedIn) return const HomeScreen();
            return const LoginScreen();
          },
        ),
      ),
    );
  }
}
