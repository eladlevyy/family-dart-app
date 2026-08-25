import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'design_system/tokens.dart';
import 'providers/app_provider.dart';
import 'screens/home_screen.dart';
import 'screens/chore_management_screen.dart';
import 'screens/child_management_screen.dart';
import 'screens/rewards_screen.dart';
import 'screens/settings_screen.dart';

class KidsChoresApp extends StatelessWidget {
  const KidsChoresApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AppProvider()..initialize()),
      ],
      child: MaterialApp(
        title: 'Kids Chores',
        debugShowCheckedModeBanner: false,
        theme: _buildLightTheme(),
        darkTheme: _buildDarkTheme(),
        themeMode: ThemeMode.system,
        home: const AppShell(),
        routes: {
          '/chore-management': (context) => const ChoreManagementScreen(),
          '/child-management': (context) => const ChildManagementScreen(),
          '/rewards': (context) => const RewardsScreen(),
          '/settings': (context) => const SettingsScreen(),
        },
      ),
    );
  }

  ThemeData _buildLightTheme() {
    return _buildTheme(
      brightness: Brightness.light,
      primaryColor: AppTokens.primary,
      secondaryColor: AppTokens.secondary,
      surfaceColor: AppTokens.surfaceLight,
      cardColor: AppTokens.cardLight,
      appBarColor: AppTokens.appBarLight,
      textPrimaryColor: AppTokens.textPrimaryLight,
      dividerColor: AppTokens.dividerLight,
      inputFillColor: AppTokens.inputFillLight,
      inputBorderColor: AppTokens.inputBorderLight,
      inputFocusedBorderColor: AppTokens.inputFocusedBorderLight,
      snackBarColor: AppTokens.snackBarLight,
      avatarBgColor: AppTokens.avatarBgLight,
    );
  }

  ThemeData _buildDarkTheme() {
    return _buildTheme(
      brightness: Brightness.dark,
      primaryColor: AppTokens.primaryDark,
      secondaryColor: AppTokens.secondaryDark,
      surfaceColor: AppTokens.surfaceDark,
      cardColor: AppTokens.cardDark,
      appBarColor: AppTokens.appBarDark,
      textPrimaryColor: AppTokens.textPrimaryDark,
      dividerColor: AppTokens.dividerDark,
      inputFillColor: AppTokens.inputFillDark,
      inputBorderColor: AppTokens.inputBorderDark,
      inputFocusedBorderColor: AppTokens.inputFocusedBorderDark,
      snackBarColor: AppTokens.snackBarDark,
      avatarBgColor: AppTokens.avatarBgDark,
    );
  }

  ThemeData _buildTheme({
    required Brightness brightness,
    required Color primaryColor,
    required Color secondaryColor,
    required Color surfaceColor,
    required Color cardColor,
    required Color appBarColor,
    required Color textPrimaryColor,
    required Color dividerColor,
    required Color inputFillColor,
    required Color inputBorderColor,
    required Color inputFocusedBorderColor,
    required Color snackBarColor,
    required Color avatarBgColor,
  }) {
    final nunito = GoogleFonts.nunitoTextTheme(
      ThemeData(brightness: brightness).textTheme,
    );
    return ThemeData(
      useMaterial3: true,
      fontFamily: GoogleFonts.nunito().fontFamily,
      colorScheme: ColorScheme.fromSeed(
        seedColor: primaryColor,
        brightness: brightness,
        primary: primaryColor,
        secondary: secondaryColor,
        surface: surfaceColor,
        error: AppTokens.error,
      ),
      scaffoldBackgroundColor: surfaceColor,
      appBarTheme: AppBarTheme(
        centerTitle: true,
        elevation: 0,
        backgroundColor: appBarColor,
        foregroundColor: textPrimaryColor,
        titleTextStyle: GoogleFonts.fredoka(
          fontSize: 22,
          fontWeight: FontWeight.w600,
          color: textPrimaryColor,
        ),
      ),
      cardTheme: CardThemeData(
        elevation: 0,
        color: cardColor,
        shadowColor: primaryColor.withValues(alpha: 0.16),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppTokens.radiusLg),
        ),
        margin: AppTokens.cardMargin,
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: primaryColor,
        foregroundColor: AppTokens.textOnPrimary,
        shape: const StadiumBorder(),
        elevation: AppTokens.elevation3,
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: primaryColor,
          foregroundColor: AppTokens.textOnPrimary,
          padding: AppTokens.buttonPadding,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppTokens.radiusXl),
          ),
          textStyle: AppTokens.titleMedium,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: primaryColor,
          padding: AppTokens.buttonPadding,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppTokens.radiusXl),
          ),
          textStyle: AppTokens.titleMedium,
          side: BorderSide(color: primaryColor, width: 2),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: primaryColor,
          padding: AppTokens.buttonPadding,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppTokens.radiusMd),
          ),
          textStyle: AppTokens.titleMedium,
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: inputFillColor,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppTokens.radiusMd),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppTokens.radiusMd),
          borderSide: BorderSide(color: inputBorderColor),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppTokens.radiusMd),
          borderSide: BorderSide(color: inputFocusedBorderColor, width: 2),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppTokens.radiusMd),
          borderSide: BorderSide(color: AppTokens.inputErrorBorder),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppTokens.radiusMd),
          borderSide: BorderSide(color: AppTokens.inputErrorBorder, width: 2),
        ),
        contentPadding: AppTokens.inputPadding,
        labelStyle: AppTokens.bodyMedium.copyWith(color: textPrimaryColor.withValues(alpha: 0.7)),
        hintStyle: AppTokens.bodyMedium.copyWith(color: textPrimaryColor.withValues(alpha: 0.5)),
        errorStyle: AppTokens.bodySmall.copyWith(color: AppTokens.error),
      ),
      chipTheme: ChipThemeData(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppTokens.radiusMd),
        ),
        labelStyle: AppTokens.labelMedium,
        padding: AppTokens.chipPadding,
        backgroundColor: primaryColor.withValues(alpha: 0.1),
        selectedColor: primaryColor.withValues(alpha: 0.2),
        checkmarkColor: primaryColor,
        side: BorderSide(color: dividerColor),
      ),
      dividerTheme: DividerThemeData(
        color: dividerColor,
        thickness: AppTokens.dividerThickness,
        space: AppTokens.spaceSm,
      ),
      listTileTheme: ListTileThemeData(
        contentPadding: AppTokens.listTilePadding,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppTokens.radiusMd),
        ),
        tileColor: cardColor,
        selectedTileColor: primaryColor.withValues(alpha: 0.1),
        textColor: textPrimaryColor,
        iconColor: textPrimaryColor.withValues(alpha: 0.7),
      ),
      dialogTheme: DialogThemeData(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppTokens.radius2xl),
        ),
        backgroundColor: cardColor,
        titleTextStyle: AppTokens.headlineSmall.copyWith(color: textPrimaryColor),
        contentTextStyle: AppTokens.bodyLarge.copyWith(color: textPrimaryColor),
        surfaceTintColor: Colors.transparent,
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: cardColor,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(
            top: Radius.circular(AppTokens.radius2xl),
          ),
        ),
        surfaceTintColor: Colors.transparent,
        modalBackgroundColor: cardColor,
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppTokens.snackbarRadius),
        ),
        backgroundColor: snackBarColor,
        contentTextStyle: AppTokens.bodyMedium.copyWith(color: Colors.white),
        actionTextColor: secondaryColor,
      ),
      tabBarTheme: TabBarThemeData(
        labelColor: AppTokens.textOnPrimary,
        unselectedLabelColor: textPrimaryColor.withValues(alpha: 0.7),
        indicator: BoxDecoration(
          color: primaryColor,
          borderRadius: BorderRadius.circular(AppTokens.radiusFull),
        ),
        indicatorSize: TabBarIndicatorSize.tab,
        labelStyle: AppTokens.titleMedium.copyWith(fontWeight: FontWeight.w700),
        unselectedLabelStyle: AppTokens.titleMedium,
        dividerColor: Colors.transparent,
        overlayColor: WidgetStateProperty.all(primaryColor.withValues(alpha: 0.08)),
      ),
      textTheme: nunito.copyWith(
        displayLarge: AppTokens.displayLarge.copyWith(color: textPrimaryColor),
        displayMedium: AppTokens.displayMedium.copyWith(color: textPrimaryColor),
        displaySmall: AppTokens.displaySmall.copyWith(color: textPrimaryColor),
        headlineLarge: AppTokens.headlineLarge.copyWith(color: textPrimaryColor),
        headlineMedium: AppTokens.headlineMedium.copyWith(color: textPrimaryColor),
        headlineSmall: AppTokens.headlineSmall.copyWith(color: textPrimaryColor),
        titleLarge: AppTokens.titleLarge.copyWith(color: textPrimaryColor),
        titleMedium: AppTokens.titleMedium.copyWith(color: textPrimaryColor),
        titleSmall: AppTokens.titleSmall.copyWith(color: textPrimaryColor),
        bodyLarge: AppTokens.bodyLarge.copyWith(color: textPrimaryColor),
        bodyMedium: AppTokens.bodyMedium.copyWith(color: textPrimaryColor),
        bodySmall: AppTokens.bodySmall.copyWith(color: textPrimaryColor.withValues(alpha: 0.7)),
        labelLarge: AppTokens.labelLarge.copyWith(color: textPrimaryColor),
        labelMedium: AppTokens.labelMedium.copyWith(color: textPrimaryColor),
        labelSmall: AppTokens.labelSmall.copyWith(color: textPrimaryColor.withValues(alpha: 0.7)),
      ),
      iconTheme: IconThemeData(
        color: textPrimaryColor,
        size: AppTokens.iconMd,
      ),
      primaryIconTheme: IconThemeData(
        color: AppTokens.textOnPrimary,
        size: AppTokens.iconMd,
      ),
      progressIndicatorTheme: ProgressIndicatorThemeData(
        color: primaryColor,
        linearTrackColor: primaryColor.withValues(alpha: 0.2),
        circularTrackColor: primaryColor.withValues(alpha: 0.2),
      ),
      sliderTheme: SliderThemeData(
        activeTrackColor: primaryColor,
        inactiveTrackColor: primaryColor.withValues(alpha: 0.2),
        thumbColor: primaryColor,
        overlayColor: primaryColor.withValues(alpha: 0.1),
        valueIndicatorColor: primaryColor,
        valueIndicatorTextStyle: AppTokens.bodySmall.copyWith(color: AppTokens.textOnPrimary),
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) return primaryColor;
          return Colors.grey.shade400;
        }),
        trackColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) return primaryColor.withValues(alpha: 0.5);
          return Colors.grey.shade300;
        }),
      ),
      checkboxTheme: CheckboxThemeData(
        fillColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) return primaryColor;
          return Colors.transparent;
        }),
        checkColor: WidgetStateProperty.all(AppTokens.textOnPrimary),
        side: BorderSide(color: dividerColor, width: 2),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppTokens.radiusSm)),
      ),
      radioTheme: RadioThemeData(
        fillColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) return primaryColor;
          return dividerColor;
        }),
      ),
    );
  }
}

class AppShell extends StatefulWidget {
  const AppShell({super.key});

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> with WidgetsBindingObserver {
  int _selectedIndex = 0;

  static const List<Widget> _screens = [
    HomeScreen(),
    ChoreManagementScreen(),
    ChildManagementScreen(),
    RewardsScreen(),
    SettingsScreen(),
  ];

  static const List<NavigationDestination> _destinations = [
    NavigationDestination(
      icon: Icon(Icons.home_outlined),
      selectedIcon: Icon(Icons.home),
      label: 'Home',
    ),
    NavigationDestination(
      icon: Icon(Icons.assignment_outlined),
      selectedIcon: Icon(Icons.assignment),
      label: 'Chores',
    ),
    NavigationDestination(
      icon: Icon(Icons.child_care_outlined),
      selectedIcon: Icon(Icons.child_care),
      label: 'Kids',
    ),
    NavigationDestination(
      icon: Icon(Icons.card_giftcard_outlined),
      selectedIcon: Icon(Icons.card_giftcard),
      label: 'Rewards',
    ),
    NavigationDestination(
      icon: Icon(Icons.settings_outlined),
      selectedIcon: Icon(Icons.settings),
      label: 'Settings',
    ),
  ];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.read<AppProvider>().refreshRecurringChores();
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed && mounted) {
      final provider = context.read<AppProvider>();
      provider.refreshRecurringChores();
      provider.pullFamilyUpdates();
    }
  }

  @override
  Widget build(BuildContext context) {
    final parentColor = context.watch<AppProvider>().settings.parentColor;
    return Theme(
      data: Theme.of(context).copyWith(
        colorScheme: Theme.of(context).colorScheme.copyWith(primary: parentColor),
        navigationBarTheme: Theme.of(context).navigationBarTheme.copyWith(
          indicatorColor: parentColor.withValues(alpha: 0.18),
        ),
      ),
      child: Scaffold(
      body: _screens[_selectedIndex],
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        onDestinationSelected: (index) => setState(() => _selectedIndex = index),
        destinations: _destinations,
        height: 80,
        indicatorColor: parentColor.withValues(alpha: 0.18),
        indicatorShape: const StadiumBorder(),
        labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
        animationDuration: AppTokens.motionMedium,
      ),
    ),
    );
  }
}