import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../state/app_controller.dart';
import '../tabs/stats_tab.dart';
import '../tabs/tables_tab.dart';
import '../tabs/today_tab.dart';
import '../theme/app_theme.dart';
import '../widgets/coach_mark_tour.dart';
import '../widgets/comprehensive_guide_dialog.dart';
import '../widgets/modals.dart';
import '../widgets/motion.dart';
import 'pin_lock_screen.dart';

class HomeScreen extends StatefulWidget {
  final AppController controller;

  const HomeScreen({super.key, required this.controller});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with WidgetsBindingObserver {
  final TourTargetKeys _tourKeys = TourTargetKeys();
  int _tabIndex = 0;
  bool _checkingDialogs = false;
  bool _permissionDialogShownThisLaunch = false;
  bool _showTour = false;
  late bool _unlocked;

  @override
  void initState() {
    super.initState();
    _unlocked = !widget.controller.isPinEnabled;
    WidgetsBinding.instance.addObserver(this);
    if (_unlocked) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _runStartupChecks();
      });
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused) {
      if (widget.controller.isPinEnabled && _unlocked) {
        setState(() => _unlocked = false);
      }
    } else if (state == AppLifecycleState.resumed) {
      _onAppResumed();
    }
  }

  Future<void> _onAppResumed() async {
    await widget.controller.reloadFromDisk();
    await widget.controller.refreshPermissions();
    if (!mounted || !_unlocked || _showTour) return;
    await _runMidnightAndNextChelleChecks();
  }

  Future<void> _runStartupChecks() async {
    if (_checkingDialogs || !mounted || !_unlocked) return;
    _checkingDialogs = true;
    try {
      if (!widget.controller.settings.onboardingCompleted) {
        var startedTour = false;
        await showComprehensiveGuideDialog(
          context,
          isFirstLaunch: true,
          onStartInteractiveTour: () {
            startedTour = true;
            _startInteractiveTour();
          },
        );
        if (!mounted) return;
        if (!startedTour) {
          await widget.controller.markOnboardingCompleted();
          if (!mounted) return;
          await _runPostTourChecks();
        }
        return;
      }
      await _runPostTourChecks();
    } finally {
      _checkingDialogs = false;
    }
  }

  void _openComprehensiveGuide() {
    showComprehensiveGuideDialog(
      context,
      isFirstLaunch: false,
      onStartInteractiveTour: _startInteractiveTour,
    );
  }

  Future<void> _runPostTourChecks() async {
    if (!mounted) return;
    if (!_permissionDialogShownThisLaunch &&
        !widget.controller.permissionStatus.isEssentialReady) {
      _permissionDialogShownThisLaunch = true;
      await showPermissionGuideDialog(context, widget.controller);
    }
    if (!mounted) return;
    await _checkResetsAndNextChelles();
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
    while (true) {
      if (!mounted) return;
      final resets = widget.controller.pendingResets;
      if (resets.isEmpty) break;
      await showPendingResetDialog(context, widget.controller, resets.first);
    }
    while (true) {
      if (!mounted) return;
      final nexts = widget.controller.pendingNextChelles;
      if (nexts.isEmpty) break;
      await showNextChelleSetupDialog(context, widget.controller, nexts.first);
    }
  }

  void _startInteractiveTour() {
    setState(() {
      _tabIndex = 0;
      _showTour = true;
    });
  }

  Future<void> _finishInteractiveTour() async {
    setState(() {
      _showTour = false;
    });
    final wasFirstTime = !widget.controller.settings.onboardingCompleted;
    if (wasFirstTime) {
      await widget.controller.markOnboardingCompleted();
      if (!mounted) return;
      _checkingDialogs = true;
      try {
        await _runPostTourChecks();
      } finally {
        _checkingDialogs = false;
      }
    }
  }

  void _selectTab(int idx) {
    if (_tabIndex == idx) return;
    HapticFeedback.selectionClick();
    setState(() => _tabIndex = idx);
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: widget.controller,
      builder: (context, _) {
        final pal = context.pal;

        if (widget.controller.isLoading) {
          return Scaffold(
            body: Center(
              child: CircularProgressIndicator(color: pal.turquoise),
            ),
          );
        }

        if (widget.controller.isPinEnabled && !_unlocked) {
          return PinLockScreen(
            controller: widget.controller,
            onUnlocked: () {
              setState(() => _unlocked = true);
              WidgetsBinding.instance.addPostFrameCallback((_) {
                _runStartupChecks();
              });
            },
          );
        }

        final permsOk = widget.controller.permissionStatus.isEssentialReady;

        return Stack(
          children: [
            Scaffold(
              extendBody: true,
              body: SafeArea(
                bottom: false,
                child: Column(
                  children: [
                    // هدر بالای برنامه + سوییچ سریع تم شب/روز + چرخ‌دنده تنظیمات شناور
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                      child: Row(
                        children: [
                          const ChelleLogoMark(size: 42),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'مهندس طلبه',
                                  style: Theme.of(context)
                                      .textTheme
                                      .headlineMedium,
                                ),
                                Text(
                                  'سلوک چهل‌روزه و نظم عادت‌ها',
                                  style: Theme.of(context)
                                      .textTheme
                                      .bodyMedium
                                      ?.copyWith(fontSize: 11.5),
                                ),
                              ],
                            ),
                          ),
                          ScaleTap(
                            onTap: _openComprehensiveGuide,
                            child: Container(
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                color: pal.surface,
                                borderRadius: BorderRadius.circular(14),
                                border: Border.all(color: pal.border),
                              ),
                              child: Icon(
                                Icons.help_outline_rounded,
                                color: pal.turquoise,
                                size: 20,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          ScaleTap(
                            onTap: () {
                              final nextMode = pal.isDark ? 'light' : 'dark';
                              widget.controller.updateThemeMode(nextMode);
                            },
                            child: Container(
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                color: pal.surface,
                                borderRadius: BorderRadius.circular(14),
                                border: Border.all(color: pal.border),
                              ),
                              child: Icon(
                                pal.isDark
                                    ? Icons.light_mode_rounded
                                    : Icons.dark_mode_rounded,
                                color: pal.gold,
                                size: 20,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Stack(
                            clipBehavior: Clip.none,
                            children: [
                              ScaleTap(
                                key: _tourKeys.settingsGear,
                                onTap: () => showFloatingSettingsDialog(
                                  context,
                                  widget.controller,
                                  onStartInteractiveTour: _startInteractiveTour,
                                  onOpenComprehensiveGuide:
                                      _openComprehensiveGuide,
                                ),
                                child: Container(
                                  padding: const EdgeInsets.all(10),
                                  decoration: BoxDecoration(
                                    color: pal.surface,
                                    borderRadius: BorderRadius.circular(14),
                                    border: Border.all(color: pal.border),
                                  ),
                                  child: Icon(
                                    Icons.settings_rounded,
                                    color: pal.lapis,
                                    size: 21,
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

                    // بدنه تب فعال با ترنزیشن روان محو + لغزش لطیف
                    Expanded(
                      child: AnimatedSwitcher(
                        duration: const Duration(milliseconds: 240),
                        switchInCurve: Curves.easeOutCubic,
                        switchOutCurve: Curves.easeInCubic,
                        transitionBuilder: (child, anim) {
                          return FadeTransition(
                            opacity: anim,
                            child: SlideTransition(
                              position: Tween<Offset>(
                                begin: const Offset(0, 0.025),
                                end: Offset.zero,
                              ).animate(anim),
                              child: child,
                            ),
                          );
                        },
                        child: KeyedSubtree(
                          key: ValueKey(_tabIndex),
                          child: _buildActiveTab(),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              bottomNavigationBar: _ModernFloatingNavBar(
                selectedIndex: _tabIndex,
                onSelect: _selectTab,
                todayKey: _tourKeys.tabToday,
                tablesKey: _tourKeys.tabTableA,
                statsKey: _tourKeys.tabStats,
              ),
            ),

            if (_showTour)
              InteractiveCoachTourOverlay(
                steps: buildManhajTourSteps(_tourKeys),
                currentTabIndex: _tabIndex,
                onSwitchTab: (idx) => setState(() => _tabIndex = idx),
                onFinish: _finishInteractiveTour,
              ),
          ],
        );
      },
    );
  }

  Widget _buildActiveTab() {
    switch (_tabIndex) {
      case 0:
        return TodayTab(
          controller: widget.controller,
          onGoToTableA: () => _selectTab(1),
          summaryKey: _tourKeys.todaySummary,
          calendarButtonKey: _tourKeys.calendarButton,
          habitsAreaKey: _tourKeys.todayHabitsArea,
        );
      case 1:
        return TablesTab(
          controller: widget.controller,
          headerKey: _tourKeys.tableAHeader,
          tableACardKey: _tourKeys.tableAFab,
          motivationCardKey: _tourKeys.motivationCard,
          tacticsCardKey: _tourKeys.tacticsCard,
        );
      case 2:
      default:
        return StatsTab(
          controller: widget.controller,
          overviewKey: _tourKeys.statsOverview,
          chartsKey: _tourKeys.statsCharts,
        );
    }
  }
}

/// نوار تب‌های شناور مدرن با کپسول لغزنده و افکت ایرانی-اسلامی
class _ModernFloatingNavBar extends StatelessWidget {
  final int selectedIndex;
  final ValueChanged<int> onSelect;
  final GlobalKey todayKey;
  final GlobalKey tablesKey;
  final GlobalKey statsKey;

  const _ModernFloatingNavBar({
    required this.selectedIndex,
    required this.onSelect,
    required this.todayKey,
    required this.tablesKey,
    required this.statsKey,
  });

  double _directionalAlignmentX(int idx) {
    switch (idx) {
      case 0:
        return -1.0;
      case 1:
        return 0.0;
      case 2:
      default:
        return 1.0;
    }
  }

  @override
  Widget build(BuildContext context) {
    final pal = context.pal;
    final items = [
      (
        key: todayKey,
        label: 'امروز',
        icon: Icons.wb_sunny_outlined,
        activeIcon: Icons.wb_sunny_rounded,
      ),
      (
        key: tablesKey,
        label: 'جداول',
        icon: Icons.grid_view_outlined,
        activeIcon: Icons.grid_view_rounded,
      ),
      (
        key: statsKey,
        label: 'آمار',
        icon: Icons.bar_chart_outlined,
        activeIcon: Icons.bar_chart_rounded,
      ),
    ];

    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(18, 4, 18, 12),
        child: Container(
          height: 66,
          padding: const EdgeInsets.all(6),
          decoration: BoxDecoration(
            color: pal.surface.withValues(alpha: pal.isDark ? 0.96 : 0.98),
            borderRadius: BorderRadius.circular(28),
            border: Border.all(
              color: pal.gold.withValues(alpha: pal.isDark ? 0.35 : 0.45),
              width: 1.1,
            ),
            boxShadow: [
              BoxShadow(
                color: pal.isDark
                    ? Colors.black.withValues(alpha: 0.45)
                    : AppColors.lapis.withValues(alpha: 0.14),
                blurRadius: 22,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: Stack(
            children: [
              // کپسول لغزنده فعال زیر تب انتخاب‌شده
              AnimatedAlign(
                alignment: AlignmentDirectional(
                  _directionalAlignmentX(selectedIndex),
                  0,
                ),
                duration: const Duration(milliseconds: 260),
                curve: Curves.easeOutCubic,
                child: FractionallySizedBox(
                  widthFactor: 1 / 3,
                  heightFactor: 1.0,
                  child: Container(
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [AppColors.turquoise, AppColors.lapis],
                        begin: Alignment.topRight,
                        end: Alignment.bottomLeft,
                      ),
                      borderRadius: BorderRadius.circular(22),
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.turquoise.withValues(alpha: 0.28),
                          blurRadius: 10,
                          offset: const Offset(0, 3),
                        ),
                      ],
                    ),
                  ),
                ),
              ),

              // دکمه‌های ۳ تب
              Row(
                children: List.generate(items.length, (i) {
                  final item = items[i];
                  final active = selectedIndex == i;
                  return Expanded(
                    child: GestureDetector(
                      key: item.key,
                      behavior: HitTestBehavior.opaque,
                      onTap: () => onSelect(i),
                      child: SizedBox.expand(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            AnimatedScale(
                              scale: active ? 1.1 : 1.0,
                              duration: const Duration(milliseconds: 200),
                              curve: Curves.easeOutCubic,
                              child: Icon(
                                active ? item.activeIcon : item.icon,
                                size: 22,
                                color: active ? Colors.white : pal.textSecondary,
                              ),
                            ),
                            const SizedBox(height: 2),
                            AnimatedDefaultTextStyle(
                              duration: const Duration(milliseconds: 200),
                              style: TextStyle(
                                fontFamily: 'Vazirmatn',
                                fontSize: active ? 11.5 : 11,
                                fontWeight:
                                    active ? FontWeight.w800 : FontWeight.w600,
                                color: active
                                    ? AppColors.goldSoft
                                    : pal.textSecondary,
                              ),
                              child: Text(item.label),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                }),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
