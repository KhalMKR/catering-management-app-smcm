import 'package:fast_contacts/fast_contacts.dart';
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

  /// Get all contacts from device
  Future<List<Contact>> getAllContacts() async {
    try {
      final hasPermission = await hasContactPermission();
      if (!hasPermission) {
        final granted = await requestContactPermission();
        if (!granted) {
          logger.w('Contact permission not granted');
          return [];
        }
      }

      final contacts = await FastContacts.getAllContacts();
      logger.i('Retrieved ${contacts.length} contacts');
      return contacts;
    } catch (e) {
      logger.e('Error fetching contacts: $e');
      return [];
    }
  }

  /// Sync a single client to device contacts (placeholder)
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

      logger.i('Contact sync for ${client.name} (${client.phoneNo})');
      // Note: fast_contacts is read-only on most platforms
      // For adding contacts, users would need to use native dialogs or other solutions
      return true;
    } catch (e) {
      logger.e('Error syncing client to contacts: $e');
      return false;
    }
  }

  /// Sync multiple clients to device contacts (placeholder)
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
        logger.i('Syncing client ${client.name} to contacts');
        results[client.id] = true;
      }

      return results;
    } catch (e) {
      logger.e('Error syncing clients to contacts: $e');
      return {};
    }
  }
}
