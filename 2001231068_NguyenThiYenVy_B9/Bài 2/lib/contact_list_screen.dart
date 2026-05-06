import 'package:flutter/material.dart';
import 'package:flutter_contacts/flutter_contacts.dart';
import 'add_contact_screen.dart';

class ContactsListScreen extends StatefulWidget {
  const ContactsListScreen({super.key});

  @override
  State<ContactsListScreen> createState() => _ContactsListScreenState();
}

class _ContactsListScreenState extends State<ContactsListScreen> {
  List<Contact> _contacts = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadContacts();
  }

  Future<void> _loadContacts() async {
    setState(() => _isLoading = true);

    if (!await FlutterContacts.requestPermission()) return;

    final contacts = await FlutterContacts.getContacts(
      withProperties: true,
      withPhoto: true,
    );

    setState(() {
      _contacts = contacts;
      _isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Danh bạ'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () async {
              final result = await Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const AddContactScreen()),
              );

              if (result == true) {
                _loadContacts();
              }
            },
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : ListView.builder(
              itemCount: _contacts.length,
              itemBuilder: (context, index) {
                final c = _contacts[index];

                final phone = c.phones.isNotEmpty
                    ? c.phones.first.number
                    : 'Không có số';

                final email = c.emails.isNotEmpty
                    ? c.emails.first.address
                    : 'Không có email';

                return ListTile(
                  leading: c.photo != null
                      ? CircleAvatar(backgroundImage: MemoryImage(c.photo!))
                      : const CircleAvatar(child: Icon(Icons.person)),
                  title: Text(c.displayName),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [Text('SĐT: $phone'), Text('Email: $email')],
                  ),
                );
              },
            ),
    );
  }
}
