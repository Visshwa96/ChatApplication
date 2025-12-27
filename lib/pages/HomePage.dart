import 'package:chatfirebase/pages/chatPage.dart';
import 'package:flutter/material.dart';
import '../services/auth/chat/chat_services.dart';
import '../services/auth/authService.dart';
import '../components/mydrawer.dart';
import '../components/userTile.dart';

class HomePage extends StatelessWidget {
  HomePage({super.key});
  final ChatServices chatServices = ChatServices();
  final Authservice authService = Authservice();
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Home Page')),
      drawer: MyDrawer(),
      body: _buildUserList(),
    );
  }

  Widget _buildUserList() {
    return StreamBuilder(
      stream: chatServices.getUserStream(),
      builder: (context, snapshot) {
        //error
        if (snapshot.hasError) {
          return const Center(child: Text("Something went wrong"));
        }

        //loading...;
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Text("Loading...");
        }

        //data
        return ListView(
          children: snapshot.data!
              .where(
                (userData) =>
                    userData["email"] != authService.getCurrentUser()!.email,
              )
              .map<Widget>((userData) => _buildUserListItem(userData, context))
              .toList(),
        );
      },
    );
  }

  Widget _buildUserListItem(
    Map<String, dynamic> userData,
    BuildContext context,
  ) {
    return StreamBuilder<int>(
      stream: chatServices.getMessageCount(
        authService.getCurrentUser()!.uid,
        userData['uid'],
      ),
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return const Text("Error");
        }
        int count = snapshot.data ?? 0;
        return UserTile(
          text: userData["email"],
          messageCount: count,
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => ChatPage(
                  receiverEmail: userData['email'],
                  receiverID: userData['uid'],
                ),
              ),
            );
          },
        );
      },
    );
  }
}
