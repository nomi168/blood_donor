import 'package:blood_donor/common/ui/ui.dart';
import 'package:blood_donor/core/utils/console_logs.dart';
import 'package:blood_donor/features/auth/data/models/user_model.dart';
import 'package:blood_donor/features/auth/presentation/controllers/user_controller.dart';
import 'package:blood_donor/features/dashboard/assistant/data/app_assistant_source.dart';
import 'package:blood_donor/features/dashboard/assistant/domain/assistant.dart';
import 'package:blood_donor/features/dashboard/assistant/domain/question.dart';
import 'package:blood_donor/features/dashboard/assistant/presentation/blood_bot_icon.dart';
import 'package:flutter/material.dart';

/// Opens the assistant from anywhere in the app.
class AskButton extends StatelessWidget {
  const AskButton({super.key});

  @override
  Widget build(BuildContext context) => Pressable(
        semanticLabel: 'Ask about blood',
        onTap: () => openPage(context, const AssistantScreen()),
        child: const BloodBotIcon(size: 78, floating: true),
      );
}

class _Entry {
  final String text;
  final bool isMine;
  final BotAnswer? answer;
  const _Entry.mine(this.text)
      : isMine = true,
        answer = null;
  _Entry.bot(BotAnswer this.answer)
      : isMine = false,
        text = answer.text;
}

/// A chat with [Assistant]: questions about blood, illnesses, and the donors
/// and requests in the app.
class AssistantScreen extends StatefulWidget {
  /// Used instead of the database, for previews and tests.
  final AssistantSource? source;
  const AssistantScreen({super.key, this.source});

  @override
  State<AssistantScreen> createState() => _AssistantScreenState();
}

class _AssistantScreenState extends State<AssistantScreen> {
  final TextEditingController _text = TextEditingController();
  final ScrollController _scroll = ScrollController();
  late final Assistant _assistant;
  late final List<_Entry> _entries;
  bool _thinking = false;

  @override
  void initState() {
    super.initState();
    final UserModel me = UserController.to.userModel!;
    _assistant = Assistant(
      source: widget.source ?? AppAssistantSource(me),
      user: BotUser(
          group: me.bloodgroup,
          city: cityIn(me.location),
          isDonor: me.type == 'donor',
          isWoman: me.gender.toLowerCase() == 'female'),
    );
    _entries = [_Entry.bot(_assistant.welcome)];
  }

  @override
  void dispose() {
    _text.dispose();
    _scroll.dispose();
    super.dispose();
  }

  Future<void> _ask(String typed) async {
    final String question = typed.trim();
    if (question.isEmpty || _thinking) return;
    _text.clear();
    setState(() {
      _entries.add(_Entry.mine(question));
      _thinking = true;
    });
    _toNewest();

    BotAnswer answer;
    try {
      answer = await _assistant.answer(question);
    } catch (e) {
      logError('The assistant could not look it up: $e');
      final bool english = _assistant.language == BotLanguage.english;
      answer = BotAnswer(
          english
              ? 'I could not load this from the app. Check your internet and ask again.'
              : 'App se yeh maloomat nahi mil saki. Internet check karein aur dobara poochein.',
          suggestions: [question]);
    }
    if (!mounted) return;
    setState(() {
      _entries.add(_Entry.bot(answer));
      _thinking = false;
    });
    _toNewest();
  }

  void _toNewest() {
    if (!_scroll.hasClients) return;
    _scroll.animateTo(0,
        duration: const Duration(milliseconds: 260), curve: Curves.easeOut);
  }

  @override
  Widget build(BuildContext context) {
    final List<String> suggestions =
        _thinking ? const [] : _entries.last.answer?.suggestions ?? const [];
    return Scaffold(
      appBar: const AppTopBar('Ask about blood',
          actions: [BloodBotIcon(size: 50)]),
      body: SafeArea(
        child: Column(children: [
          Expanded(
            child: ListView(
              controller: _scroll,
              reverse: true,
              keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 12),
              children: [
                if (suggestions.isNotEmpty)
                  _Suggestions(suggestions, onTap: _ask),
                if (_thinking) const _Thinking(),
                for (int i = _entries.length - 1; i >= 0; i--)
                  Reveal(key: ValueKey(i), child: _Bubble(_entries[i])),
              ],
            ),
          ),
          _composer(),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 10),
            child: Text(
                'General information, not medical advice. Emergency: 1122',
                textAlign: TextAlign.center,
                style: AppText.caption.copyWith(fontSize: 12)),
          ),
        ]),
      ),
    );
  }

  Widget _composer() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 8),
      child: Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
        Expanded(
          child: TextField(
            controller: _text,
            minLines: 1,
            maxLines: 4,
            maxLength: 300,
            buildCounter: (_,
                    {required currentLength,
                    required isFocused,
                    required maxLength}) =>
                null,
            textInputAction: TextInputAction.send,
            onSubmitted: _ask,
            textCapitalization: TextCapitalization.sentences,
            style: AppText.body,
            decoration: appInputDecoration(hint: 'Write your question'),
          ),
        ),
        const SizedBox(width: 10),
        Pressable(
          semanticLabel: 'Send question',
          onTap: () => _ask(_text.text),
          child: Container(
            width: 54,
            height: 54,
            alignment: Alignment.center,
            decoration: BoxDecoration(
                color: AppColors.red, borderRadius: dropRadius(27)),
            child:
                const Icon(Icons.send_rounded, color: AppColors.white, size: 22),
          ),
        ),
      ]),
    );
  }
}

class _Bubble extends StatelessWidget {
  final _Entry entry;
  const _Bubble(this.entry);

  @override
  Widget build(BuildContext context) {
    final bool mine = entry.isMine;
    final List<BotDonor> donors = entry.answer?.donors ?? const [];
    return Align(
      alignment: mine ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        constraints: BoxConstraints(
            maxWidth: MediaQuery.sizeOf(context).width * (mine ? .76 : .86)),
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
        decoration: BoxDecoration(
          color: mine ? AppColors.red : AppColors.blush,
          borderRadius: dropRadius(20,
              tip: mine ? Alignment.bottomRight : Alignment.bottomLeft),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(entry.text,
                style: AppText.body
                    .copyWith(color: mine ? AppColors.white : AppColors.ink)),
            if (donors.isNotEmpty) const SizedBox(height: 8),
            for (final BotDonor donor in donors) _DonorRow(donor),
          ],
        ),
      ),
    );
  }
}

class _DonorRow extends StatelessWidget {
  final BotDonor donor;
  const _DonorRow(this.donor);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(children: [
        BloodDropBadge(donor.group, size: 42),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(donor.name.isEmpty ? 'Donor' : donor.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppText.label),
              if (donor.city != null) Text(donor.city!, style: AppText.caption),
            ],
          ),
        ),
        if (donor.online) const StatusPill('Online', filled: true),
      ]),
    );
  }
}

class _Suggestions extends StatelessWidget {
  final List<String> questions;
  final ValueChanged<String> onTap;
  const _Suggestions(this.questions, {required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 4, bottom: 4),
      child: Wrap(spacing: 8, runSpacing: 8, children: [
        for (final String question in questions)
          Pressable(
            onTap: () => onTap(question),
            child: Container(
              constraints: const BoxConstraints(minHeight: 44),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
              decoration: BoxDecoration(
                  color: AppColors.white,
                  border: Border.all(color: AppColors.blushStrong, width: 1.4),
                  borderRadius: dropRadius(16)),
              child: Text(question,
                  style: AppText.label
                      .copyWith(fontSize: 14, color: AppColors.redDeep)),
            ),
          ),
      ]),
    );
  }
}

class _Thinking extends StatelessWidget {
  const _Thinking();

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.centerLeft,
      child: Semantics(
        label: 'Looking it up',
        child: Container(
          width: 96,
          margin: const EdgeInsets.only(bottom: 10),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
              color: AppColors.blush,
              borderRadius: dropRadius(20, tip: Alignment.bottomLeft)),
          child: const PulseLine(height: 22, beats: 1, strokeWidth: 2),
        ),
      ),
    );
  }
}
