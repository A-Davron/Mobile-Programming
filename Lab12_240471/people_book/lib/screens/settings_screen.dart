import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../cubit/settings_cubit.dart';

/// T13 · dark mode, page size, nationalities and a Reset button.
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  /// randomuser.me nationality codes.
  static const nationalities = [
    'au',
    'br',
    'ch',
    'de',
    'dk',
    'es',
    'fr',
    'gb',
    'in',
    'nl',
    'no',
    'us',
  ];

  static const pageSizes = [10, 20, 50];

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<SettingsCubit>();
    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: BlocBuilder<SettingsCubit, Settings>(
        builder: (context, settings) => ListView(
          children: [
            SwitchListTile(
              title: const Text('Dark mode'),
              subtitle: const Text('Follows the theme of the whole app'),
              value: settings.darkMode,
              onChanged: cubit.setDarkMode,
            ),
            const Divider(height: 1),
            const Padding(
              padding: EdgeInsets.fromLTRB(16, 16, 16, 8),
              child: Text('People per page'),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: SegmentedButton<int>(
                segments: [
                  for (final size in pageSizes)
                    ButtonSegment<int>(value: size, label: Text('$size')),
                ],
                selected: {settings.pageSize},
                onSelectionChanged: (selection) =>
                    cubit.setPageSize(selection.first),
              ),
            ),
            const Divider(height: 1),
            const Padding(
              padding: EdgeInsets.fromLTRB(16, 16, 16, 8),
              child: Text('Nationalities (none selected means all)'),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Wrap(
                spacing: 8,
                children: [
                  for (final code in nationalities)
                    FilterChip(
                      label: Text(code.toUpperCase()),
                      selected: settings.nationalities.contains(code),
                      onSelected: (_) => cubit.toggleNationality(code),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: OutlinedButton.icon(
                onPressed: cubit.reset,
                icon: const Icon(Icons.restart_alt),
                label: const Text('Reset settings'),
              ),
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }
}
