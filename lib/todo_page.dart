
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

const Color pink = Color(0xFFD978A1);
const Color backgroundPink = Color(0xFFFFF8FB);
const Color darkText = Color(0xFF39313A);
const Color mutedText = Color(0xFF999099);

class TodoPage extends StatefulWidget {
  const TodoPage({super.key});

  @override
  State<TodoPage> createState() => _TodoPageState();
}

class _TodoPageState extends State<TodoPage> {
  final TextEditingController todoController = TextEditingController();

  CollectionReference<Map<String, dynamic>> get todoCollection {
    final uid = FirebaseAuth.instance.currentUser!.uid;

    return FirebaseFirestore.instance
        .collection('users')
        .doc(uid)
        .collection('todos');
  }

  Future<void> addTodo() async {
    final title = todoController.text.trim();

    if (title.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Masukkan tugas terlebih dahulu!')),
      );
      return;
    }

    try {
      await todoCollection.add({
        'title': title,
        'isCompleted': false,
        'createdAt': FieldValue.serverTimestamp(),
      });

      todoController.clear();

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Tugas berhasil ditambahkan!')),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal menambahkan tugas: $e')),
      );
    }
  }

  Future<void> updateTodo(
    DocumentReference<Map<String, dynamic>> reference,
    bool value,
  ) async {
    try {
      await reference.update({'isCompleted': value});
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal mengubah status: $e')),
      );
    }
  }

  Future<void> deleteTodo(
    DocumentReference<Map<String, dynamic>> reference,
  ) async {
    try {
      await reference.delete();
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal menghapus tugas: $e')),
      );
    }
  }

  Future<void> logout() async {
    await FirebaseAuth.instance.signOut();
  }

  Widget sectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Text(
        title,
        style: const TextStyle(
          fontSize: 17,
          fontWeight: FontWeight.bold,
          color: darkText,
        ),
      ),
    );
  }

  @override
  void dispose() {
    todoController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;

    return Scaffold(
      backgroundColor: backgroundPink,
      appBar: AppBar(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.white,
        elevation: 0,
        titleSpacing: 22,
        title: const Text(
          'My To-Do List',
          style: TextStyle(
            fontSize: 21,
            fontWeight: FontWeight.bold,
            color: darkText,
          ),
        ),
        actions: [
          IconButton(
            onPressed: logout,
            tooltip: 'Logout',
            icon: const Icon(Icons.logout_rounded, color: pink),
          ),
          const SizedBox(width: 12),
        ],
        bottom: const PreferredSize(
          preferredSize: Size.fromHeight(1),
          child: Divider(
            height: 1,
            thickness: 1,
            color: Color(0xFFEEDDE5),
          ),
        ),
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 680),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(22, 25, 22, 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Halo, selamat datang!',
                  style: TextStyle(
                    fontSize: 23,
                    fontWeight: FontWeight.bold,
                    color: darkText,
                  ),
                ),
                const SizedBox(height: 7),
                Text(
                  user?.email ?? '',
                  style: const TextStyle(
                    fontSize: 14,
                    color: mutedText,
                  ),
                ),

                const SizedBox(height: 22),
                const Divider(color: Color(0xFFEEDDE5)),
                const SizedBox(height: 22),

                // CATATAN TUGAS
                sectionHeader('Catatan Tugas'),

                Row(
                  children: [
                    Expanded(
                      child: SizedBox(
                        height: 46,
                        child: TextField(
                          controller: todoController,
                          textInputAction: TextInputAction.done,
                          onSubmitted: (_) => addTodo(),
                          style: const TextStyle(
                            fontSize: 14,
                            color: darkText,
                          ),
                          decoration: InputDecoration(
                            hintText: 'Tambahkan tugas baru...',
                            hintStyle: const TextStyle(
                              fontSize: 14,
                              color: mutedText,
                            ),
                            filled: true,
                            fillColor: Colors.white,
                            isDense: true,
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 13,
                            ),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(11),
                              borderSide: const BorderSide(
                                color: Color(0xFFEBDCE3),
                              ),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(11),
                              borderSide: const BorderSide(
                                color: pink,
                                width: 1.3,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    SizedBox(
                      width: 46,
                      height: 46,
                      child: ElevatedButton(
                        onPressed: addTodo,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: pink,
                          foregroundColor: Colors.white,
                          elevation: 0,
                          padding: EdgeInsets.zero,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(11),
                          ),
                        ),
                        child: const Icon(Icons.add, size: 22),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 25),

                // DAFTAR TUGAS
                sectionHeader('Daftar Tugas'),

                Expanded(
                  child: StreamBuilder<
                      QuerySnapshot<Map<String, dynamic>>>(
                    stream: todoCollection
                        .orderBy('createdAt', descending: true)
                        .snapshots(),
                    builder: (context, snapshot) {
                      if (snapshot.connectionState ==
                          ConnectionState.waiting) {
                        return const Center(
                          child: CircularProgressIndicator(color: pink),
                        );
                      }

                      if (snapshot.hasError) {
                        return const Center(
                          child: Text(
                            'Gagal memuat tugas.\nPeriksa koneksi dan Security Rules.',
                            textAlign: TextAlign.center,
                            style: TextStyle(color: mutedText),
                          ),
                        );
                      }

                      final documents = snapshot.data?.docs ?? [];

                      if (documents.isEmpty) {
                        return const Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.checklist_rounded,
                                size: 55,
                                color: Color(0xFFDDA8BD),
                              ),
                              SizedBox(height: 10),
                              Text(
                                'Belum ada tugas.',
                                style: TextStyle(
                                  fontSize: 14,
                                  color: mutedText,
                                ),
                              ),
                            ],
                          ),
                        );
                      }

                      return ListView.separated(
                        padding: const EdgeInsets.only(bottom: 15),
                        itemCount: documents.length,
                        separatorBuilder: (_, __) =>
                            const SizedBox(height: 9),
                        itemBuilder: (context, index) {
                          final document = documents[index];
                          final data = document.data();

                          final title =
                              data['title'] as String? ?? '';

                          final isCompleted =
                              data['isCompleted'] as bool? ?? false;

                          return Container(
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: const Color(0xFFEBDCE3),
                              ),
                            ),
                            child: CheckboxListTile(
                              dense: true,
                              visualDensity: const VisualDensity(
                                horizontal: -2,
                                vertical: -3,
                              ),
                              value: isCompleted,
                              onChanged: (value) {
                                updateTodo(
                                  document.reference,
                                  value ?? false,
                                );
                              },
                              activeColor: pink,
                              checkColor: Colors.white,
                              controlAffinity:
                                  ListTileControlAffinity.leading,
                              contentPadding:
                                  const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 0,
                              ),
                              minVerticalPadding: 5,
                              title: Text(
                                title,
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                  color: isCompleted
                                      ? mutedText
                                      : darkText,
                                  decoration: isCompleted
                                      ? TextDecoration.lineThrough
                                      : TextDecoration.none,
                                ),
                              ),
                              subtitle: Padding(
                                padding: const EdgeInsets.only(top: 2),
                                child: Text(
                                  isCompleted
                                      ? 'Selesai'
                                      : 'Belum selesai',
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: isCompleted
                                        ? pink
                                        : mutedText,
                                  ),
                                ),
                              ),
                              secondary: IconButton(
                                constraints: const BoxConstraints(
                                  minWidth: 38,
                                  minHeight: 38,
                                ),
                                padding: EdgeInsets.zero,
                                tooltip: 'Hapus tugas',
                                onPressed: () {
                                  deleteTodo(document.reference);
                                },
                                icon: const Icon(
                                  Icons.delete_outline_rounded,
                                  color: Colors.redAccent,
                                  size: 21,
                                ),
                              ),
                            ),
                          );
                        },
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}