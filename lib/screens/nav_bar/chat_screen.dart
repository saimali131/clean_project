import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class ChatScreen extends StatefulWidget {
  const ChatScreen({super.key});

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  List<Map<String, dynamic>> allUsers = [];
  bool isLoading = true;

  String currentUid = FirebaseAuth.instance.currentUser!.uid;

  @override
  void initState() {
    super.initState();
    getAllUsers();
  }

  // ── Firebase se Sare Users Fetch Karo ─────────────────────
  Future<void> getAllUsers() async {
    try {
      QuerySnapshot snapshot = await FirebaseFirestore.instance
          .collection('users')
          .get();

      setState(() {
        // Apne aap ko list mein se hata do
        allUsers = snapshot.docs
            .where((doc) => doc.id != currentUid)
            .map((doc) => doc.data() as Map<String, dynamic>)
            .toList();

        isLoading = false;
      });
    } catch (e) {
      setState(() => isLoading = false);
      print('Error: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F6FA),
      appBar: AppBar(
        title: const Text('Users'),
        backgroundColor: const Color(0xFF6C63FF),
        foregroundColor: Colors.white,
      ),

      // ── Body ──────────────────────────────────────────────
      body: isLoading
          // Loading
          ? const Center(child: CircularProgressIndicator())
          // Koi user nahi
          : allUsers.isEmpty
          ? const Center(
              child: Text(
                'Koi user nahi mila',
                style: TextStyle(color: Colors.grey, fontSize: 16),
              ),
            )
          // Users ki List
          : ListView.builder(
              itemCount: allUsers.length,
              itemBuilder: (context, index) {
                String name = allUsers[index]['name'] ?? 'No Name';
                String email = allUsers[index]['email'] ?? 'No Email';

                return ListTile(
                  // ── Leading: Avatar ─────────────────
                  leading: CircleAvatar(
                    backgroundColor: const Color(0xFF6C63FF),
                    child: Text(
                      name[0].toUpperCase(), // pehla letter
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),

                  // ── Name ────────────────────────────
                  title: Text(
                    name,
                    style: const TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 15,
                    ),
                  ),

                  // ── Email ───────────────────────────
                  subtitle: Text(
                    email,
                    style: const TextStyle(color: Colors.grey, fontSize: 13),
                  ),

                  // ── Trailing: Plus Icon ──────────────
                  trailing: IconButton(
                    icon: const Icon(
                      Icons.add_circle_outline,
                      color: Color(0xFF6C63FF),
                      size: 28,
                    ),
                    onPressed: () {
                      // TODO: is user se chat shuru karo
                      print('Chat with $name');
                    },
                  ),
                );
              },
            ),
    );
  }
}
