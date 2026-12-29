
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class NotificationsScreen extends StatelessWidget {
  const NotificationsScreen({super.key});

  static const Color primaryGreen = Color(0xFF2E7D32);
  static const Color backgroundColor = Color(0xFFF8F8F2);

  Future<void> _markAsRead(String notificationId) async {
    await FirebaseFirestore.instance
        .collection('notifications')
        .doc(notificationId)
        .update({
      'isRead': true,
    });
  }

  Future<void> _markAllAsRead(
    List<QueryDocumentSnapshot<Map<String, dynamic>>> notifications,
  ) async {
    final batch = FirebaseFirestore.instance.batch();

    for (final notification in notifications) {
      if (notification.data()['isRead'] != true) {
        batch.update(notification.reference, {
          'isRead': true,
        });
      }
    }

    await batch.commit();
  }

  IconData _getIcon(String type) {
    switch (type) {
      case 'loan_accepted':
        return Icons.check_circle;

      case 'loan_rejected':
        return Icons.cancel;

      case 'loan_returned':
        return Icons.library_add_check;

      default:
        return Icons.notifications;
    }
  }

  Color _getColor(String type) {
    switch (type) {
      case 'loan_accepted':
        return Colors.green;

      case 'loan_rejected':
        return Colors.red;

      case 'loan_returned':
        return Colors.blue;

      default:
        return Colors.orange;
    }
  }

  String _formatDate(dynamic timestamp) {
    if (timestamp is! Timestamp) {
      return 'À l’instant';
    }

    final date = timestamp.toDate();

    final day = date.day.toString().padLeft(2, '0');
    final month = date.month.toString().padLeft(2, '0');
    final year = date.year.toString();

    final hour = date.hour.toString().padLeft(2, '0');
    final minute = date.minute.toString().padLeft(2, '0');

    return '$day/$month/$year à $hour:$minute';
  }

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      return const Scaffold(
        body: Center(
          child: Text('Veuillez vous connecter.'),
        ),
      );
    }

    return Scaffold(
      backgroundColor: backgroundColor,
      appBar: AppBar(
        title: const Text(
          'Mes notifications',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: primaryGreen,
        foregroundColor: Colors.white,
      ),
      body: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
        stream: FirebaseFirestore.instance
            .collection('notifications')
            .where('userId', isEqualTo: user.uid)
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return const Center(
              child: Text('Erreur lors du chargement des notifications.'),
            );
          }

          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(
                color: primaryGreen,
              ),
            );
          }

          final notifications = snapshot.data?.docs ?? [];

          notifications.sort((a, b) {
            final dateA = a.data()['createdAt'];
            final dateB = b.data()['createdAt'];

            if (dateA is! Timestamp) return 1;
            if (dateB is! Timestamp) return -1;

            return dateB.compareTo(dateA);
          });

          final unreadNotifications = notifications
              .where((doc) => doc.data()['isRead'] != true)
              .length;

          if (notifications.isEmpty) {
            return const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.notifications_none,
                    size: 75,
                    color: Colors.grey,
                  ),
                  SizedBox(height: 15),
                  Text(
                    'Aucune notification pour le moment.',
                    style: TextStyle(
                      fontSize: 16,
                      color: Colors.grey,
                    ),
                  ),
                ],
              ),
            );
          }

          return Column(
            children: [
              if (unreadNotifications > 0)
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        '$unreadNotifications notification(s) non lue(s)',
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          color: primaryGreen,
                        ),
                      ),
                      TextButton(
                        onPressed: () async {
                          try {
                            await _markAllAsRead(notifications);
                          } catch (e) {
                            if (!context.mounted) return;

                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text(
                                  'Impossible de modifier les notifications.',
                                ),
                              ),
                            );
                          }
                        },
                        child: const Text('Tout marquer comme lu'),
                      ),
                    ],
                  ),
                ),
              Expanded(
                child: ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: notifications.length,
                  itemBuilder: (context, index) {
                    final doc = notifications[index];
                    final data = doc.data();

                    final type = data['type'] ?? '';
                    final isRead = data['isRead'] == true;

                    return Card(
                      margin: const EdgeInsets.only(bottom: 12),
                      color: isRead
                          ? Colors.white
                          : const Color(0xFFE8F5E9),
                      elevation: 1,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: ListTile(
                        contentPadding: const EdgeInsets.all(14),
                        leading: CircleAvatar(
                          backgroundColor: _getColor(type).withAlpha(25),
                          child: Icon(
                            _getIcon(type),
                            color: _getColor(type),
                          ),
                        ),
                        title: Text(
                          data['title'] ?? 'Notification',
                          style: TextStyle(
                            fontWeight: isRead
                                ? FontWeight.normal
                                : FontWeight.bold,
                          ),
                        ),
                        subtitle: Padding(
                          padding: const EdgeInsets.only(top: 8),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(data['message'] ?? ''),
                              const SizedBox(height: 8),
                              Text(
                                _formatDate(data['createdAt']),
                                style: const TextStyle(
                                  fontSize: 11,
                                  color: Colors.grey,
                                ),
                              ),
                            ],
                          ),
                        ),
                        trailing: isRead
                            ? const Icon(
                                Icons.done_all,
                                color: Colors.grey,
                              )
                            : IconButton(
                                tooltip: 'Marquer comme lu',
                                icon: const Icon(
                                  Icons.mark_email_read,
                                  color: primaryGreen,
                                ),
                                onPressed: () async {
                                  try {
                                    await _markAsRead(doc.id);
                                  } catch (e) {
                                    if (!context.mounted) return;

                                    ScaffoldMessenger.of(context)
                                        .showSnackBar(
                                      const SnackBar(
                                        content: Text(
                                          'Impossible de modifier la notification.',
                                        ),
                                      ),
                                    );
                                  }
                                },
                              ),
                      ),
                    );
                  },
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
