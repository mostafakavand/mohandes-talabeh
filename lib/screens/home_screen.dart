import 'package:flutter/material.dart';
import '../state/app_controller.dart';
import '../tabs/calendar_tab.dart';
import '../tabs/stats_tab.dart';
import '../tabs/table_a_tab.dart';
import '../tabs/today_tab.dart';
import '../theme/app_theme.dart';
import '../widgets/modals.dart';

class HomeScreen extends StatefulWidget {
  final AppController controller;

  const HomeScreen({super.key, required this.controller});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with WidgetsBindingObserver {
  int _tabIndex = 0;
  bool _checkingDialogs = false;
  bool _permissionDialogShownThisLaunch = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _runStartupChecks();
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _onAppResumed();
    }
  }

  Future<void> _onAppResumed() async {
    await widget.controller.refreshPermissions();
    if (!mounted) return;
    await _runMidnightAndNextChelleChecks();
  }

  Future<void> _runStartupChecks() async {
    if (_checkingDialogs || !mounted) return;
    _checkingDialogs = true;
    try {
      if (!_permissionDialogShownThisLaunch &&
          !widget.controller.permissionStatus.isEssentialReady) {
        _permissionDialogShownThisLaunch = true;
        await showPermissionGuideDialog(context, widget.controller);
      }
      if (!mounted) return;
      await _checkResetsAndNextChelles();
    } finally {
      _checkingDialogs = false;
    }
  }

  Future<void> _runMidnightAndNextChelleChecks() async {
    if (_checkingDialogs || !mounted) return;
    _checkingDialogs = true;
    try {
      await _checkResetsAndNextChelles();
    } finally {
      _checkingDialogs = false;
    }
  }

  Future<void> _checkResetsAndNextChelles() async {
    while (mounted) {
      final resets = widget.controller.pendingResets;
      if (resets.isEmpty) break;
      if (!context.mounted) return;
      await showPendingResetDialog(context, widget.controller, resets.first);
    }
    while (mounted) {
      final nexts = widget.controller.pendingNextChelles;
      if (nexts.isEmpty) break;
      if (!context.mounted) return;
      await showNextChelleSetupDialog(context, widget.controller, nexts.first);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: widget.controller,
      builder: (context, _) {
        if (widget.controller.isLoading) {
          return const Scaffold(
            body: Center(
              child: CircularProgressIndicator(color: AppColors.turquoise),
            ),
          );
        }

        final permsOk = widget.controller.permissionStatus.isEssentialReady;

        return Scaffold(
          body: SafeArea(
            child: Column(
              children: [
                // هدر بالای برنامه + آیکون چرخ‌دنده تنظیمات شناور در گوشه بالا
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                  child: Row(
                    children: [
                      Container(
                        width: 42,
                        height: 42,
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: [AppColors.turquoise, AppColors.lapis],
                            begin: Alignment.topRight,
                            end: Alignment.bottomLeft,
                          ),
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: const Icon(
                          Icons.auto_awesome_mosaic_rounded,
                          color: AppColors.goldSoft,
                          size: 22,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'چله',
                              style: Theme.of(context).textTheme.headlineMedium,
                            ),
                            Text(
                              'سلوک چهل‌روزه با عادت‌های کوچک و پایدار',
                              style: Theme.of(context)
                                  .textTheme
                                  .bodyMedium
                                  ?.copyWith(fontSize: 11.5),
                            ),
                          ],
                        ),
                      ),
                      Stack(
                        clipBehavior: Clip.none,
                        children: [
                          Material(
                            color: AppColors.surface,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                              side: const BorderSide(color: AppColors.border),
                            ),
                            child: InkWell(
                              borderRadius: BorderRadius.circular(14),
                              onTap: () => showFloatingSettingsDialog(
                                context,
                                widget.controller,
                              ),
                              child: const Padding(
                                padding: EdgeInsets.all(10),
                                child: Icon(
                                  Icons.settings_rounded,
                                  color: AppColors.lapis,
                                  size: 22,
                                ),
                              ),
                            ),
                          ),
                          if (!permsOk)
                            Positioned(
                              top: -2,
                              right: -2,
                              child: Container(
                                width: 10,
                                height: 10,
                                decoration: const BoxDecoration(
                                  color: AppColors.specialBite,
                                  shape: BoxShape.circle,
                                ),
                              ),
                            ),
                        ],
                      ),
                    ],
                  ),
                ),

                // بدنه تب فعال با ترنزیشن روان
                Expanded(
                  child: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 240),
                    switchInCurve: Curves.easeOut,
                    switchOutCurve: Curves.easeIn,
                    child: KeyedSubtree(
                      key: ValueKey(_tabIndex),
                      child: _buildActiveTab(),
                    ),
                  ),
                ),
              ],
            ),
          ),
          bottomNavigationBar: Container(
            decoration: BoxDecoration(
              color: AppColors.surface,
              border: const Border(top: BorderSide(color: AppColors.border)),
              boxShadow: [
                BoxShadow(
                  color: AppColors.lapis.withValues(alpha: 0.05),
                  blurRadius: 16,
                  offset: const Offset(0, -4),
                ),
              ],
            ),
            child: NavigationBar(
              selectedIndex: _tabIndex,
              backgroundColor: AppColors.surface,
              indicatorColor: AppColors.turquoiseSoft,
              elevation: 0,
              height: 70,
              labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
              onDestinationSelected: (idx) => setState(() => _tabIndex = idx),
              destinations: const [
                NavigationDestination(
                  icon: Icon(Icons.wb_sunny_outlined),
                  selectedIcon:
                      Icon(Icons.wb_sunny_rounded, color: AppColors.turquoise),
                  label: 'امروز',
                ),
                NavigationDestination(
                  icon: Icon(Icons.calendar_month_outlined),
                  selectedIcon: Icon(Icons.calendar_month_rounded,
                      color: AppColors.turquoise),
                  label: 'تقویم',
                ),
                NavigationDestination(
                  icon: Icon(Icons.menu_book_outlined),
                  selectedIcon:
                      Icon(Icons.menu_book_rounded, color: AppColors.turquoise),
                  label: 'جدول الف',
                ),
                NavigationDestination(
                  icon: Icon(Icons.bar_chart_outlined),
                  selectedIcon:
                      Icon(Icons.bar_chart_rounded, color: AppColors.turquoise),
                  label: 'آمار',
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildActiveTab() {
    switch (_tabIndex) {
      case 0:
        return TodayTab(
          controller: widget.controller,
          onGoToTableA: () => setState(() => _tabIndex = 2),
        );
      case 1:
        return CalendarTab(controller: widget.controller);
      case 2:
        return TableATab(controller: widget.controller);
      case 3:
      default:
        return StatsTab(controller: widget.controller);
    }
  }
}
