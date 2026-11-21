import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:provider/provider.dart';

import 'core/app_spacing.dart';
import 'data/repositories/transaksi_repository.dart';
import 'features/dashboard/dashboard_page.dart';
import 'features/dashboard/dashboard_controller.dart';
import 'features/riwayat/riwayat_page.dart';
import 'features/laporan/laporan_page.dart';
import 'features/pengaturan/pengaturan_page.dart';
import 'features/transaksi/form_transaksi_page.dart';
import 'services/first_run_notice.dart';
import 'services/notification_service.dart';
import 'services/reminder_worker.dart';

import 'package:workmanager/workmanager.dart';

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'JanganBoros',
    debugShowCheckedModeBanner: false,
    locale: const Locale('id'),
    supportedLocales: const [Locale('id')],
    localizationsDelegates: GlobalMaterialLocalizations.delegates,
    theme: _buildTheme(Brightness.light),
    darkTheme: _buildTheme(Brightness.dark),
    themeMode: ThemeMode.system,
    builder: (context, child) {
      final media = MediaQuery.of(context);
      return MediaQuery(
        data: media.copyWith(
          textScaler: media.textScaler.clamp(maxScaleFactor: 1.3),
        ),
        child: child!,
      );
    },
    home: const HomeShell(),
  );

  ThemeData _buildTheme(Brightness brightness) {
    final scheme = ColorScheme.fromSeed(
      seedColor: const Color(0xFF176B58),
      brightness: brightness,
    );
    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: brightness == Brightness.light
          ? const Color(0xFFF7F8F5)
          : const Color(0xFF111613),
      cardTheme: CardThemeData(
        margin: const EdgeInsets.only(bottom: AppSpacing.cardGap),
        elevation: 1,
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppSpacing.cornerRadius),
        ),
        surfaceTintColor: Colors.transparent,
      ),
      inputDecorationTheme: InputDecorationThemeData(
        filled: true,
        fillColor: scheme.surfaceContainerHighest.withValues(alpha: 0.28),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppSpacing.fieldRadius),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppSpacing.fieldRadius),
          borderSide: BorderSide(color: scheme.outlineVariant),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppSpacing.fieldRadius),
          borderSide: BorderSide(color: scheme.primary, width: 1.5),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppSpacing.fieldRadius),
          borderSide: BorderSide(color: scheme.error),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size.fromHeight(48),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppSpacing.fieldRadius),
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size.fromHeight(48),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppSpacing.fieldRadius),
          ),
        ),
      ),
    );
  }
}

class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _selectedIndex = 0;
  int _transactionRevision = 0;
  final List<String> _titles = const [
    'Dashboard',
    'Riwayat',
    'Laporan',
    'Pengaturan',
  ];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _initializeAppFeatures();
    });
  }

  Future<void> _initializeAppFeatures() async {
    try {
      final notificationService = context.read<NotificationService>();
      final transactionRepository = context.read<TransaksiRepository>();
      await FirstRunNotice().showIfRequired(context);
      if (!mounted) return;
      await notificationService.inisialisasi();
      final notificationAllowed = await notificationService.mintaIzin();
      await Workmanager().initialize(reminderCallbackDispatcher);
      if (!notificationAllowed) return;
      await ReminderWorker(
        transaksiRepository: transactionRepository,
        notificationService: notificationService,
      ).jadwalHarian();
    } on Object catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Pengingat harian tidak dapat disiapkan: $error'),
        ),
      );
    }
  }

  void _selectPage(int index) {
    setState(() {
      _selectedIndex = index;
      if (index == 1 || index == 2) _transactionRevision++;
    });
  }

  void _openHistory() => _selectPage(1);

  @override
  Widget build(BuildContext context) {
    final pages = <Widget>[
      DashboardPage(onViewAllTransactions: _openHistory),
      RiwayatPage(refreshToken: _transactionRevision),
      LaporanPage(
        onViewAllTransactions: _openHistory,
        refreshToken: _transactionRevision,
      ),
      const PengaturanPage(),
    ];
    return Scaffold(
      appBar: AppBar(title: Text(_titles[_selectedIndex])),
      body: IndexedStack(index: _selectedIndex, children: pages),
      floatingActionButton: _selectedIndex < 2
          ? FloatingActionButton(
              tooltip: 'Tambah transaksi',
              onPressed: () async {
                await Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => const FormTransaksiPage(),
                  ),
                );
                if (context.mounted) {
                  setState(() => _transactionRevision++);
                  await context.read<DashboardController>().load();
                }
              },
              child: const Icon(Icons.add),
            )
          : null,
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        onDestinationSelected: _selectPage,
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home),
            label: 'Dashboard',
          ),
          NavigationDestination(
            icon: Icon(Icons.receipt_long_outlined),
            selectedIcon: Icon(Icons.receipt_long),
            label: 'Riwayat',
          ),
          NavigationDestination(
            icon: Icon(Icons.pie_chart_outline),
            selectedIcon: Icon(Icons.pie_chart),
            label: 'Laporan',
          ),
          NavigationDestination(
            icon: Icon(Icons.settings_outlined),
            selectedIcon: Icon(Icons.settings),
            label: 'Pengaturan',
          ),
        ],
      ),
    );
  }
}
