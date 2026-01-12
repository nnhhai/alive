import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:safety_checkin/core/constants/app_strings.dart';
import 'package:safety_checkin/models/checkin_record.dart';
import 'package:safety_checkin/services/firestore_service.dart';

part 'checkin_history_screen.g.dart';

class CheckinHistoryScreen extends ConsumerWidget {
  const CheckinHistoryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final historyAsync = ref.watch(checkinHistoryProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text(AppStrings.checkinHistory),
      ),
      body: historyAsync.when(
        data: (history) {
          if (history.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.history, size: 64, color: Colors.grey),
                  const SizedBox(height: 16),
                  Text(
                    'Chưa có lịch sử check-in',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                ],
              ),
            );
          }

          final dateFormat = DateFormat('dd/MM/yyyy HH:mm');
          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: history.length,
            itemBuilder: (context, index) {
              final checkin = history[index];
              return Card(
                margin: const EdgeInsets.only(bottom: 12),
                child: ListTile(
                  leading: const CircleAvatar(
                    backgroundColor: Color(0xFF4CAF50),
                    child: Icon(Icons.check, color: Colors.white),
                  ),
                  title: Text(
                    dateFormat.format(checkin.checkinTime),
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                  subtitle: checkin.address != null
                      ? Text(checkin.address!)
                      : null,
                  trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                ),
              );
            },
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stack) => Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.error_outline, size: 64, color: Colors.red),
              const SizedBox(height: 16),
              Text('Lỗi: $error'),
            ],
          ),
        ),
      ),
    );
  }
}

/// Provider để lấy lịch sử check-in
@riverpod
Future<List<CheckinRecord>> checkinHistory(CheckinHistoryRef ref) async {
  final firestoreService = ref.read(firestoreServiceProvider);
  return firestoreService.getCheckinHistory();
}
