import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_markdown/flutter_markdown.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../services/ai_coach_service.dart';
import '../models/user_stats.dart';
import '../models/workout_model.dart';

class ChatMessage {
  final String sender; // 'user' or 'ai'
  final String text;
  final DateTime time;

  ChatMessage({required this.sender, required this.text, required this.time});

  Map<String, dynamic> toJson() => {
        'sender': sender,
        'text': text,
        'time': time.toIso8601String(),
      };

  factory ChatMessage.fromJson(Map<String, dynamic> json) => ChatMessage(
        sender: json['sender'],
        text: json['text'],
        time: DateTime.parse(json['time']),
      );
}

class AIChatScreen extends StatefulWidget {
  final String userName;
  final List<WorkoutModel> todayWorkouts;
  final UserStats stats;

  const AIChatScreen({
    super.key,
    required this.userName,
    required this.todayWorkouts,
    required this.stats,
  });

  @override
  State<AIChatScreen> createState() => _AIChatScreenState();
}

class _AIChatScreenState extends State<AIChatScreen>
    with SingleTickerProviderStateMixin {
  final AICoachService _aiCoach = AICoachService();
  final List<ChatMessage> _messages = [];
  final TextEditingController _controller = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  bool _isThinking = false;
  late AnimationController _dotsController;
  bool _showWelcomeButtons = false;

  @override
  void initState() {
    super.initState();
    _dotsController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    )..repeat();

    _loadMessages();
  }

  @override
  void dispose() {
    _dotsController.dispose();
    _controller.dispose();
    super.dispose();
  }

  Future<void> _loadMessages() async {
    final prefs = await SharedPreferences.getInstance();

    await prefs.remove('chat_messages');
    _messages.clear();

    final welcomeText =
        "Hi ${widget.userName}, I’m Forge 🔥, your virtual personal trainer. "
        "I’m here to help you stay consistent, build strength, and crush your goals.\n\n"
        "Ready to get started with **today’s workout routine**?";
    final welcomeMsg =
        ChatMessage(sender: 'ai', text: welcomeText, time: DateTime.now());

    _messages.add(welcomeMsg);
    _showWelcomeButtons = true;

    await _saveMessages();
    setState(() {});
    _scrollToBottom();
  }

  Future<void> _saveMessages() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(
        'chat_messages', _messages.map((m) => jsonEncode(m.toJson())).toList());
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  Future<void> _sendUserMessage(String text) async {
    if (text.trim().isEmpty) return;

    final msg = ChatMessage(sender: 'user', text: text, time: DateTime.now());
    setState(() {
      _messages.add(msg);
      _isThinking = true;
    });
    _controller.clear();
    _scrollToBottom();
    await _saveMessages();

    await Future.delayed(const Duration(seconds: 1));

    final aiReply = _aiCoach.answerUserQuestion(
      text,
      widget.userName,
      widget.todayWorkouts,
      widget.stats,
    );

    final aiMsg = ChatMessage(sender: 'ai', text: aiReply, time: DateTime.now());
    setState(() {
      _messages.add(aiMsg);
      _isThinking = false;
    });
    _scrollToBottom();
    await _saveMessages();
  }

  Future<void> _sendTip() async {
    setState(() => _isThinking = true);
    _scrollToBottom();

    await Future.delayed(const Duration(seconds: 1));
    final tip = _aiCoach.getPersonalizedTip(
      widget.userName,
      widget.todayWorkouts,
      widget.stats,
    );
    final aiMsg = ChatMessage(sender: 'ai', text: tip, time: DateTime.now());
    setState(() {
      _messages.add(aiMsg);
      _isThinking = false;
    });
    _scrollToBottom();
    await _saveMessages();
  }

  void _handleWelcomeResponse(bool yes) async {
    final userText = yes ? "Yes, let's start!" : "Not right now.";
    final userMsg =
        ChatMessage(sender: 'user', text: userText, time: DateTime.now());

    setState(() {
      _messages.add(userMsg);
      _isThinking = true;
      _showWelcomeButtons = false;
    });
    _scrollToBottom();
    await _saveMessages();

    await Future.delayed(const Duration(seconds: 1));

    final aiText = yes
        ? "Awesome! Here's your first exercise for today..."
        : "No worries! I'll be here whenever you're ready.";

    final aiMsg = ChatMessage(sender: 'ai', text: aiText, time: DateTime.now());
    setState(() {
      _messages.add(aiMsg);
      _isThinking = false;
    });
    _scrollToBottom();
    await _saveMessages();
  }

  Widget _typingIndicator() {
    return Row(
      children: List.generate(3, (index) {
        return FadeTransition(
          opacity: Tween(begin: 0.3, end: 1.0).animate(
            CurvedAnimation(
              parent: _dotsController,
              curve: Interval(
                  0.2 * index, (0.8 + 0.2 * index).clamp(0.0, 1.0),
                  curve: Curves.easeInOut),
            ),
          ),
          child: Container(
            width: 8,
            height: 8,
            margin: const EdgeInsets.symmetric(horizontal: 2),
            decoration: BoxDecoration(
              color: Colors.green[400],
              shape: BoxShape.circle,
            ),
          ),
        );
      }),
    );
  }

  Widget _buildMessageBubble(ChatMessage msg) {
    final isUser = msg.sender == 'user';
    final bgColor = isUser
        ? const Color(0xFF0D47A1)
        : const Color(0xFF1E3D23); // darker green for AI
    final align = isUser ? CrossAxisAlignment.end : CrossAxisAlignment.start;
    final timeString =
        "${msg.time.hour.toString().padLeft(2, '0')}:${msg.time.minute.toString().padLeft(2, '0')}";

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        mainAxisAlignment:
            isUser ? MainAxisAlignment.end : MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (!isUser)
            CircleAvatar(
              radius: 16,
              backgroundColor: Colors.green[400],
              child: const Icon(Icons.smart_toy, size: 16, color: Colors.white),
            ),
          if (!isUser) const SizedBox(width: 8),
          Flexible(
            child: Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: bgColor,
                borderRadius: BorderRadius.only(
                  topLeft: const Radius.circular(16),
                  topRight: const Radius.circular(16),
                  bottomLeft: Radius.circular(isUser ? 16 : 0),
                  bottomRight: Radius.circular(isUser ? 0 : 16),
                ),
                boxShadow: const [
                  BoxShadow(
                    color: Colors.black26,
                    blurRadius: 2,
                    offset: Offset(0, 1),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  MarkdownBody(
                    data: msg.text,
                    styleSheet: MarkdownStyleSheet(
                      p: const TextStyle(color: Colors.white),
                      strong: const TextStyle(
                          color: Colors.white, fontWeight: FontWeight.bold),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    timeString,
                    style: const TextStyle(fontSize: 10, color: Colors.grey),
                  ),
                ],
              ),
            ),
          ),
          if (isUser) const SizedBox(width: 8),
          if (isUser)
            CircleAvatar(
              radius: 16,
              backgroundColor: Colors.blue[400],
              child: const Icon(Icons.person, size: 16, color: Colors.white),
            ),
        ],
      ),
    );
  }

  Widget _welcomeButtons() {
    if (!_showWelcomeButtons) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          ElevatedButton(
            onPressed: () => _handleWelcomeResponse(true),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.green[700],
            ),
            child: const Text("YES"),
          ),
          const SizedBox(width: 16),
          ElevatedButton(
            onPressed: () => _handleWelcomeResponse(false),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.grey[800],
            ),
            child: const Text("NO"),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0D0D0D),
      appBar: AppBar(
        backgroundColor: const Color(0xFF0D0D0D),
        title: const Text(
          'FORGE — AI Coach',
          style: TextStyle(color: Colors.white),
        ),
        iconTheme: const IconThemeData(color: Colors.white),
        actions: [
          IconButton(
            icon: const Icon(Icons.lightbulb, color: Colors.white),
            tooltip: 'Get Tip',
            onPressed: _sendTip,
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: Stack(
              children: [
                ListView.builder(
                  controller: _scrollController,
                  padding: const EdgeInsets.all(16),
                  itemCount: _messages.length,
                  itemBuilder: (context, index) {
                    return _buildMessageBubble(_messages[index]);
                  },
                ),
                if (_showWelcomeButtons)
                  Positioned(
                    left: 0,
                    right: 0,
                    top: 210,
                    child: Center(child: _welcomeButtons()),
                  ),
                if (_isThinking)
                  Positioned(
                    left: 16,
                    bottom: 80,
                    child: _typingIndicator(),
                  ),
              ],
            ),
          ),
          Container(
            color: const Color(0xFF111111),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _controller,
                    style: const TextStyle(color: Colors.white),
                    decoration: InputDecoration(
                      hintText: "Ask something (e.g., 'Chest today?')",
                      hintStyle: const TextStyle(color: Colors.white54),
                      filled: true,
                      fillColor: const Color(0xFF1A1A1A),
                      contentPadding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 12),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(24),
                        borderSide: BorderSide.none,
                      ),
                    ),
                    onSubmitted: _sendUserMessage,
                  ),
                ),
                const SizedBox(width: 8),
                GestureDetector(
                  onTap: () => _sendUserMessage(_controller.text),
                  child: CircleAvatar(
                    radius: 24,
                    backgroundColor: Colors.blue[400],
                    child: const Icon(Icons.send, color: Colors.white),
                  ),
                )
              ],
            ),
          )
        ],
      ),
    );
  }
}
