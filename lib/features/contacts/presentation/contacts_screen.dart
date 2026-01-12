import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:safety_checkin/core/constants/app_constants.dart';
import 'package:safety_checkin/core/constants/app_strings.dart';
import 'package:safety_checkin/models/contact_person.dart';
import 'package:safety_checkin/services/firestore_service.dart';

part 'contacts_screen.g.dart';

class ContactsScreen extends ConsumerWidget {
  const ContactsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final contactsAsync = ref.watch(contactsProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text(AppStrings.contacts),
      ),
      body: contactsAsync.when(
        data: (contacts) {
          if (contacts.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.contacts, size: 64, color: Colors.grey),
                  const SizedBox(height: 16),
                  Text(
                    AppStrings.noContacts,
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(height: 24),
                  ElevatedButton.icon(
                    onPressed: () => context.push('/contacts/add'),
                    icon: const Icon(Icons.add),
                    label: const Text(AppStrings.addContact),
                  ),
                ],
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: contacts.length,
            itemBuilder: (context, index) {
              final contact = contacts[index];
              return Card(
                margin: const EdgeInsets.only(bottom: 12),
                child: ListTile(
                  leading: const CircleAvatar(
                    backgroundColor: Color(0xFF4CAF50),
                    child: Icon(Icons.person, color: Colors.white),
                  ),
                  title: Text(
                    contact.name,
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(contact.phoneNumber),
                      if (contact.email != null) Text(contact.email!),
                    ],
                  ),
                  trailing: IconButton(
                    icon: const Icon(Icons.edit),
                    onPressed: () => context.push('/contacts/edit/${contact.id}'),
                  ),
                  onLongPress: () {
                    _showDeleteDialog(context, ref, contact);
                  },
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
      floatingActionButton: contactsAsync.maybeWhen(
        data: (contacts) {
          if (contacts.length >= AppConstants.maxContacts) {
            return null;
          }
          return FloatingActionButton(
            onPressed: () => context.push('/contacts/add'),
            child: const Icon(Icons.add),
          );
        },
        orElse: () => null,
      ),
    );
  }

  void _showDeleteDialog(
    BuildContext context,
    WidgetRef ref,
    ContactPerson contact,
  ) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Xóa người thân'),
        content: Text('Bạn có chắc muốn xóa ${contact.name}?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text(AppStrings.cancel),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(context);
              if (contact.id != null) {
                try {
                  final firestoreService = ref.read(firestoreServiceProvider);
                  await firestoreService.deleteContact(contact.id!);
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Đã xóa người thân'),
                        backgroundColor: Colors.green,
                      ),
                    );
                  }
                } catch (e) {
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('Lỗi: $e'),
                        backgroundColor: Colors.red,
                      ),
                    );
                  }
                }
              }
            },
            child: const Text(AppStrings.delete, style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }
}

/// Provider để watch contacts
@riverpod
Stream<List<ContactPerson>> contacts(ContactsRef ref) {
  final firestoreService = ref.watch(firestoreServiceProvider);
  return firestoreService.watchContacts();
}
