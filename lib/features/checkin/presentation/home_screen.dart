import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:safety_checkin/core/constants/app_constants.dart';
import 'package:safety_checkin/core/constants/app_strings.dart';
import 'package:safety_checkin/core/di/firebase_providers.dart';
import 'package:safety_checkin/features/checkin/presentation/checkin_controller.dart';
import 'package:safety_checkin/models/checkin_record.dart';
import 'package:safety_checkin/services/firestore_service.dart';

part 'home_screen.g.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final lastCheckinAsync = ref.watch(lastCheckinProvider);
    final checkinController = ref.read(checkinControllerProvider.notifier);

    return Scaffold(
      appBar: AppBar(
        title: const Text(AppStrings.appName),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings),
            onPressed: () => context.push('/settings'),
          ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Last check-in card
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        AppStrings.lastCheckin,
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      const SizedBox(height: 12),
                      lastCheckinAsync.when(
                        data: (checkin) {
                          if (checkin == null) {
                            return Text(
                              AppStrings.neverCheckedIn,
                              style: Theme.of(context).textTheme.headlineMedium,
                            );
                          }
                          final dateFormat = DateFormat('dd/MM/yyyy HH:mm');
                          return Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                dateFormat.format(checkin.checkinTime),
                                style: Theme.of(context)
                                    .textTheme
                                    .headlineMedium
                                    ?.copyWith(
                                      color: const Color(0xFF4CAF50),
                                      fontWeight: FontWeight.bold,
                                    ),
                              ),
                              if (checkin.address != null) ...[
                                const SizedBox(height: 8),
                                Text(
                                  checkin.address!,
                                  style: Theme.of(context).textTheme.bodyMedium,
                                ),
                              ],
                            ],
                          );
                        },
                        loading: () => const CircularProgressIndicator(),
                        error: (error, stack) => Text(
                          'Lỗi: $error',
                          style: const TextStyle(color: Colors.red),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 32),

              // Check-in button
              ElevatedButton.icon(
                onPressed: () async {
                  final success = await checkinController.performCheckin();
                  if (context.mounted) {
                    if (success) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text(AppStrings.checkinSuccess),
                          backgroundColor: Colors.green,
                        ),
                      );
                    } else {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Check-in thất bại. Vui lòng thử lại.'),
                          backgroundColor: Colors.red,
                        ),
                      );
                    }
                  }
                },
                icon: const Icon(Icons.check_circle, size: 32),
                label: Text(
                  AppStrings.checkinNow,
                  style: const TextStyle(fontSize: 20),
                ),
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 24),
                  backgroundColor: const Color(0xFF4CAF50),
                  foregroundColor: Colors.white,
                ),
              ),
              const SizedBox(height: 24),

              // Quick actions
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () => context.push('/contacts'),
                      icon: const Icon(Icons.contacts),
                      label: const Text('Người thân'),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () => context.push('/checkin-history'),
                      icon: const Icon(Icons.history),
                      label: const Text('Lịch sử'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: 0,
        onDestinationSelected: (index) {
          switch (index) {
            case 0:
              context.go('/home');
              break;
            case 1:
              context.go('/contacts');
              break;
            case 2:
              context.go('/profile');
              break;
          }
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home),
            label: 'Trang chủ',
          ),
          NavigationDestination(
            icon: Icon(Icons.contacts_outlined),
            selectedIcon: Icon(Icons.contacts),
            label: 'Người thân',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline),
            selectedIcon: Icon(Icons.person),
            label: 'Hồ sơ',
          ),
        ],
      ),
    );
  }
}

/// Provider để watch last check-in
@riverpod
Stream<CheckinRecord?> lastCheckin(LastCheckinRef ref) {
  final firestoreService = ref.watch(firestoreServiceProvider);
  return firestoreService.watchLastCheckin();
}
