import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import '../services/api_config.dart';
import '../theme/app_theme.dart';
import '../widgets/v3_components.dart';

class _ChatMsg {
  final String role; // 'user' | 'ai'
  final String text;
  const _ChatMsg({required this.role, required this.text});
}

/// Rhino AI — 24/7 Northeast India travel guide, itinerary planner,
/// accommodation advisor, pricing guide & RhinoVoyage platform assistant.
class RhinoAiScreen extends StatefulWidget {
  final String? initialPrompt;
  const RhinoAiScreen({super.key, this.initialPrompt});

  @override
  State<RhinoAiScreen> createState() => _RhinoAiScreenState();
}

class _RhinoAiScreenState extends State<RhinoAiScreen> {
  final _inputCtrl = TextEditingController();
  final _scrollCtrl = ScrollController();
  bool _sending = false;

  final List<_ChatMsg> _messages = [
    const _ChatMsg(
      role: 'ai',
      text:
          'Namaste! I’m Rhino AI, your 24/7 Northeast India travel & RhinoVoyage assistant.\n\nAsk me anything about:\n• Full day-by-day tour guides & itineraries\n• Hotels, resorts & homestays\n• Car rentals, Tempo Travellers & indicative fares\n• Permits (ILP), best seasons & food tips\n• Bookings, GST invoices & School/Office transport',
    ),
  ];

  static const _suggestions = [
    'Plan a 6-day Meghalaya trip',
    'Sivasagar 2-day heritage guide',
    'Car prices & fleet options',
    'Best time for Kaziranga',
    'Hotels & stays guide',
    'How booking & GST work',
  ];

  @override
  void initState() {
    super.initState();
    if (widget.initialPrompt != null && widget.initialPrompt!.trim().isNotEmpty) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _send(widget.initialPrompt!.trim());
      });
    }
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollCtrl.hasClients) {
        _scrollCtrl.animateTo(
          _scrollCtrl.position.maxScrollExtent + 80,
          duration: const Duration(milliseconds: 260),
          curve: Curves.easeOut,
        );
      }
    });
  }

  Future<void> _send(String raw) async {
    final text = raw.trim();
    if (text.isEmpty || _sending) return;
    _inputCtrl.clear();

    setState(() {
      _messages.add(_ChatMsg(role: 'user', text: text));
      _sending = true;
    });
    _scrollToBottom();

    String reply =
        'I’m having trouble reaching Rhino AI right now. You can also call our local executive 24/7 at +91 9864820229 or +91 9954253585.';

    try {
      final history = _messages
          .take(_messages.length - 1)
          .map((m) => {'role': m.role, 'text': m.text})
          .toList();

      final res = await http
          .post(
            Uri.parse('${ApiConfig.baseUrl}/ai/chat'),
            headers: const {'Content-Type': 'application/json'},
            body: jsonEncode({
              'message': text,
              'history': history,
            }),
          )
          .timeout(const Duration(seconds: 20));

      if (res.statusCode == 200) {
        final data = jsonDecode(res.body);
        if (data['reply'] != null && data['reply'].toString().isNotEmpty) {
          reply = data['reply'].toString().replaceAll('**', '').replaceAll('*', '');
        }
      }
    } catch (_) {}

    if (!mounted) return;
    setState(() {
      _messages.add(_ChatMsg(role: 'ai', text: reply));
      _sending = false;
    });
    _scrollToBottom();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.v3White,
      body: SafeArea(
        child: Column(
          children: [
            // Header
            Container(
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
              decoration: const BoxDecoration(
                color: Colors.white,
                border: Border(
                  bottom: BorderSide(color: AppTheme.v3Divider, width: 1),
                ),
              ),
              child: Row(
                children: [
                  const V3BackButton(),
                  const SizedBox(width: 8),
                  Container(
                    width: 38,
                    height: 38,
                    decoration: const BoxDecoration(
                      color: AppTheme.v3SplashGreen,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.auto_awesome_rounded,
                      size: 20,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Rhino AI',
                          style: AppTheme.inter(17, weight: FontWeight.w700),
                        ),
                        Text(
                          '24/7 Travel & Booking Assistant',
                          style: AppTheme.inter(
                            11.5,
                            weight: FontWeight.w600,
                            color: AppTheme.v3Green,
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    tooltip: 'Clear chat',
                    onPressed: () {
                      setState(() {
                        _messages.removeRange(1, _messages.length);
                      });
                    },
                    icon: const Icon(
                      Icons.refresh_rounded,
                      color: AppTheme.v3TextSecondary,
                      size: 21,
                    ),
                  ),
                ],
              ),
            ),

            // Chat list
            Expanded(
              child: ListView.builder(
                controller: _scrollCtrl,
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
                itemCount: _messages.length + (_sending ? 1 : 0),
                itemBuilder: (ctx, i) {
                  if (_sending && i == _messages.length) {
                    return Align(
                      alignment: Alignment.centerLeft,
                      child: Container(
                        margin: const EdgeInsets.only(bottom: 12),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 12,
                        ),
                        decoration: BoxDecoration(
                          color: AppTheme.v3Surface,
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const SizedBox(
                              width: 14,
                              height: 14,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: AppTheme.v3Green,
                              ),
                            ),
                            const SizedBox(width: 10),
                            Text(
                              'Rhino AI is thinking…',
                              style: AppTheme.inter(
                                13,
                                color: AppTheme.v3TextSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  }

                  final msg = _messages[i];
                  final isUser = msg.role == 'user';
                  return Align(
                    alignment:
                        isUser ? Alignment.centerRight : Alignment.centerLeft,
                    child: Container(
                      constraints: BoxConstraints(
                        maxWidth: MediaQuery.of(ctx).size.width * 0.82,
                      ),
                      margin: const EdgeInsets.only(bottom: 12),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 15,
                        vertical: 12,
                      ),
                      decoration: BoxDecoration(
                        color: isUser ? AppTheme.v3Black : AppTheme.v3Surface,
                        borderRadius: BorderRadius.only(
                          topLeft: const Radius.circular(16),
                          topRight: const Radius.circular(16),
                          bottomLeft: Radius.circular(isUser ? 16 : 4),
                          bottomRight: Radius.circular(isUser ? 4 : 16),
                        ),
                      ),
                      child: Text(
                        msg.text,
                        style: AppTheme.inter(
                          14,
                          color: isUser ? Colors.white : AppTheme.v3Black,
                          height: 1.45,
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),

            // Suggestion chips
            if (_messages.length <= 2)
              SizedBox(
                height: 44,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  itemCount: _suggestions.length,
                  separatorBuilder: (_, _) => const SizedBox(width: 8),
                  itemBuilder: (ctx, i) {
                    final s = _suggestions[i];
                    return GestureDetector(
                      onTap: () => _send(s),
                      child: Container(
                        alignment: Alignment.center,
                        padding: const EdgeInsets.symmetric(horizontal: 14),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF1F7F4),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: AppTheme.v3Green.withValues(alpha: 0.28),
                          ),
                        ),
                        child: Text(
                          s,
                          style: AppTheme.inter(
                            12.5,
                            weight: FontWeight.w600,
                            color: AppTheme.v3SplashGreen,
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),

            // Input bar
            Container(
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
              decoration: const BoxDecoration(
                color: Colors.white,
                border: Border(
                  top: BorderSide(color: AppTheme.v3Divider, width: 1),
                ),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      decoration: BoxDecoration(
                        color: AppTheme.v3Surface,
                        borderRadius: BorderRadius.circular(26),
                      ),
                      child: TextField(
                        controller: _inputCtrl,
                        textInputAction: TextInputAction.send,
                        onSubmitted: _send,
                        style: AppTheme.inter(14.5),
                        decoration: InputDecoration(
                          hintText: 'Ask about trips, stays, fares…',
                          hintStyle: AppTheme.inter(
                            14,
                            color: AppTheme.v3TextMuted,
                          ),
                          border: InputBorder.none,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  GestureDetector(
                    onTap: _sending ? null : () => _send(_inputCtrl.text),
                    child: Container(
                      width: 46,
                      height: 46,
                      decoration: const BoxDecoration(
                        color: AppTheme.v3Black,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.arrow_upward_rounded,
                        color: Colors.white,
                        size: 22,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
