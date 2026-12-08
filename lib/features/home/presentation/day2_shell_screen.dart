import 'package:campus_flow/core/constants/app_constants.dart';
import 'package:campus_flow/core/theme/app_colors.dart';
import 'package:campus_flow/core/widgets/widgets.dart';
import 'package:campus_flow/providers/navigation_provider.dart';
import 'package:campus_flow/providers/theme_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Day 2 architecture and design system shell verifying Riverpod, Material 3,
/// reusable components, and responsive navigation across breakpoints.
class Day2ShellScreen extends ConsumerWidget {
  const Day2ShellScreen({super.key});

  static const List<AppNavDestination> _destinations = [
    AppNavDestination(
      label: 'Architecture',
      icon: Icons.layers_outlined,
      selectedIcon: Icons.layers_rounded,
    ),
    AppNavDestination(
      label: 'Components',
      icon: Icons.widgets_outlined,
      selectedIcon: Icons.widgets_rounded,
    ),
    AppNavDestination(
      label: 'Theme',
      icon: Icons.palette_outlined,
      selectedIcon: Icons.palette_rounded,
    ),
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selectedIndex = ref.watch(navigationIndexProvider);
    final themeMode = ref.watch(themeModeProvider);
    final brightness = Theme.of(context).brightness;

    final pages = [
      const _ArchitectureOverviewTab(),
      const _DesignSystemShowcaseTab(),
      _ThemeAndResponsiveTab(themeMode: themeMode),
    ];

    return AppNavigationShell(
      title: AppConstants.appName,
      destinations: _destinations,
      selectedIndex: selectedIndex.clamp(0, pages.length - 1),
      onDestinationSelected: (index) =>
          ref.read(navigationIndexProvider.notifier).setIndex(index),
      actions: [
        IconButton(
          tooltip: brightness == Brightness.dark
              ? 'Switch to light theme'
              : 'Switch to dark theme',
          icon: Icon(
            brightness == Brightness.dark
                ? Icons.light_mode_outlined
                : Icons.dark_mode_outlined,
          ),
          onPressed: () =>
              ref.read(themeModeProvider.notifier).toggleLightDark(brightness),
        ),
      ],
      body: pages[selectedIndex.clamp(0, pages.length - 1)],
    );
  }
}

class _ArchitectureOverviewTab extends StatelessWidget {
  const _ArchitectureOverviewTab();

  @override
  Widget build(BuildContext context) {
    final screenSize = context.screenSize;
    final width = MediaQuery.sizeOf(context).width.round();

    final summaryCards = [
      AppCard(
        title: 'State Management',
        subtitle: 'Riverpod 3.x (ProviderScope + NotifierProvider)',
        trailing: const Icon(Icons.memory_rounded),
        child: const Text(
          'Theme mode and navigation shell state are managed reactively via Riverpod providers.',
        ),
      ),
      AppCard(
        title: 'Responsive Breakpoint',
        subtitle: '${screenSize.name.toUpperCase()} ($width px)',
        trailing: const Icon(Icons.devices_rounded),
        child: const Text(
          'Adapts automatically between bottom NavigationBar (<600px), collapsed NavigationRail (600–959px), and extended NavigationRail (>=960px).',
        ),
      ),
      AppCard(
        title: 'Modular Structure',
        subtitle: 'core/ • providers/ • models/ • services/ • features/',
        trailing: const Icon(Icons.folder_copy_outlined),
        child: const Text(
          'Feature modules for authentication, complaints, roles, notifications, and analytics are separated cleanly from shared UI and theme code.',
        ),
      ),
    ];

    return ListView(
      padding: const EdgeInsets.all(AppSpacing.md),
      children: [
        const AppInfoBanner(
          title: 'CampusFlow Operations Platform',
          message: AppConstants.nonEmergencyNotice,
          type: AppBannerType.info,
        ),
        const SizedBox(height: AppSpacing.md),
        ResponsiveLayout(
          compact: (_) => Column(
            children: [
              for (final card in summaryCards) ...[
                card,
                const SizedBox(height: AppSpacing.sm),
              ],
            ],
          ),
          medium: (_) => _ResponsiveCardGrid(columns: 2, cards: summaryCards),
          expanded: (_) => _ResponsiveCardGrid(columns: 3, cards: summaryCards),
        ),
      ],
    );
  }
}

class _ResponsiveCardGrid extends StatelessWidget {
  const _ResponsiveCardGrid({required this.columns, required this.cards});

  final int columns;
  final List<Widget> cards;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        const spacing = AppSpacing.sm;
        final itemWidth =
            (constraints.maxWidth - spacing * (columns - 1)) / columns;
        return Wrap(
          spacing: spacing,
          runSpacing: spacing,
          children: [
            for (final card in cards) SizedBox(width: itemWidth, child: card),
          ],
        );
      },
    );
  }
}

class _DesignSystemShowcaseTab extends StatefulWidget {
  const _DesignSystemShowcaseTab();

  @override
  State<_DesignSystemShowcaseTab> createState() =>
      _DesignSystemShowcaseTabState();
}

class _DesignSystemShowcaseTabState extends State<_DesignSystemShowcaseTab> {
  final _formKey = GlobalKey<FormState>();
  final _sampleController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _isSubmitting = false;
  bool _showLoaderPreview = false;

  @override
  void dispose() {
    _sampleController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _validateForm() {
    if (_formKey.currentState?.validate() ?? false) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Form validation passed cleanly.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(AppSpacing.md),
      children: [
        AppCard(
          title: 'Reusable Buttons',
          subtitle: 'Primary, secondary, outlined, text, and loading state',
          child: Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.sm,
            children: [
              AppButton(
                label: 'Primary',
                icon: Icons.check_rounded,
                onPressed: _validateForm,
              ),
              AppButton(
                label: 'Secondary',
                variant: AppButtonVariant.secondary,
                onPressed: () => setState(() => _isSubmitting = !_isSubmitting),
              ),
              AppButton(
                label: 'Outlined',
                variant: AppButtonVariant.outlined,
                onPressed: () => _sampleController.clear(),
              ),
              AppButton(
                label: _isSubmitting ? 'Stop Loader' : 'Test Loader',
                variant: AppButtonVariant.primary,
                isLoading: _isSubmitting,
                onPressed: () => setState(() => _isSubmitting = true),
              ),
              if (_isSubmitting)
                AppButton(
                  label: 'Reset Loader',
                  variant: AppButtonVariant.text,
                  onPressed: () => setState(() => _isSubmitting = false),
                ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        AppCard(
          title: 'Reusable Form Fields',
          subtitle: 'Validation and password visibility toggle',
          child: Form(
            key: _formKey,
            child: Column(
              children: [
                AppTextField(
                  controller: _sampleController,
                  label: 'Campus Email',
                  hintText: 'student@college.edu',
                  prefixIcon: Icons.email_outlined,
                  keyboardType: TextInputType.emailAddress,
                  validator: (value) {
                    if (value == null || !value.contains('@')) {
                      return 'Enter a valid email address';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: AppSpacing.sm),
                AppTextField(
                  controller: _passwordController,
                  label: 'Password',
                  hintText: 'Minimum 6 characters',
                  prefixIcon: Icons.lock_outline_rounded,
                  obscureText: true,
                  enablePasswordToggle: true,
                  validator: (value) {
                    if (value == null || value.length < 6) {
                      return 'Password must be at least 6 characters';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: AppSpacing.md),
                AppButton(
                  label: 'Validate Sample Fields',
                  fullWidth: true,
                  onPressed: _validateForm,
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        AppCard(
          title: 'Feedback States & Priority Colors',
          subtitle: 'Banners, loader, empty state, and error state',
          child: Column(
            children: [
              const AppInfoBanner(
                message: 'Sample success banner for completed actions.',
                type: AppBannerType.success,
              ),
              const SizedBox(height: AppSpacing.xs),
              const AppInfoBanner(
                message: 'Sample warning banner for delayed tasks.',
                type: AppBannerType.warning,
              ),
              const SizedBox(height: AppSpacing.sm),
              const Wrap(
                spacing: AppSpacing.xs,
                children: [
                  Chip(
                    label: Text('HIGH'),
                    side: BorderSide(color: AppColors.highPriority),
                  ),
                  Chip(
                    label: Text('MEDIUM'),
                    side: BorderSide(color: AppColors.mediumPriority),
                  ),
                  Chip(
                    label: Text('LOW'),
                    side: BorderSide(color: AppColors.lowPriority),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.sm),
              SwitchListTile.adaptive(
                contentPadding: EdgeInsets.zero,
                title: const Text('Preview Loading Indicator'),
                value: _showLoaderPreview,
                onChanged: (value) =>
                    setState(() => _showLoaderPreview = value),
              ),
              if (_showLoaderPreview)
                const AppLoader(message: 'Loading indicator preview'),
              const AppEmptyState(
                title: 'No items yet',
                message:
                    'Reusable empty state ready for complaints and notifications lists.',
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _ThemeAndResponsiveTab extends ConsumerWidget {
  const _ThemeAndResponsiveTab({required this.themeMode});

  final ThemeMode themeMode;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return ListView(
      padding: const EdgeInsets.all(AppSpacing.md),
      children: [
        AppCard(
          title: 'Material 3 Theme Mode',
          subtitle: 'Controlled globally with Riverpod themeModeProvider',
          child: SegmentedButton<ThemeMode>(
            segments: const [
              ButtonSegment(
                value: ThemeMode.system,
                label: Text('System'),
                icon: Icon(Icons.settings_suggest_outlined),
              ),
              ButtonSegment(
                value: ThemeMode.light,
                label: Text('Light'),
                icon: Icon(Icons.light_mode_outlined),
              ),
              ButtonSegment(
                value: ThemeMode.dark,
                label: Text('Dark'),
                icon: Icon(Icons.dark_mode_outlined),
              ),
            ],
            selected: {themeMode},
            onSelectionChanged: (selection) => ref
                .read(themeModeProvider.notifier)
                .setThemeMode(selection.first),
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        AppCard(
          title: 'Error State Preview',
          subtitle: 'Reusable error display with retry callback',
          child: AppErrorState(
            message: 'Example network timeout fallback state.',
            onRetry: () => ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Retry callback triggered.')),
            ),
          ),
        ),
      ],
    );
  }
}
