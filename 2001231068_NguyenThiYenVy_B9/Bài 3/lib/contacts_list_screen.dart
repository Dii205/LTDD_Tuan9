import 'package:flutter/material.dart';
import 'db_helper.dart';
import 'add_contact_screen.dart';

class ContactsListScreen extends StatefulWidget {
  const ContactsListScreen({super.key});

  @override
  State<ContactsListScreen> createState() => _ContactsListScreenState();
}

class _ContactsListScreenState extends State<ContactsListScreen> {
  List<Map<String, dynamic>> _contacts = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadContacts();
  }

  Future<void> _loadContacts() async {
    setState(() => _isLoading = true);

    final contacts = await DBHelper().getContacts();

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
          : _contacts.isEmpty
          ? const Center(child: Text('Không có danh bạ nào'))
          : ListView.builder(
              itemCount: _contacts.length,
              itemBuilder: (context, index) {
                final c = _contacts[index];

                return ListTile(
                  leading: c['avatar'] != null
                      ? CircleAvatar(backgroundImage: MemoryImage(c['avatar']))
                      : const CircleAvatar(child: Icon(Icons.person)),
                  title: Text(c['name'] ?? 'Không có tên'),
                  subtitle: Text(
                    '${c['phone'] ?? 'Không có số'}\n'
                    '${c['email'] ?? 'Không có email'}',
                  ),
                );
              },
            ),
    );
  }
}
