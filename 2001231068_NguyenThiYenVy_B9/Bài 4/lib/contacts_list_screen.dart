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

  String _search = "";

  @override
  void initState() {
    super.initState();
    _loadContacts();
  }

  Future<void> _loadContacts() async {
    final data = await DBHelper().getContacts();

    setState(() {
      _contacts = data;
      _isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    // FILTER SEARCH
    final filtered = _contacts.where((c) {
      final name = (c['name'] ?? '').toString().toLowerCase();
      final phone = (c['phone'] ?? '').toString().toLowerCase();

      return name.contains(_search) || phone.contains(_search);
    }).toList();

    return Scaffold(
      backgroundColor: Colors.white,

      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.grey.shade200,

        title: const Text(
          'My Contacts',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 22,
            color: Colors.black,
          ),
        ),

        centerTitle: true,

        actions: [
          IconButton(
            icon: const Icon(Icons.add, color: Colors.grey),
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
          : Column(
              children: [
                // SEARCH BOX
                Padding(
                  padding: const EdgeInsets.all(12),
                  child: TextField(
                    decoration: InputDecoration(
                      hintText: 'Search contacts...',
                      prefixIcon: const Icon(Icons.search),

                      filled: true,
                      fillColor: Colors.grey.shade100,

                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(30),
                        borderSide: BorderSide.none,
                      ),
                    ),
                    onChanged: (value) {
                      setState(() {
                        _search = value.toLowerCase();
                      });
                    },
                  ),
                ),

                // EMPTY
                if (filtered.isEmpty)
                  const Expanded(
                    child: Center(
                      child: Text(
                        'Không có danh bạ',
                        style: TextStyle(fontSize: 18),
                      ),
                    ),
                  ),

                // LIST
                if (filtered.isNotEmpty)
                  Expanded(
                    child: ListView.builder(
                      itemCount: filtered.length,
                      itemBuilder: (context, index) {
                        final c = filtered[index];

                        return Container(
                          margin: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 6,
                          ),

                          padding: const EdgeInsets.all(10),

                          decoration: BoxDecoration(
                            color: Colors.white,

                            borderRadius: BorderRadius.circular(16),

                            boxShadow: [
                              BoxShadow(
                                color: Colors.grey.withOpacity(0.15),
                                blurRadius: 6,
                                offset: const Offset(0, 3),
                              ),
                            ],
                          ),

                          child: ListTile(
                            contentPadding: EdgeInsets.zero,

                            // AVATAR
                            leading: c['avatar'] != null
                                ? CircleAvatar(
                                    radius: 28,
                                    backgroundImage: MemoryImage(c['avatar']),
                                  )
                                : const CircleAvatar(
                                    radius: 28,
                                    child: Icon(Icons.person, size: 28),
                                  ),

                            // NAME
                            title: Text(
                              c['name'] ?? '',
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),

                            // PHONE + EMAIL
                            subtitle: Padding(
                              padding: const EdgeInsets.only(top: 4),
                              child: Text(
                                '${c['phone'] ?? ''}\n${c['email'] ?? ''}',
                                style: TextStyle(
                                  fontSize: 14,
                                  color: Colors.grey[700],
                                ),
                              ),
                            ),

                            // EDIT
                            onTap: () async {
                              final result = await Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => AddContactScreen(contact: c),
                                ),
                              );

                              if (result == true) {
                                _loadContacts();
                              }
                            },

                            // DELETE
                            trailing: IconButton(
                              icon: const Icon(Icons.delete, color: Colors.red),
                              onPressed: () async {
                                await DBHelper().deleteContact(c['id']);

                                _loadContacts();
                              },
                            ),
                          ),
                        );
                      },
                    ),
                  ),
              ],
            ),
    );
  }
}
