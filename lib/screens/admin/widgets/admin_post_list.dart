import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import '../../../constants/app_colors.dart';
import '../../../constants/app_sizes.dart';
import '../../../constants/app_text_styles.dart';
import '../../../models/post.dart';
import '../../../models/post_section.dart';
import '../../../providers/gallery_provider.dart';
import '../../../utils/app_dialog.dart';
import '../../../utils/app_notification.dart';
import '../../../utils/image_picker_util.dart';

class AdminPostList extends ConsumerWidget {
  const AdminPostList({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final postsAsync = ref.watch(galleryProvider);

    return postsAsync.when(
      loading: () => const Center(child: CircularProgressIndicator(color: AppColors.accent)),
      error: (e, _) => Center(child: Text('오류', style: AppTextStyles.body)),
      data: (posts) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 헤더
          Padding(
            padding: const EdgeInsets.all(AppSizes.md),
            child: Row(
              children: [
                Text('게시글 관리', style: AppTextStyles.title),
                const Spacer(),
                _AddPostButton(),
              ],
            ),
          ),
          const Divider(color: AppColors.border, height: 1),
          if (posts.isEmpty)
            Padding(
              padding: const EdgeInsets.all(AppSizes.xl),
              child: Text('게시글이 없습니다', style: AppTextStyles.bodySecondary),
            )
          else
            Expanded(
              child: ReorderableListView.builder(
                padding: EdgeInsets.zero,
                itemCount: posts.length,
                onReorder: (oldIndex, newIndex) {
                  ref.read(galleryProvider.notifier).reorderPosts(oldIndex, newIndex);
                },
                itemBuilder: (_, i) => _PostTile(
                  key: ValueKey(posts[i].id),
                  post: posts[i],
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _PostTile extends ConsumerStatefulWidget {
  final Post post;
  const _PostTile({super.key, required this.post});

  @override
  ConsumerState<_PostTile> createState() => _PostTileState();
}

class _PostTileState extends ConsumerState<_PostTile> {
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: AppSizes.sm, vertical: AppSizes.xs),
      decoration: BoxDecoration(
        color: AppColors.surfaceVariant,
        borderRadius: BorderRadius.circular(AppSizes.radiusSm),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        children: [
          // 타이틀 행
          GestureDetector(
            onTap: () => setState(() => _expanded = !_expanded),
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSizes.sm,
                vertical: AppSizes.sm,
              ),
              child: Row(
                children: [
                  const Icon(Icons.drag_handle, size: 18, color: AppColors.textTertiary),
                  const SizedBox(width: AppSizes.sm),
                  if (widget.post.coverImageBase64 != null &&
                      widget.post.coverImageBase64!.isNotEmpty)
                    ClipRRect(
                      borderRadius: BorderRadius.circular(4),
                      child: Image.memory(
                        base64Decode(widget.post.coverImageBase64!),
                        width: 48,
                        height: 36,
                        fit: BoxFit.cover,
                      ),
                    )
                  else
                    Container(
                      width: 48,
                      height: 36,
                      decoration: BoxDecoration(
                        color: AppColors.surface,
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: const Icon(Icons.image_outlined, size: 16, color: AppColors.textTertiary),
                    ),
                  const SizedBox(width: AppSizes.sm),
                  Expanded(
                    child: Text(
                      widget.post.title.isEmpty ? '제목 없음' : widget.post.title,
                      style: AppTextStyles.bodySecondary,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.delete_outline, size: 16, color: AppColors.error),
                    onPressed: _delete,
                    splashRadius: 14,
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                  ),
                  const SizedBox(width: AppSizes.xs),
                  Icon(
                    _expanded ? Icons.expand_less : Icons.expand_more,
                    size: 16,
                    color: AppColors.textTertiary,
                  ),
                ],
              ),
            ),
          ),
          // 편집 영역
          if (_expanded) ...[
            const Divider(color: AppColors.border, height: 1),
            _PostEditor(post: widget.post),
          ],
        ],
      ),
    );
  }

  Future<void> _delete() async {
    final ok = await AppDialog.showConfirm(
      context,
      message: '"${widget.post.title}" 게시글을 삭제하시겠습니까?',
      confirmLabel: '삭제',
    );
    if (!ok || !mounted) return;
    await ref.read(galleryProvider.notifier).removePost(widget.post.id);
    if (mounted) {
      AppNotification.show(context, '게시글이 삭제되었습니다.', type: NotificationType.success);
    }
  }
}

class _PostEditor extends ConsumerStatefulWidget {
  final Post post;
  const _PostEditor({required this.post});

  @override
  ConsumerState<_PostEditor> createState() => _PostEditorState();
}

class _PostEditorState extends ConsumerState<_PostEditor> {
  late TextEditingController _titleCtrl;

  @override
  void initState() {
    super.initState();
    _titleCtrl = TextEditingController(text: widget.post.title);
  }

  @override
  void dispose() {
    _titleCtrl.dispose();
    super.dispose();
  }

  Post get _post => widget.post;

  Future<void> _save(Post updated) async {
    await ref.read(galleryProvider.notifier).updatePost(updated);
  }

  Future<void> _pickCover() async {
    final base64 = await ImagePickerUtil.pickImageAsBase64();
    if (base64 == null) return;
    await _save(_post.copyWith(coverImageBase64: base64));
    if (mounted) {
      AppNotification.show(context, '커버 이미지가 설정되었습니다.', type: NotificationType.success);
    }
  }

  Future<void> _addTextSection() async {
    final section = PostSection(
      id: const Uuid().v4(),
      type: PostSectionType.text,
      text: '',
      order: _post.sections.length,
    );
    await _save(_post.copyWith(sections: [..._post.sections, section]));
  }

  Future<void> _addImageSection() async {
    final base64 = await ImagePickerUtil.pickImageAsBase64();
    if (base64 == null) return;
    final section = PostSection(
      id: const Uuid().v4(),
      type: PostSectionType.image,
      imageBase64: base64,
      order: _post.sections.length,
    );
    await _save(_post.copyWith(sections: [..._post.sections, section]));
    if (mounted) {
      AppNotification.show(context, '이미지 섹션이 추가되었습니다.', type: NotificationType.success);
    }
  }

  @override
  Widget build(BuildContext context) {
    final sections = [..._post.sections]..sort((a, b) => a.order.compareTo(b.order));

    return Padding(
      padding: const EdgeInsets.all(AppSizes.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 제목
          Text('제목', style: AppTextStyles.caption),
          const SizedBox(height: AppSizes.xs),
          TextField(
            controller: _titleCtrl,
            style: AppTextStyles.bodySecondary,
            decoration: _inputDecoration('게시글 제목'),
            onChanged: (_) => _save(_post.copyWith(title: _titleCtrl.text)),
          ),
          const SizedBox(height: AppSizes.md),
          // 커버 이미지
          Text('커버 이미지', style: AppTextStyles.caption),
          const SizedBox(height: AppSizes.xs),
          GestureDetector(
            onTap: _pickCover,
            child: Container(
              width: double.infinity,
              height: 80,
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(AppSizes.radiusSm),
                border: Border.all(color: AppColors.border),
              ),
              clipBehavior: Clip.antiAlias,
              child: _post.coverImageBase64 != null && _post.coverImageBase64!.isNotEmpty
                  ? Image.memory(
                      base64Decode(_post.coverImageBase64!),
                      fit: BoxFit.cover,
                    )
                  : Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.add_photo_alternate_outlined,
                            size: 24, color: AppColors.textTertiary),
                        Text('커버 이미지 선택', style: AppTextStyles.caption),
                      ],
                    ),
            ),
          ),
          const SizedBox(height: AppSizes.lg),
          // 섹션 목록
          Text('콘텐츠 섹션', style: AppTextStyles.caption),
          const SizedBox(height: AppSizes.xs),
          if (sections.isNotEmpty)
            ReorderableListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: sections.length,
              onReorder: (oldIndex, newIndex) {
                if (oldIndex < newIndex) newIndex -= 1;
                final updated = [...sections];
                final item = updated.removeAt(oldIndex);
                updated.insert(newIndex, item);
                final reordered = [
                  for (int i = 0; i < updated.length; i++) updated[i].copyWith(order: i),
                ];
                _save(_post.copyWith(sections: reordered));
              },
              itemBuilder: (_, i) => _SectionTile(
                key: ValueKey(sections[i].id),
                section: sections[i],
                post: _post,
                onUpdate: _save,
              ),
            ),
          const SizedBox(height: AppSizes.sm),
          // 섹션 추가 버튼
          Row(
            children: [
              Expanded(
                child: _AddSectionButton(
                  label: '텍스트 추가',
                  icon: Icons.text_fields,
                  onTap: _addTextSection,
                ),
              ),
              const SizedBox(width: AppSizes.sm),
              Expanded(
                child: _AddSectionButton(
                  label: '이미지 추가',
                  icon: Icons.image_outlined,
                  onTap: _addImageSection,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  InputDecoration _inputDecoration(String hint) => InputDecoration(
        hintText: hint,
        hintStyle: AppTextStyles.caption,
        filled: true,
        fillColor: AppColors.surface,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppSizes.radiusSm),
          borderSide: const BorderSide(color: AppColors.border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppSizes.radiusSm),
          borderSide: const BorderSide(color: AppColors.border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppSizes.radiusSm),
          borderSide: const BorderSide(color: AppColors.accent),
        ),
        contentPadding: const EdgeInsets.all(AppSizes.sm),
      );
}

class _SectionTile extends ConsumerStatefulWidget {
  final PostSection section;
  final Post post;
  final Future<void> Function(Post) onUpdate;

  const _SectionTile({
    super.key,
    required this.section,
    required this.post,
    required this.onUpdate,
  });

  @override
  ConsumerState<_SectionTile> createState() => _SectionTileState();
}

class _SectionTileState extends ConsumerState<_SectionTile> {
  late TextEditingController _textCtrl;

  @override
  void initState() {
    super.initState();
    _textCtrl = TextEditingController(text: widget.section.text ?? '');
  }

  @override
  void dispose() {
    _textCtrl.dispose();
    super.dispose();
  }

  Future<void> _updateSection(PostSection updated) async {
    final sections = widget.post.sections
        .map((s) => s.id == updated.id ? updated : s)
        .toList();
    await widget.onUpdate(widget.post.copyWith(sections: sections));
  }

  Future<void> _delete() async {
    final sections =
        widget.post.sections.where((s) => s.id != widget.section.id).toList();
    await widget.onUpdate(widget.post.copyWith(sections: sections));
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: AppSizes.xs),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppSizes.radiusSm),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          const Padding(
            padding: EdgeInsets.all(AppSizes.sm),
            child: Icon(Icons.drag_handle, size: 16, color: AppColors.textTertiary),
          ),
          Expanded(
            child: widget.section.type == PostSectionType.text
                ? TextField(
                    controller: _textCtrl,
                    style: AppTextStyles.caption.copyWith(color: AppColors.textPrimary),
                    maxLines: 3,
                    decoration: const InputDecoration(
                      hintText: '텍스트를 입력하세요',
                      border: InputBorder.none,
                      contentPadding: EdgeInsets.symmetric(vertical: AppSizes.sm),
                    ),
                    onChanged: (_) => _updateSection(
                      widget.section.copyWith(text: _textCtrl.text),
                    ),
                  )
                : Padding(
                    padding: const EdgeInsets.symmetric(vertical: AppSizes.sm),
                    child: widget.section.imageBase64 != null &&
                            widget.section.imageBase64!.isNotEmpty
                        ? ClipRRect(
                            borderRadius: BorderRadius.circular(4),
                            child: Image.memory(
                              base64Decode(widget.section.imageBase64!),
                              height: 60,
                              fit: BoxFit.cover,
                            ),
                          )
                        : Text('이미지 없음', style: AppTextStyles.caption),
                  ),
          ),
          IconButton(
            icon: const Icon(Icons.delete_outline, size: 14, color: AppColors.error),
            onPressed: _delete,
            splashRadius: 12,
            padding: const EdgeInsets.all(AppSizes.sm),
            constraints: const BoxConstraints(),
          ),
        ],
      ),
    );
  }
}

class _AddSectionButton extends StatelessWidget {
  final String label;
  final IconData icon;
  final VoidCallback onTap;

  const _AddSectionButton({required this.label, required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: AppSizes.sm),
        decoration: BoxDecoration(
          border: Border.all(color: AppColors.border),
          borderRadius: BorderRadius.circular(AppSizes.radiusSm),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 14, color: AppColors.textTertiary),
            const SizedBox(width: AppSizes.xs),
            Text(label, style: AppTextStyles.caption),
          ],
        ),
      ),
    );
  }
}

class _AddPostButton extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return GestureDetector(
      onTap: () => _addPost(context, ref),
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSizes.md,
          vertical: AppSizes.sm,
        ),
        decoration: BoxDecoration(
          color: AppColors.accent,
          borderRadius: BorderRadius.circular(AppSizes.radiusSm),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.add, size: 16, color: AppColors.background),
            const SizedBox(width: AppSizes.xs),
            Text(
              '게시글 추가',
              style: AppTextStyles.caption.copyWith(color: AppColors.background),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _addPost(BuildContext context, WidgetRef ref) async {
    final posts = ref.read(galleryProvider).value ?? [];
    final post = Post(
      id: const Uuid().v4(),
      title: '새 게시글',
      order: posts.length,
      createdAt: DateTime.now(),
    );
    await ref.read(galleryProvider.notifier).addPost(post);
    if (context.mounted) {
      AppNotification.show(context, '게시글이 추가되었습니다.', type: NotificationType.success);
    }
  }
}
