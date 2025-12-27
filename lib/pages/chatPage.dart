import 'package:chatfirebase/components/chatBubble.dart';
import 'package:chatfirebase/components/myTextField.dart';
import 'package:chatfirebase/services/auth/authService.dart';
import 'package:chatfirebase/services/auth/chat/chat_services.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class ChatPage extends StatefulWidget {
  final String receiverEmail;
  final String receiverID;
  ChatPage({Key? key, required this.receiverEmail, required this.receiverID})
    : super(key: key);

  @override
  State<ChatPage> createState() => _ChatPageState();
}

class _ChatPageState extends State<ChatPage> {
  final TextEditingController _messageController = TextEditingController();
  final ChatServices _chatServices = ChatServices();
  final Authservice _authService = Authservice();

  FocusNode myFocusNode = FocusNode();

  @override
  void initState() {
    super.initState();

    // add listener to focus node
    myFocusNode.addListener(() {
      if (myFocusNode.hasFocus) {
        Future.delayed(const Duration(milliseconds: 500), () => scrollDown());
      }
    });

    // wait a bit for listview to be built, then scroll to bottom
    Future.delayed(const Duration(milliseconds: 500), () => scrollDown());

    // mark messages as read
    _markMessageAsRead();
  }

  void _markMessageAsRead() {
    // only mark if we are in the chat with this user
    _chatServices.markMessagesAsRead(
      widget.receiverID,
      _authService.getCurrentUser()!.uid,
    );
  }

  @override
  void dispose() {
    myFocusNode.dispose();
    _messageController.dispose();
    super.dispose();
  }

  final ScrollController _scrollController = ScrollController();

  void scrollDown() {
    _scrollController.animateTo(
      _scrollController.position.maxScrollExtent,
      duration: const Duration(seconds: 1),
      curve: Curves.fastOutSlowIn,
    );
  }

  void sendMessage() async {
    if (_messageController.text.isNotEmpty) {
      await _chatServices.sendMessage(
        widget.receiverID,
        _messageController.text,
      );
      _messageController.clear();
      scrollDown();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.receiverEmail)),
      body: Column(
        children: [
          //messages
          Expanded(child: _buildMessageList()),

          //user input
          _buildUserInput(),
        ],
      ),
    );
  }

  //build message list
  Widget _buildMessageList() {
    String senderID = _authService.getCurrentUser()!.uid;
    return StreamBuilder(
      stream: _chatServices.getMessages(widget.receiverID, senderID),
      builder: (context, snapshot) {
        //errors
        if (snapshot.hasError) {
          return const Text('Error');
        }

        //loading
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Text('Loading...');
        }

        //return listview
        return ListView(
          controller: _scrollController,
          children: snapshot.data!.docs
              .map((doc) => _buildMessageItem(doc, senderID))
              .toList(),
        );
      },
    );
  }

  //build message item
  Widget _buildMessageItem(DocumentSnapshot doc, String currentUserId) {
    Map<String, dynamic> data = doc.data() as Map<String, dynamic>;

    // align message to the right if sender is the current user, otherwise left
    bool isCurrentUser = data['senderId'] == currentUserId;
    var alignment = isCurrentUser
        ? Alignment.centerRight
        : Alignment.centerLeft;

    // if message is not read and it's for the current user, mark it as read?
    // Actually, `markMessagesAsRead` is better called on page load or focus.
    // We already do that in initState. But real-time?
    // If a new message comes in while I'm looking, I should mark it read.
    if (!isCurrentUser && !data['isRead']) {
      // This is a bit aggressive to put in build, but ensures real-time updates.
      // Better to avoid side-effects in build.
      // However, for simplicity in this stack, it's often done.
      // Let's rely on the user tapping the field or the initial load for now,
      // OR add a PostFrameCallback.
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _markMessageAsRead();
      });
    }

    return Container(
      alignment: alignment,
      child: Column(
        crossAxisAlignment: isCurrentUser
            ? CrossAxisAlignment.end
            : CrossAxisAlignment.start,
        children: [
          ChatBubble(message: data['content'], isCurrentUser: isCurrentUser),
        ],
      ),
    );
  }

  //build input
  Widget _buildUserInput() {
    return Padding(
      padding: const EdgeInsets.only(bottom: 25.0),
      child: Row(
        children: [
          //textfield
          Expanded(
            child: MyTextField(
              controller: _messageController,
              hintText: "Type a message",
              obscureText: false,
              focusNode: myFocusNode,
            ),
          ),

          //send button
          IconButton(
            onPressed: sendMessage,
            icon: const Icon(Icons.arrow_upward),
          ),
        ],
      ),
    );
  }
}
