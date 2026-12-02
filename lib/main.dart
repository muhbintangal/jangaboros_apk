import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:provider/provider.dart';

import 'app.dart';
import 'data/database/app_database.dart';
import 'data/repositories/alert_log_repository.dart';
import 'data/repositories/budget_repository.dart';
import 'data/repositories/kategori_repository.dart';
import 'data/repositories/transaksi_repository.dart';
import 'features/dashboard/dashboard_controller.dart';
import 'features/transaksi/transaksi_controller.dart';
import 'services/budget_service.dart';
import 'services/notification_service.dart';
import 'services/pdf_service.dart';
import 'services/receipt_scanner_service.dart';
import 'widgets/startup_splash.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const AppBootstrap());
}

class AppBootstrap extends StatefulWidget {
  const AppBootstrap({super.key});

  @override
  State<AppBootstrap> createState() => _AppBootstrapState();
}

class _AppBootstrapState extends State<AppBootstrap> {
  _AppServices? _services;
  Object? _startupError;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _initialize();
  }

  Future<void> _initialize() async {
    setState(() {
      _loading = true;
      _startupError = null;
    });
    try {
      final database = await AppDatabase().database;
      final transactionRepository = TransaksiRepository(database);
      final categoryRepository = KategoriRepository(database);
      final budgetRepository = BudgetRepository(database);
      final alertLogRepository = AlertLogRepository(database);
      final budgetService = BudgetService(
        budgetRepository: budgetRepository,
        transaksiRepository: transactionRepository,
        alertLogRepository: alertLogRepository,
      );
      final notificationService = NotificationService();
      final receiptScannerService = ReceiptScannerService();
      if (!mounted) return;
      setState(() {
        _services = _AppServices(
          transactionRepository: transactionRepository,
          categoryRepository: categoryRepository,
          budgetRepository: budgetRepository,
          alertLogRepository: alertLogRepository,
          budgetService: budgetService,
          notificationService: notificationService,
          receiptScannerService: receiptScannerService,
          pdfService: PdfService(
            transaksiRepository: transactionRepository,
            kategoriRepository: categoryRepository,
          ),
        );
        _loading = false;
      });
    } on Object catch (error) {
      if (!mounted) return;
      setState(() {
        _startupError = error;
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (kIsWeb) {
      return MaterialApp(
        title: 'JanganBoros',
        debugShowCheckedModeBanner: false,
        locale: const Locale('id'),
        supportedLocales: const [Locale('id')],
        localizationsDelegates: GlobalMaterialLocalizations.delegates,
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF176B58)),
          useMaterial3: true,
        ),
        home: const Scaffold(
          body: Center(
            child: Padding(
              padding: EdgeInsets.all(24),
              child: Text(
                'JanganBoros hanya dapat dijalankan di perangkat Android. '
                'Database terenkripsi aplikasi tidak mendukung web.',
                textAlign: TextAlign.center,
              ),
            ),
          ),
        ),
      );
    }

    final services = _services;
    if (services != null) {
      return MultiProvider(
        providers: [
          Provider.value(value: services.transactionRepository),
          Provider.value(value: services.categoryRepository),
          Provider.value(value: services.budgetRepository),
          Provider.value(value: services.alertLogRepository),
          Provider.value(value: services.budgetService),
          Provider.value(value: services.pdfService),
          Provider.value(value: services.notificationService),
          ChangeNotifierProvider(
            create: (_) => DashboardController(
              transaksiRepository: services.transactionRepository,
              budgetRepository: services.budgetRepository,
            )..load(),
          ),
          ChangeNotifierProvider(
            create: (_) => TransaksiController(
              services.transactionRepository,
              receiptScannerService: services.receiptScannerService,
            ),
          ),
        ],
        child: const MyApp(),
      );
    }

    return MaterialApp(
      title: 'JanganBoros',
      debugShowCheckedModeBanner: false,
      locale: const Locale('id'),
      supportedLocales: const [Locale('id')],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF176B58)),
        useMaterial3: true,
      ),
      darkTheme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF176B58),
          brightness: Brightness.dark,
        ),
        useMaterial3: true,
      ),
      themeMode: ThemeMode.system,
      home: _loading
          ? const StartupSplash()
          : Scaffold(
              body: Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.error_outline, size: 48),
                      const SizedBox(height: 12),
                      const Text(
                        'JanganBoros tidak dapat membuka penyimpanan lokal.',
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Rincian: $_startupError',
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 16),
                      FilledButton(
                        onPressed: _initialize,
                        child: const Text('Coba lagi'),
                      ),
                    ],
                  ),
                ),
              ),
            ),
    );
  }
}

class _AppServices {
  const _AppServices({
    required this.transactionRepository,
    required this.categoryRepository,
    required this.budgetRepository,
    required this.alertLogRepository,
    required this.budgetService,
    required this.notificationService,
    required this.receiptScannerService,
    required this.pdfService,
  });

  final TransaksiRepository transactionRepository;
  final KategoriRepository categoryRepository;
  final BudgetRepository budgetRepository;
  final AlertLogRepository alertLogRepository;
  final BudgetService budgetService;
  final NotificationService notificationService;
  final ReceiptScannerService receiptScannerService;
  final PdfService pdfService;
}
