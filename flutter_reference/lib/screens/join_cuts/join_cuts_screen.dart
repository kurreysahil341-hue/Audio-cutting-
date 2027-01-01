import 'package:flutter/material.dart';
import '../../i18n/app_strings.dart';
import '../../services/audio_processing_service.dart';
import '../../services/my_cuts_repository.dart';
import '../../theme/app_theme.dart';
import '../../utils/format_utils.dart';
import '../../widgets/app_top_header.dart';
import '../../widgets/dialogs.dart';
import 'join_preview_screen.dart';

class JoinCutsScreen extends StatefulWidget {
  final bool isHindi;
  final List<SavedCutClip> availableClips;
  final List<SavedCutClip> selectedClips;
  final String saveLocationId;
  final String? playingPath;
  final ValueChanged<String> onTogglePlayPath;
  final ValueChanged<List<SavedCutClip>> onClipsChanged;
  final VoidCallback onMergedSaved;

  const JoinCutsScreen({
    super.key,
    required this.isHindi,
    required this.availableClips,
    required this.selectedClips,
    required this.saveLocationId,
    required this.playingPath,
    required this.onTogglePlayPath,
    required this.onClipsChanged,
    required this.onMergedSaved,
  });

  @override
  State<JoinCutsScreen> createState() => _JoinCutsScreenState();
}

class _JoinCutsScreenState extends State<JoinCutsScreen> {
  final AudioProcessingService _processor = AudioProcessingService();
  bool _merging = false;

  void _moveItem(int index, int delta) {
    final target = index + delta;
    if (target < 0 || target >= widget.selectedClips.length) return;
    final next = List<SavedCutClip>.from(widget.selectedClips);
    final moved = next.removeAt(index);
    next.insert(target, moved);
    widget.onClipsChanged(next);
  }

  void _removeAt(int index) {
    final next = List<SavedCutClip>.from(widget.selectedClips);
    next.removeAt(index);
    widget.onClipsChanged(next);
  }

  Future<void> _openClipPicker() async {
    final s = AppStrings(widget.isHindi);
    final palette = AppPalette.of(context);
    final currentPaths = widget.selectedClips.map((c) => c.filePath).toSet();

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: palette.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setSheetState) {
            return SafeArea(
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  maxHeight: MediaQuery.of(ctx).size.height * 0.72,
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const SizedBox(height: 12),
                    Container(
                      width: 44,
                      height: 5,
                      decoration: BoxDecoration(
                        color: palette.divider,
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            s.pickClipsBtn,
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w800,
                              color: palette.ink,
                            ),
                          ),
                          TextButton(
                            onPressed: () => Navigator.pop(ctx),
                            child: Text(s.doneBtn),
                          ),
                        ],
                      ),
                    ),
                    if (widget.availableClips.isEmpty)
                      Padding(
                        padding: const EdgeInsets.all(28),
                        child: Text(
                          s.emptyCutsTitle,
                          style: TextStyle(color: palette.muted),
                        ),
                      )
                    else
                      Flexible(
                        child: ListView.builder(
                          shrinkWrap: true,
                          padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
                          itemCount: widget.availableClips.length,
                          itemBuilder: (_, idx) {
                            final clip = widget.availableClips[idx];
                            final checked = currentPaths.contains(clip.filePath);
                            return CheckboxListTile(
                              value: checked,
                              activeColor: palette.primary,
                              title: Text(
                                clip.name,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(fontWeight: FontWeight.w700),
                              ),
                              subtitle: Text(
                                '${clip.format} · ${formatBytes(clip.sizeBytes)}',
                              ),
                              onChanged: (_) {
                                final next =
                                    List<SavedCutClip>.from(widget.selectedClips);
                                if (checked) {
                                  currentPaths.remove(clip.filePath);
                                  next.removeWhere(
                                    (c) => c.filePath == clip.filePath,
                                  );
                                } else {
                                  currentPaths.add(clip.filePath);
                                  next.add(clip);
                                }
                                widget.onClipsChanged(next);
                                setSheetState(() {});
                              },
                            );
                          },
                        ),
                      ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  Future<void> _mergeDirect() async {
    final s = AppStrings(widget.isHindi);
    if (widget.selectedClips.length < 2) {
      showAppToast(context, s.joinNeedTwoError, isError: true);
      return;
    }

    final customName = await showAppNameDialog(
      context,
      title: s.joinedNameTitle,
      initialValue: 'Joined_Ringtone_Mix',
      saveLabel: s.saveBtn,
      cancelLabel: s.cancelBtn,
    );
    if (customName == null || !mounted) return;

    setState(() => _merging = true);
    try {
      await _processor.joinClips(
        clipPaths: widget.selectedClips.map((c) => c.filePath).toList(),
        customBaseName: customName,
        locationId: widget.saveLocationId,
      );
      widget.onMergedSaved();
      if (!mounted) return;
      showAppToast(context, s.joinSuccess);
    } on AudioProcessException catch (e) {
      if (!mounted) return;
      showAppToast(context, e.message, isError: true);
    } finally {
      if (mounted) setState(() => _merging = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = AppStrings(widget.isHindi);
    final palette = AppPalette.of(context);
    final clips = widget.selectedClips;

    return Column(
      children: [
        AppTopHeader(
          title: s.joinCutsTitle,
          subtitle: s.joinCutsSubtitle,
          showBack: false,
          trailing: IconButton(
            onPressed: _openClipPicker,
            tooltip: s.addMoreClips,
            icon: Icon(Icons.playlist_add_rounded, color: palette.primaryInk),
          ),
        ),
        Expanded(
          child: clips.isEmpty
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(28),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 68,
                          height: 68,
                          decoration: BoxDecoration(
                            color: palette.iconBgPurple,
                            borderRadius: BorderRadius.circular(22),
                          ),
                          child: Icon(
                            Icons.layers_rounded,
                            size: 34,
                            color: palette.primaryInk,
                          ),
                        ),
                        const SizedBox(height: 16),
                        Text(
                          s.joinEmptyTitle,
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w800,
                            color: palette.ink,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          s.joinEmptyDesc,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 13.5,
                            color: palette.muted,
                          ),
                        ),
                        const SizedBox(height: 18),
                        FilledButton.icon(
                          onPressed: _openClipPicker,
                          icon: const Icon(Icons.add_rounded),
                          label: Text(s.pickClipsBtn),
                        ),
                      ],
                    ),
                  ),
                )
              : ReorderableListView.builder(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 20),
                  itemCount: clips.length,
                  onReorder: (oldIndex, newIndex) {
                    final next = List<SavedCutClip>.from(clips);
                    if (newIndex > oldIndex) newIndex -= 1;
                    final moved = next.removeAt(oldIndex);
                    next.insert(newIndex, moved);
                    widget.onClipsChanged(next);
                  },
                  itemBuilder: (context, index) {
                    final clip = clips[index];
                    final isPlaying = widget.playingPath == clip.filePath;
                    return Container(
                      key: ValueKey(clip.filePath),
                      margin: const EdgeInsets.only(bottom: 10),
                      decoration: BoxDecoration(
                        color: palette.surface,
                        borderRadius: BorderRadius.circular(22),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 8,
                        ),
                        child: Row(
                          children: [
                            Container(
                              width: 34,
                              height: 34,
                              decoration: BoxDecoration(
                                color: index.isOdd
                                    ? palette.iconBgPink
                                    : palette.iconBgPurple,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Center(
                                child: Text(
                                  (index + 1).toString().padLeft(2, '0'),
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w800,
                                    color: index.isOdd
                                        ? palette.secondaryInk
                                        : palette.primaryInk,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    clip.name,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w700,
                                      color: palette.ink,
                                    ),
                                  ),
                                  Text(
                                    '${clip.format} · ${formatBytes(clip.sizeBytes)}',
                                    style: TextStyle(
                                      fontSize: 11.5,
                                      color: palette.muted,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            IconButton(
                              onPressed: () =>
                                  widget.onTogglePlayPath(clip.filePath),
                              icon: Icon(
                                isPlaying
                                    ? Icons.pause_rounded
                                    : Icons.play_arrow_rounded,
                                color: palette.primaryInk,
                              ),
                            ),
                            IconButton(
                              onPressed:
                                  index > 0 ? () => _moveItem(index, -1) : null,
                              tooltip: s.moveUp,
                              icon: const Icon(Icons.arrow_upward_rounded, size: 18),
                            ),
                            IconButton(
                              onPressed: index < clips.length - 1
                                  ? () => _moveItem(index, 1)
                                  : null,
                              tooltip: s.moveDown,
                              icon: const Icon(
                                Icons.arrow_downward_rounded,
                                size: 18,
                              ),
                            ),
                            IconButton(
                              onPressed: () => _removeAt(index),
                              icon: Icon(
                                Icons.close_rounded,
                                color: palette.secondaryInk,
                                size: 19,
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
        ),
        if (clips.isNotEmpty)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 6, 16, 86),
            child: Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: clips.length >= 2
                        ? () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => JoinPreviewScreen(
                                  isHindi: widget.isHindi,
                                  clips: clips,
                                  saveLocationId: widget.saveLocationId,
                                  onMergedSaved: widget.onMergedSaved,
                                ),
                              ),
                            );
                          }
                        : null,
                    icon: const Icon(Icons.play_circle_outline_rounded, size: 18),
                    label: Text(
                      s.previewCombinedBtn,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: FilledButton.icon(
                    onPressed: _merging ? null : _mergeDirect,
                    icon: _merging
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : const Icon(Icons.save_rounded, size: 18),
                    label: Text(
                      _merging ? s.processingJoin : s.joinAndSaveBtn,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}
