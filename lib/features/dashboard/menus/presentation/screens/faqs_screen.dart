import 'package:blood_donor/common/ui/ui.dart';
import 'package:blood_donor/core/utils/api_response.dart';
import 'package:blood_donor/features/dashboard/menus/data/models/faqs_model.dart';
import 'package:blood_donor/features/dashboard/menus/domain/term_condition_repository.dart';
import 'package:flutter/material.dart';

class FAQsScreen extends StatefulWidget {
  /// Shown instead of loading, for previews and tests.
  final List<FaqModel>? faqs;
  const FAQsScreen({super.key, this.faqs});

  @override
  State<FAQsScreen> createState() => _FAQsScreenState();
}

class _FAQsScreenState extends State<FAQsScreen> {
  List<FaqModel>? _faqs;
  String _query = '';

  @override
  void initState() {
    super.initState();
    _faqs = widget.faqs;
    if (_faqs == null) _load();
  }

  Future<void> _load() async {
    List<FaqModel> faqs = [];
    try {
      faqs = await TermConditionRepository().getUserData();
    } catch (e) {
      Helper.handleError(e, 'Error while getting faqs data!');
    }
    if (mounted) setState(() => _faqs = faqs);
  }

  @override
  Widget build(BuildContext context) {
    final String query = _query.trim().toLowerCase();
    final List<FaqModel> shown = [
      for (final FaqModel faq in _faqs ?? const [])
        if (faq.question.toLowerCase().contains(query) ||
            faq.answer.toLowerCase().contains(query))
          faq
    ];
    return Scaffold(
      appBar: const AppTopBar('Questions and answers'),
      body: SafeArea(
        child: Column(children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
            child: TextField(
              onChanged: (value) => setState(() => _query = value),
              textInputAction: TextInputAction.search,
              style: AppText.body,
              decoration: appInputDecoration(
                  hint: 'Search questions', icon: Icons.search_rounded),
            ),
          ),
          Expanded(
            child: _faqs == null
                ? const SkeletonList(itemHeight: 64)
                : shown.isEmpty
                    ? EmptyView(
                        title: query.isEmpty
                            ? 'No questions yet'
                            : 'Nothing found',
                        message: query.isEmpty
                            ? 'Answers to common questions will be listed here.'
                            : 'Try a different word.')
                    : ListView.separated(
                        padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
                        itemCount: shown.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 10),
                        itemBuilder: (_, index) => Reveal(
                          key: ValueKey(shown[index].question),
                          index: index,
                          child: _Question(faq: shown[index]),
                        ),
                      ),
          ),
        ]),
      ),
    );
  }
}

class _Question extends StatefulWidget {
  final FaqModel faq;
  const _Question({required this.faq});

  @override
  State<_Question> createState() => _QuestionState();
}

class _QuestionState extends State<_Question> {
  bool _open = false;

  @override
  Widget build(BuildContext context) {
    const Duration duration = Duration(milliseconds: 260);
    return Semantics(
      button: true,
      expanded: _open,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => setState(() => _open = !_open),
        child: AnimatedContainer(
          duration: duration,
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: _open ? AppColors.blush : AppColors.white,
            border:
                Border.all(color: _open ? AppColors.blush : AppColors.line),
            borderRadius: dropRadius(20),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Expanded(
                    child: Text(widget.faq.question,
                        style: AppText.label.copyWith(fontSize: 16))),
                const SizedBox(width: 12),
                AnimatedRotation(
                  turns: _open ? .5 : 0,
                  duration: duration,
                  child: const Icon(Icons.keyboard_arrow_down_rounded,
                      color: AppColors.red),
                ),
              ]),
              AnimatedSize(
                duration: duration,
                curve: Curves.easeOutCubic,
                alignment: Alignment.topCenter,
                child: _open
                    ? Padding(
                        padding: const EdgeInsets.only(top: 10),
                        child: Text(widget.faq.answer, style: AppText.body),
                      )
                    : const SizedBox(width: double.infinity),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
