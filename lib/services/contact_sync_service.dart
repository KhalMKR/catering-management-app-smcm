import 'package:contacts_service/contacts_service.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:logger/logger.dart';
import '../models/client_model.dart';

class ContactSyncService {
  final logger = Logger(
    printer: PrettyPrinter(methodCount: 0, colors: true, printEmojis: true),
  );

  /// Request permission to access contacts
  Future<bool> requestContactPermission() async {
    try {
      final status = await Permission.contacts.request();
      logger.i('Contact permission status: $status');
      return status.isGranted;
    } catch (e) {
      logger.e('Error requesting contact permission: $e');
      return false;
    }
  }

  /// Check if contact permission is granted
  Future<bool> hasContactPermission() async {
    try {
      final status = await Permission.contacts.status;
      return status.isGranted;
    } catch (e) {
      logger.e('Error checking contact permission: $e');
      return false;
    }
  }

  /// Sync a single client to device contacts
  Future<bool> syncClientToContacts(Client client) async {
    try {
      final hasPermission = await hasContactPermission();
      if (!hasPermission) {
        final granted = await requestContactPermission();
        if (!granted) {
          logger.w('Contact permission not granted');
          return false;
        }
      }

      final contact = Contact(
        displayName: client.name,
        phones: [Item(label: 'mobile', value: client.phoneNo)],
        emails: client.email != null
            ? [Item(label: 'work', value: client.email)]
            : null,
      );

      await ContactsService.addContact(contact);
      logger.i('Synced client ${client.name} to contacts');
      return true;
    } catch (e) {
      logger.e('Error syncing client to contacts: $e');
      return false;
    }
  }

  /// Sync multiple clients to device contacts
  Future<Map<String, bool>> syncClientsToContacts(List<Client> clients) async {
    try {
      final hasPermission = await hasContactPermission();
      if (!hasPermission) {
        final granted = await requestContactPermission();
        if (!granted) {
          logger.w('Contact permission not granted');
          return {};
        }
      }

      final results = <String, bool>{};

      for (final client in clients) {
        try {
          final contact = Contact(
            displayName: client.name,
            phones: [Item(label: 'mobile', value: client.phoneNo)],
            emails: client.email != null
                ? [Item(label: 'work', value: client.email)]
                : null,
          );

          await ContactsService.addContact(contact);
          results[client.id] = true;
          logger.i('Synced client ${client.name} to contacts');
        } catch (e) {
          results[client.id] = false;
          logger.e('Error syncing client ${client.name}: $e');
        }
      }

      return results;
    } catch (e) {
      logger.e('Error syncing clients to contacts: $e');
      return {};
    }
  }

  /// Delete a synced contact from device
  Future<bool> deleteContactFromDevice(String contactName) async {
    try {
      final hasPermission = await hasContactPermission();
      if (!hasPermission) return false;

      // Fetch contact by name
      final Iterable<Contact> contacts = await ContactsService.getContacts(
        query: contactName,
      );

      if (contacts.isNotEmpty) {
        await ContactsService.deleteContact(contacts.first);
        logger.i('Deleted contact $contactName from device');
        return true;
      }

      return false;
    } catch (e) {
      logger.e('Error deleting contact: $e');
      return false;
    }
  }
}
