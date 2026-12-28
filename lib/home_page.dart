import 'package:flutter/material.dart';
import 'package:week13/firebase_service.dart';
import 'package:week13/user_model.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _MyWidgetState();
}

class _MyWidgetState extends State<HomePage> {
  final FirebaseService _firebaseService = FirebaseService();
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _descriptionController = TextEditingController();

  Future<void> _deleteUser(String id) async {
    try {
      await _firebaseService.deleteUser(id);
      if (mounted) _showMessage('Data berhasil dihapus.');
    } catch (error) {
      if (mounted) _showMessage('Gagal menghapus data: $error');
    }
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: StreamBuilder(
        stream: _firebaseService.getUsers(),
        builder: (context, asyncSnapshot) {
          if (asyncSnapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (asyncSnapshot.hasError) {
            return const Center(child: Text("Terjadi Kesalahan"));
          }

          final docs = asyncSnapshot.data?.docs ?? [];

          List<UserModel> listUser = docs.map((e) {
            final data = e.data() as Map<String, dynamic>;
            return UserModel.fromJson({...data, 'id': e.id});
          }).toList();

          if (listUser.isEmpty) {
            return const Center(child: Text("Belum Ada Data"));
          }

          return ListView.builder(
            itemCount: listUser.length,
            itemBuilder: (context, index) {
              UserModel userModel = listUser[index];
              return ListTile(
                title: Text(userModel.title ?? ""),
                subtitle: Text(userModel.description ?? ""),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      onPressed: () => _openFormModal(data: userModel),
                      icon: const Icon(Icons.edit),
                    ),
                    IconButton(
                      onPressed: () => _openDeleteDialog(userId: userModel.id),
                      icon: const Icon(Icons.delete),
                    ),
                  ],
                ),
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _openFormModal,
        child: const Icon(Icons.add),
      ),
    );
  }

  void _openFormModal({UserModel? data}) {
    if (data != null) {
      _titleController.text = data.title ?? "";
      _descriptionController.text = data.description ?? "";
    } else {
      _titleController.clear();
      _descriptionController.clear();
    }

    showModalBottomSheet(
      context: context,
      builder: (sheetContext) => Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: _titleController,
              decoration: const InputDecoration(labelText: "Title"),
            ),
            TextField(
              controller: _descriptionController,
              decoration: const InputDecoration(labelText: "Description"),
            ),
            const SizedBox(height: 12),
            ElevatedButton(
              onPressed: () async {
                try {
                  if (data != null) {
                    data.title = _titleController.text.trim();
                    data.description = _descriptionController.text.trim();
                    await _firebaseService.updateUser(data);
                  } else {
                    await _firebaseService.createUser(
                      title: _titleController.text.trim(),
                      description: _descriptionController.text.trim(),
                    );
                  }
                  if (!sheetContext.mounted) return;
                  Navigator.of(sheetContext).pop();
                  if (mounted) {
                    _showMessage(
                      data == null
                          ? 'Data berhasil ditambahkan.'
                          : 'Data berhasil diperbarui.',
                    );
                  }
                } catch (error) {
                  if (mounted) _showMessage('Gagal menyimpan data: $error');
                }
              },
              child: const Text("Simpan"),
            ),
          ],
        ),
      ),
    );
  }

  void _openDeleteDialog({String? userId}) {
    showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text("Hapus data?"),
          content: const Text("Data ini akan dihapus. Lanjutkan?"),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: const Text("Batal"),
            ),
            TextButton(
              onPressed: () {
                Navigator.of(dialogContext).pop();
                if (userId != null) {
                  _deleteUser(userId);
                }
              },
              child: const Text("Hapus"),
            ),
          ],
        );
      },
    );
  }
}
