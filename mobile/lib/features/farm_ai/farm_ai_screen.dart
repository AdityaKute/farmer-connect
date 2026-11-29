import 'dart:async';
import 'package:material_ui/material_ui.dart';
import '../../core/api/api_error.dart';
import '../../core/api/dio_client.dart';
import '../../core/design/spacing.dart';
import '../../core/design/typography.dart';
import '../../core/l10n/app_localizations.dart';
import '../../core/motion/reduced_motion_provider.dart';
import '../../shared/widgets/empty_state.dart';
import '../../shared/widgets/error_state.dart';
import '../../shared/widgets/fc_badge.dart';
import '../../shared/widgets/fc_bottom_sheet.dart';
import '../../shared/widgets/fc_buttons.dart';
import '../../shared/widgets/fc_card.dart';
import '../../shared/widgets/fc_skeleton.dart';
import '../../shared/widgets/fc_toast.dart';

class AiConversationItem {
  const AiConversationItem({required this.id, required this.title});

  factory AiConversationItem.fromJson(Map<String, dynamic> json) =>
      AiConversationItem(
        id: (json['id'] ?? '').toString(),
        title: (json['title'] ?? '').toString(),
      );

  final String id;
  final String title;
}

class AiChatMessage {
  const AiChatMessage({
    required this.id,
    required this.role,
    required this.content,
  });

  factory AiChatMessage.fromJson(Map<String, dynamic> json) => AiChatMessage(
        id: (json['id'] ?? '').toString(),
        role: (json['role'] ?? 'assistant').toString(),
        content: (json['content'] ?? '').toString(),
      );

  final String id;
  final String role;
  final String content;
}

class FarmAiScreen extends StatefulWidget {
  const FarmAiScreen({super.key});

  @override
  State<FarmAiScreen> createState() => _FarmAiScreenState();
}

class _FarmAiScreenState extends State<FarmAiScreen> {
  final _inputCtrl = TextEditingController();
  final _scrollCtrl = ScrollController();
  Timer? _streamTimer;

  bool _loading = true;
  bool _sending = false;
  bool _aiConfigured = true;
  ApiError? _error;

  List<AiConversationItem> _conversations = const [];
  String? _activeConversationId;
  List<AiChatMessage> _messages = const [];
  String? _streamingMessageId;
  String _streamingVisibleText = '';

  @override
  void initState() {
    super.initState();
    _loadConversations();
  }

  @override
  void dispose() {
    _streamTimer?.cancel();
    _inputCtrl.dispose();
    _scrollCtrl.dispose();
    super.dispose();
  }

  Future<void> _loadConversations() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final res = await DioClient.instance.guard(
        () => DioClient.instance.dio.get<Map<String, dynamic>>(
          '/api/ai/conversations',
        ),
      );
      if (!mounted) return;
      final data = res.data ?? <String, dynamic>{};
      final configured = data['configured'] != false;
      final list = ((data['items'] as List<dynamic>?) ?? const [])
          .whereType<Map<String, dynamic>>()
          .map(AiConversationItem.fromJson)
          .toList();

      String? activeId = _activeConversationId;
      if (activeId == null || !list.any((c) => c.id == activeId)) {
        activeId = list.isNotEmpty ? list.first.id : null;
      }

      setState(() {
        _aiConfigured = configured;
        _conversations = list;
        _activeConversationId = activeId;
        _loading = false;
      });

      if (activeId != null) {
        await _loadMessages(activeId);
      }
    } on ApiError catch (err) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error = err;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error = const ApiError(
          code: 'AI_LOAD_ERROR',
          message: 'Failed to load conversations',
        );
      });
    }
  }

  Future<void> _loadMessages(String conversationId) async {
    try {
      final res = await DioClient.instance.guard(
        () => DioClient.instance.dio.get<Map<String, dynamic>>(
          '/api/ai/conversations/$conversationId/messages',
        ),
      );
      if (!mounted) return;
      final items = ((res.data?['items'] as List<dynamic>?) ?? const [])
          .whereType<Map<String, dynamic>>()
          .map(AiChatMessage.fromJson)
          .toList();
      setState(() => _messages = items);
      _scrollToBottom();
    } catch (_) {}
  }

  Future<String?> _createConversation([String? title]) async {
    try {
      final res = await DioClient.instance.guard(
        () => DioClient.instance.dio.post<Map<String, dynamic>>(
          '/api/ai/conversations',
          data: {if (title != null) 'title': title},
        ),
      );
      final conv = AiConversationItem.fromJson(res.data ?? <String, dynamic>{});
      if (!mounted) return null;
      setState(() {
        _conversations = [conv, ..._conversations];
        _activeConversationId = conv.id;
        _messages = const [];
      });
      return conv.id;
    } on ApiError catch (err) {
      if (mounted) {
        FcToast.show(
          context,
          err.localizedMessage(isMarathi: AppSettingsScope.of(context).isMarathi),
          isError: true,
        );
      }
      return null;
    }
  }

  Future<void> _renameConversation(AiConversationItem item) async {
    final l10n = AppLocalizations.of(context);
    final updatedTitle = await showFcBottomSheet<String>(
      context: context,
      title: l10n.aiRename,
      builder: (ctx) => _RenameConversationForm(
        initialTitle: item.title,
        saveLabel: l10n.saveChanges,
        onSave: (value) => Navigator.of(ctx).pop(value),
      ),
    );
    if (updatedTitle == null || updatedTitle.isEmpty) return;
    try {
      await DioClient.instance.guard(
        () => DioClient.instance.dio.patch<Map<String, dynamic>>(
          '/api/ai/conversations/${item.id}',
          data: {'title': updatedTitle},
        ),
      );
      await _loadConversations();
    } catch (_) {}
  }

  Future<void> _deleteConversation(String id) async {
    final l10n = AppLocalizations.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.aiDeleteConfirmTitle),
        content: Text(l10n.aiDeleteConfirmBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(l10n.cancelAction),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: context.fcRed,
            ),
            onPressed: () => Navigator.of(ctx).pop(true),
            child: Text(l10n.aiDelete),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    try {
      await DioClient.instance.guard(
        () => DioClient.instance.dio.delete<dynamic>('/api/ai/conversations/$id'),
      );
      await _loadConversations();
    } catch (_) {}
  }

  Future<void> _sendPrompt([String? preset]) async {
    final text = (preset ?? _inputCtrl.text).trim();
    if (text.isEmpty || _sending) return;
    if (preset == null) _inputCtrl.clear();

    setState(() => _sending = true);

    String? convId = _activeConversationId;
    convId ??= await _createConversation(
      text.length > 28 ? '${text.substring(0, 28)}...' : text,
    );
    if (convId == null) {
      if (mounted) setState(() => _sending = false);
      return;
    }

    try {
      final res = await DioClient.instance.guard(
        () => DioClient.instance.dio.post<Map<String, dynamic>>(
          '/api/ai/conversations/$convId/messages',
          data: {'content': text},
        ),
      );
      if (!mounted) return;
      final data = res.data ?? <String, dynamic>{};
      final userMsg = AiChatMessage.fromJson(
        (data['userMessage'] as Map<String, dynamic>?) ??
            {'id': 'u-${DateTime.now().millisecondsSinceEpoch}', 'role': 'user', 'content': text},
      );
      final aiMsg = AiChatMessage.fromJson(
        (data['assistantMessage'] as Map<String, dynamic>?) ?? const {},
      );

      setState(() {
        _messages = [..._messages, userMsg, aiMsg];
        _sending = false;
      });
      _startStreamingReveal(aiMsg);
      _scrollToBottom();
    } on ApiError catch (err) {
      if (!mounted) return;
      setState(() {
        _sending = false;
        if (err.code == 'AI_NOT_CONFIGURED') {
          _aiConfigured = false;
        }
      });
      FcToast.show(
        context,
        err.localizedMessage(isMarathi: AppSettingsScope.of(context).isMarathi),
        isError: true,
      );
    } catch (_) {
      if (mounted) setState(() => _sending = false);
    }
  }

  void _startStreamingReveal(AiChatMessage msg) {
    _streamTimer?.cancel();
    if (isMotionReduced(context) || msg.content.isEmpty) {
      setState(() {
        _streamingMessageId = null;
        _streamingVisibleText = '';
      });
      return;
    }
    final words = msg.content.split(' ');
    int idx = 0;
    setState(() {
      _streamingMessageId = msg.id;
      _streamingVisibleText = words.isNotEmpty ? words.first : '';
    });
    _streamTimer = Timer.periodic(const Duration(milliseconds: 35), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      idx++;
      if (idx >= words.length) {
        timer.cancel();
        setState(() {
          _streamingMessageId = null;
          _streamingVisibleText = '';
        });
      } else {
        setState(() {
          _streamingVisibleText = words.take(idx + 1).join(' ');
        });
        _scrollToBottom();
      }
    });
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollCtrl.hasClients) {
        _scrollCtrl.jumpTo(_scrollCtrl.position.maxScrollExtent);
      }
    });
  }

  void _openConversationList() {
    final l10n = AppLocalizations.of(context);
    showFcBottomSheet<void>(
      context: context,
      title: l10n.aiConversations,
      builder: (ctx) => Column(
        children: [
          FcPrimaryButton(
            label: l10n.aiNewChat,
            icon: Icons.add_rounded,
            onPressed: () async {
              Navigator.of(ctx).pop();
              await _createConversation();
            },
          ),
          AppSpacing.gapMd,
          if (_conversations.isEmpty)
            FcEmptyState(title: l10n.emptyTitle)
          else
            for (final conv in _conversations)
              Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                child: FcCard(
                  backgroundColor: conv.id == _activeConversationId
                      ? context.fcTintMint
                      : context.fcSurface,
                  onTap: () {
                    Navigator.of(ctx).pop();
                    setState(() => _activeConversationId = conv.id);
                    _loadMessages(conv.id);
                  },
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          conv.title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTextStyles.body(context),
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.edit_outlined, size: 20),
                        tooltip: l10n.aiRename,
                        onPressed: () {
                          Navigator.of(ctx).pop();
                          _renameConversation(conv);
                        },
                      ),
                      IconButton(
                        icon: const Icon(Icons.delete_outline, size: 20),
                        tooltip: l10n.aiDelete,
                        onPressed: () {
                          Navigator.of(ctx).pop();
                          _deleteConversation(conv.id);
                        },
                      ),
                    ],
                  ),
                ),
              ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final isMarathi = AppSettingsScope.of(context).isMarathi;

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.base,
            AppSpacing.base,
            AppSpacing.base,
            AppSpacing.sm,
          ),
          child: Row(
            children: [
              Expanded(
                child: Text(l10n.navAi, style: AppTextStyles.heading(context)),
              ),
              FcSecondaryButton(
                label: l10n.aiConversations,
                icon: Icons.forum_outlined,
                expand: false,
                onPressed: _openConversationList,
              ),
            ],
          ),
        ),
        Expanded(
          child: FcLoadSwitcher(
            loading: _loading,
            skeleton: const Padding(
              padding: AppSpacing.pagePadding,
              child: FcListSkeleton(itemCount: 3),
            ),
            child: _error != null
                ? Padding(
                    padding: AppSpacing.pagePadding,
                    child: FcErrorState(
                      message: _error!.localizedMessage(isMarathi: isMarathi),
                      isOffline: _error!.isOffline,
                      onRetry: _loadConversations,
                    ),
                  )
                : !_aiConfigured
                    ? Padding(
                        padding: AppSpacing.pagePadding,
                        child: Center(
                          child: FcCard(
                            backgroundColor: context.fcTintAmber,
                            padding: const EdgeInsets.all(AppSpacing.xl),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.smart_toy_outlined,
                                  size: 40,
                                  color: context.fcAmberText,
                                ),
                                AppSpacing.gapMd,
                                Text(
                                  l10n.aiNotConfiguredTitle,
                                  style: AppTextStyles.title(context),
                                  textAlign: TextAlign.center,
                                ),
                                AppSpacing.gapXs,
                                Text(
                                  l10n.aiNotConfiguredDesc,
                                  style: AppTextStyles.body(
                                    context,
                                    color: context.fcMuted,
                                  ),
                                  textAlign: TextAlign.center,
                                ),
                              ],
                            ),
                          ),
                        ),
                      )
                    : _messages.isEmpty
                        ? ListView(
                            padding: AppSpacing.pagePadding,
                            children: [
                              FcCard(
                                backgroundColor: context.fcTintMint,
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const FcBadge(
                                      label: 'Farm AI',
                                      tone: FcBadgeTone.mint,
                                      icon: Icons.auto_awesome_outlined,
                                    ),
                                    AppSpacing.gapMd,
                                    Text(
                                      l10n.aiStarterSoybean,
                                      style: AppTextStyles.title(context),
                                    ),
                                    AppSpacing.gapSm,
                                    FcSecondaryButton(
                                      label: l10n.aiStarterSoybean,
                                      onPressed: () =>
                                          _sendPrompt(l10n.aiStarterSoybean),
                                    ),
                                    AppSpacing.gapSm,
                                    FcSecondaryButton(
                                      label: l10n.aiStarterMarket,
                                      onPressed: () =>
                                          _sendPrompt(l10n.aiStarterMarket),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          )
                        : ListView.builder(
                            controller: _scrollCtrl,
                            padding: AppSpacing.pagePadding,
                            itemCount: _messages.length,
                            itemBuilder: (_, index) {
                              final msg = _messages[index];
                              final isUser = msg.role == 'user';
                              final shownText = msg.id == _streamingMessageId
                                  ? _streamingVisibleText
                                  : msg.content;
                              return Align(
                                alignment: isUser
                                    ? Alignment.centerRight
                                    : Alignment.centerLeft,
                                child: Container(
                                  margin: const EdgeInsets.only(
                                    bottom: AppSpacing.md,
                                  ),
                                  padding: const EdgeInsets.all(AppSpacing.md),
                                  constraints: const BoxConstraints(maxWidth: 320),
                                  decoration: BoxDecoration(
                                    color: isUser
                                        ? context.fcPrimaryDeep
                                        : context.fcSurface,
                                    borderRadius: BorderRadius.circular(
                                      AppRadiusTokens.md,
                                    ),
                                    border: isUser
                                        ? null
                                        : Border.all(color: context.fcLine),
                                  ),
                                  child: Text(
                                    shownText,
                                    style: AppTextStyles.body(
                                      context,
                                      color: isUser ? Colors.white : context.fcInk,
                                    ),
                                  ),
                                ),
                              );
                            },
                          ),
          ),
        ),
        SafeArea(
          top: false,
          child: Container(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.base,
              AppSpacing.sm,
              AppSpacing.base,
              AppSpacing.sm,
            ),
            decoration: BoxDecoration(
              color: context.fcSurface,
              border: Border(top: BorderSide(color: context.fcLine)),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _inputCtrl,
                        minLines: 1,
                        maxLines: 3,
                        enabled: _aiConfigured && !_sending,
                        decoration: InputDecoration(hintText: l10n.aiAskHint),
                      ),
                    ),
                    AppSpacing.gapSm,
                    SizedBox(
                      height: AppSpacing.touchMin,
                      width: AppSpacing.touchMin,
                      child: FilledButton(
                        style: FilledButton.styleFrom(
                          backgroundColor: context.fcPrimary,
                          padding: EdgeInsets.zero,
                        ),
                        onPressed:
                            _aiConfigured && !_sending ? _sendPrompt : null,
                        child: _sending
                            ? const SizedBox(
                                width: 18,
                                height: 18,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: Colors.white,
                                ),
                              )
                            : const Icon(Icons.send_rounded),
                      ),
                    ),
                  ],
                ),
                AppSpacing.gapXs,
                Text(
                  l10n.aiDisclaimer,
                  style: AppTextStyles.caption(
                    context,
                    color: context.fcMuted,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _RenameConversationForm extends StatefulWidget {
  const _RenameConversationForm({
    required this.initialTitle,
    required this.saveLabel,
    required this.onSave,
  });

  final String initialTitle;
  final String saveLabel;
  final ValueChanged<String> onSave;

  @override
  State<_RenameConversationForm> createState() =>
      _RenameConversationFormState();
}

class _RenameConversationFormState extends State<_RenameConversationForm> {
  late final TextEditingController _ctrl;

  @override
  void initState() {
    super.initState();
    _ctrl = TextEditingController(text: widget.initialTitle);
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        TextField(
          controller: _ctrl,
          autofocus: true,
          onSubmitted: (v) => widget.onSave(v.trim()),
        ),
        AppSpacing.gapBase,
        FcPrimaryButton(
          label: widget.saveLabel,
          onPressed: () => widget.onSave(_ctrl.text.trim()),
        ),
      ],
    );
  }
}
