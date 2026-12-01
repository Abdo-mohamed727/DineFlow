import 'dart:ui' show PlatformDispatcher;

import 'package:dineflow/core/theme/app_colors.dart';
import 'package:dineflow/core/widgets/app_scaffold.dart';
import 'package:dineflow/features/assistant/domain/entity/assistant_message_entity.dart';
import 'package:dineflow/features/assistant/domain/entity/assistant_suggestion_entity.dart';
import 'package:dineflow/features/assistant/presentation/view_model/cubit/assistant_cubit.dart';
import 'package:dineflow/features/cart/presentation/view_model/cubit/cart_cubit.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class AssistantScreen extends StatefulWidget {
  const AssistantScreen({super.key});

  @override
  State<AssistantScreen> createState() => _AssistantScreenState();
}

class _AssistantScreenState extends State<AssistantScreen> {
  final _messageController = TextEditingController();
  final _scrollController = ScrollController();
  final _addingProductIds = <String>{};

  @override
  void dispose() {
    _messageController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final locale = Localizations.localeOf(context);
    final isArabic =
        locale.languageCode == 'ar' ||
        PlatformDispatcher.instance.locale.languageCode == 'ar' ||
        Directionality.of(context) == TextDirection.rtl;

    return Directionality(
      textDirection: isArabic ? TextDirection.rtl : TextDirection.ltr,
      child: AppScaffold(
        title: isArabic ? 'المساعد الذكي' : 'AI Assistant',
        role: AppRole.customer,
        body: SafeArea(
          child: Column(
            children: [
              Expanded(
                child: BlocConsumer<AssistantCubit, AssistantState>(
                  listener: (context, state) => _scrollToLatest(),
                  builder: (context, state) {
                    final messages = state.maybeWhen(
                      loading: (messages) => messages,
                      loaded: (messages) => messages,
                      error: (message, messages) => messages,
                      orElse: () => const <AssistantMessageEntity>[],
                    );
                    final isLoading = state.maybeWhen(
                      loading: (_) => true,
                      orElse: () => false,
                    );
                    final errorMessage = state.maybeWhen(
                      error: (message, _) => message,
                      orElse: () => null,
                    );

                    if (messages.isEmpty && errorMessage == null) {
                      return _AssistantWelcome(isArabic: isArabic);
                    }

                    return ListView(
                      controller: _scrollController,
                      padding: const EdgeInsetsDirectional.fromSTEB(
                        16,
                        20,
                        16,
                        16,
                      ),
                      children: [
                        for (final message in messages) ...[
                          _MessageBubble(message: message),
                          if (message.suggestions.isNotEmpty)
                            for (final suggestion in message.suggestions)
                              _SuggestionCard(
                                suggestion: suggestion,
                                isArabic: isArabic,
                                isAdding: _addingProductIds.contains(
                                  suggestion.productId,
                                ),
                                onAdd: () => _addSuggestion(
                                  suggestion,
                                  isArabic: isArabic,
                                ),
                              ),
                        ],
                        if (isLoading) const _TypingIndicator(),
                        if (errorMessage != null)
                          _AssistantError(message: errorMessage),
                      ],
                    );
                  },
                ),
              ),
              _MessageInput(
                controller: _messageController,
                isArabic: isArabic,
                onSend: _sendMessage,
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _sendMessage() {
    final text = _messageController.text;
    if (text.trim().isEmpty) return;
    _messageController.clear();
    context.read<AssistantCubit>().sendMessage(text);
  }

  Future<void> _addSuggestion(
    AssistantSuggestionEntity suggestion, {
    required bool isArabic,
  }) async {
    if (_addingProductIds.contains(suggestion.productId)) return;
    setState(() => _addingProductIds.add(suggestion.productId));
    final added = await context.read<CartCubit>().addItem(
      suggestion.productId,
      suggestion.quantity,
    );
    if (!mounted) return;
    setState(() => _addingProductIds.remove(suggestion.productId));
    final message = added
        ? (isArabic ? 'تمت الإضافة إلى السلة' : 'Added to cart')
        : (context.read<CartCubit>().lastActionError ??
              (isArabic
                  ? 'تعذرت الإضافة إلى السلة'
                  : 'Could not add item to cart'));
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }

  void _scrollToLatest() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeOut,
        );
      }
    });
  }
}

class _AssistantWelcome extends StatelessWidget {
  const _AssistantWelcome({required this.isArabic});

  final bool isArabic;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.auto_awesome,
              size: 44,
              color: AppColors.primaryContainer,
            ),
            const SizedBox(height: 16),
            Text(
              isArabic ? 'كيف أقدر أساعدك؟' : 'How can I help you?',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                color: AppColors.onSurface,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              isArabic
                  ? 'اسألني عن الأطباق أو اطلب اقتراحًا يناسبك.'
                  : 'Ask about our dishes or get a recommendation.',
              textAlign: TextAlign.center,
              style: const TextStyle(color: AppColors.onSurfaceVariant),
            ),
          ],
        ),
      ),
    );
  }
}

class _MessageBubble extends StatelessWidget {
  const _MessageBubble({required this.message});

  final AssistantMessageEntity message;

  @override
  Widget build(BuildContext context) {
    final isUser = message.role == AssistantMessageRole.user;
    final color = isUser
        ? AppColors.primaryContainer
        : AppColors.surfaceContainerHigh;
    return Align(
      alignment: isUser
          ? AlignmentDirectional.centerEnd
          : AlignmentDirectional.centerStart,
      child: Container(
        constraints: const BoxConstraints(maxWidth: 320),
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(18),
        ),
        child: Text(
          message.content,
          textAlign: TextAlign.start,
          style: TextStyle(
            color: isUser ? Colors.white : AppColors.onSurface,
            height: 1.4,
          ),
        ),
      ),
    );
  }
}

class _SuggestionCard extends StatelessWidget {
  const _SuggestionCard({
    required this.suggestion,
    required this.isArabic,
    required this.isAdding,
    required this.onAdd,
  });

  final AssistantSuggestionEntity suggestion;
  final bool isArabic;
  final bool isAdding;
  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: AlignmentDirectional.centerStart,
      child: Container(
        width: 300,
        margin: const EdgeInsetsDirectional.only(start: 8, bottom: 14),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: AppColors.surfaceContainerHigh,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: AppColors.primaryContainer.withValues(alpha: 0.35),
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              suggestion.name,
              style: const TextStyle(
                color: AppColors.onSurface,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              '${isArabic ? 'السعر' : 'Price'}: ${suggestion.price}',
              style: const TextStyle(color: AppColors.onSurfaceVariant),
            ),
            Text(
              '${isArabic ? 'الكمية' : 'Quantity'}: ${suggestion.quantity}',
              style: const TextStyle(color: AppColors.onSurfaceVariant),
            ),
            const SizedBox(height: 10),
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: isAdding ? null : onAdd,
                icon: isAdding
                    ? const SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.add_shopping_cart, size: 18),
                label: Text(isArabic ? 'أضف إلى السلة' : 'Add to cart'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TypingIndicator extends StatelessWidget {
  const _TypingIndicator();

  @override
  Widget build(BuildContext context) {
    return const Align(
      alignment: AlignmentDirectional.centerStart,
      child: Padding(
        padding: EdgeInsetsDirectional.only(start: 8, bottom: 12),
        child: SizedBox(
          width: 20,
          height: 20,
          child: CircularProgressIndicator(
            strokeWidth: 2,
            color: AppColors.primaryContainer,
          ),
        ),
      ),
    );
  }
}

class _AssistantError extends StatelessWidget {
  const _AssistantError({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsetsDirectional.only(start: 8, bottom: 12),
      child: Text(
        message,
        textAlign: TextAlign.start,
        style: const TextStyle(color: AppColors.error),
      ),
    );
  }
}

class _MessageInput extends StatelessWidget {
  const _MessageInput({
    required this.controller,
    required this.isArabic,
    required this.onSend,
  });

  final TextEditingController controller;
  final bool isArabic;
  final VoidCallback onSend;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsetsDirectional.fromSTEB(12, 8, 12, 12),
        child: Row(
          children: [
            Expanded(
              child: TextField(
                controller: controller,
                minLines: 1,
                maxLines: 4,
                textAlign: TextAlign.start,
                textDirection: isArabic ? TextDirection.rtl : null,
                onSubmitted: (_) => onSend(),
                decoration: InputDecoration(
                  hintText: isArabic ? 'اكتب رسالتك...' : 'Type a message...',
                  filled: true,
                  fillColor: AppColors.surfaceContainerHigh,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(24),
                    borderSide: BorderSide.none,
                  ),
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 18,
                    vertical: 12,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 8),
            IconButton.filled(
              onPressed: onSend,
              tooltip: isArabic ? 'إرسال' : 'Send',
              icon: const Icon(Icons.send_rounded),
            ),
          ],
        ),
      ),
    );
  }
}
