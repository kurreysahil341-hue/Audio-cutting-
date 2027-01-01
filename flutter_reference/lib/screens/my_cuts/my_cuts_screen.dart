import 'package:flutter/material.dart';
import '../../i18n/app_strings.dart';
import '../../services/my_cuts_repository.dart';
import '../../theme/app_theme.dart';
import '../../utils/format_utils.dart';
import '../../widgets/app_top_header.dart';
import '../../widgets/audio_card.dart';
import '../../widgets/dialogs.dart';

class MyCutsScreen extends StatefulWidget {
  final bool isHindi;
  final List<SavedCutClip> clips;
  final bool isLoading;
  final String? playingPath;
  final VoidCallback onRefresh;
  final ValueChanged<String> onTogglePlayPath;
  final Future<void> Function(SavedCutClip clip, String newName) onRenameClip;
  final Future<void> Function(SavedCutClip clip) onDeleteClip;
  final ValueChanged<List<SavedCutClip>> onSendToJoin;
  final ValueChanged<SavedCutClip> onSetRingtone;
  final VoidCallback onGoCutAudio;

  const MyCutsScreen({
    super.key,
    required this.isHindi,
    required this.clips,
    required this.isLoading,
    required this.playingPath,
    required this.onRefresh,
    required this.onTogglePlayPath,
    required this.onRenameClip,
    required this.onDeleteClip,
    required this.onSendToJoin,
    required this.onSetRingtone,
    required this.onGoCutAudio,
  });

  @override
  State<MyCutsScreen> createState() => _MyCutsScreenState();
}

class _MyCutsScreenState extends State<MyCutsScreen> {
  final Set<String> _selectedPaths = {};

  @override
  void didUpdateWidget(covariant MyCutsScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    final valid = widget.clips.map((c) => c.filePath).toSet();
    _selectedPaths.removeWhere((p) => !valid.contains(p));
  }

  Future<void> _handleRename(SavedCutClip clip) async {
    final s = AppStrings(widget.isHindi);
    final newName = await showAppNameDialog(
      context,
      title: s.renameTitle,
      initialValue: clip.name,
      saveLabel: s.saveBtn,
      cancelLabel: s.cancelBtn,
    );
    if (newName == null || !mounted) return;
    await widget.onRenameClip(clip, newName);
  }

  Future<void> _handleDelete(SavedCutClip clip) async {
    final s = AppStrings(widget.isHindi);
    final confirmed = await showAppConfirmDialog(
      context,
      title: s.deleteConfirmTitle,
      message: '${s.deleteConfirmMessage}\n\n${clip.name}',
      confirmLabel: s.delete,
      cancelLabel: s.cancelBtn,
      destructive: true,
    );
    if (!confirmed || !mounted) return;
    _selectedPaths.remove(clip.filePath);
    await widget.onDeleteClip(clip);
  }

  @override
  Widget build(BuildContext context) {
    final s = AppStrings(widget.isHindi);
    final palette = AppPalette.of(context);
    final allSelected =
        widget.clips.isNotEmpty && _selectedPaths.length == widget.clips.length;

    return Column(
      children: [
        AppTopHeader(
          title: s.myCutsTitle,
          subtitle: '${widget.clips.length} ${s.clipsCount}',
          showBack: false,
        ),

        // Multi-select toolbar matching preview
        if (widget.clips.isNotEmpty && !widget.isLoading)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 10),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
              decoration: BoxDecoration(
                color: palette.surface,
                borderRadius: BorderRadius.circular(18),
              ),
              child: Wrap(
                spacing: 8,
                runSpacing: 8,
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      FilledButton.tonalIcon(
                        style: FilledButton.styleFrom(
                          backgroundColor: palette.navActiveBg,
                          foregroundColor: palette.primaryInk,
                          minimumSize: const Size(0, 38),
                          padding: const EdgeInsets.symmetric(horizontal: 12),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        onPressed: () {
                          setState(() {
                            if (allSelected) {
                              _selectedPaths.clear();
                            } else {
                              _selectedPaths.addAll(
                                widget.clips.map((c) => c.filePath),
                              );
                            }
                          });
                        },
                        icon: Icon(
                          allSelected
                              ? Icons.check_box_outline_blank_rounded
                              : Icons.check_box_rounded,
                          size: 18,
                        ),
                        label: Text(
                          allSelected ? s.clearSelection : s.selectAll,
                          style: const TextStyle(fontSize: 12),
                        ),
                      ),
                      if (_selectedPaths.isNotEmpty && !allSelected) ...[
                        const SizedBox(width: 6),
                        TextButton(
                          onPressed: () =>
                              setState(() => _selectedPaths.clear()),
                          child: Text(
                            s.clearSelection,
                            style: TextStyle(
                              fontSize: 12,
                              color: palette.muted,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                  if (_selectedPaths.isNotEmpty)
                    Text(
                      '${_selectedPaths.length} ${s.hi ? 'चुने गए' : 'selected'}',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: palette.primaryInk,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                ],
              ),
            ),
          ),

        Expanded(
          child: widget.isLoading
              ? const Center(child: CircularProgressIndicator())
              : widget.clips.isEmpty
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
                                color: palette.iconBgPink,
                                borderRadius: BorderRadius.circular(22),
                              ),
                              child: Icon(
                                Icons.folder_open_rounded,
                                size: 34,
                                color: palette.secondaryInk,
                              ),
                            ),
                            const SizedBox(height: 16),
                            Text(
                              s.emptyCutsTitle,
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w800,
                                color: palette.ink,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              s.emptyCutsDesc,
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 13.5,
                                color: palette.muted,
                              ),
                            ),
                            const SizedBox(height: 18),
                            FilledButton.icon(
                              onPressed: widget.onGoCutAudio,
                              icon: const Icon(Icons.content_cut_rounded),
                              label: Text(s.startCuttingBtn),
                            ),
                          ],
                        ),
                      ),
                    )
                  : RefreshIndicator(
                      onRefresh: () async => widget.onRefresh(),
                      child: ListView.separated(
                        padding: EdgeInsets.fromLTRB(
                          16,
                          4,
                          16,
                          _selectedPaths.length >= 2 ? 172 : 108,
                        ),
                        itemCount: widget.clips.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 10),
                        itemBuilder: (context, index) {
                          final clip = widget.clips[index];
                          final selected = _selectedPaths.contains(clip.filePath);
                          return AudioCard(
                            title: clip.name,
                            metadata:
                                '${clip.format} · ${formatBytes(clip.sizeBytes)}',
                            isPinkAccent: index.isOdd,
                            isPlaying: widget.playingPath == clip.filePath,
                            onTogglePlay: () =>
                                widget.onTogglePlayPath(clip.filePath),
                            onTap: () {
                              setState(() {
                                if (selected) {
                                  _selectedPaths.remove(clip.filePath);
                                } else {
                                  _selectedPaths.add(clip.filePath);
                                }
                              });
                            },
                            leadingPrefix: Checkbox(
                              value: selected,
                              activeColor: palette.primary,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(6),
                              ),
                              onChanged: (_) {
                                setState(() {
                                  if (selected) {
                                    _selectedPaths.remove(clip.filePath);
                                  } else {
                                    _selectedPaths.add(clip.filePath);
                                  }
                                });
                              },
                            ),
                            trailing: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                IconButton(
                                  onPressed: () => _handleRename(clip),
                                  tooltip: s.rename,
                                  constraints: const BoxConstraints(
                                    minWidth: 38,
                                    minHeight: 38,
                                  ),
                                  icon: Icon(
                                    Icons.edit_outlined,
                                    size: 19,
                                    color: palette.primaryInk,
                                  ),
                                ),
                                IconButton(
                                  onPressed: () => widget.onSetRingtone(clip),
                                  tooltip: s.setAsRingtoneBtn,
                                  constraints: const BoxConstraints(
                                    minWidth: 38,
                                    minHeight: 38,
                                  ),
                                  icon: Icon(
                                    Icons.notifications_active_outlined,
                                    size: 19,
                                    color: palette.muted,
                                  ),
                                ),
                                IconButton(
                                  onPressed: () => _handleDelete(clip),
                                  tooltip: s.delete,
                                  constraints: const BoxConstraints(
                                    minWidth: 38,
                                    minHeight: 38,
                                  ),
                                  icon: Icon(
                                    Icons.delete_outline_rounded,
                                    size: 19,
                                    color: palette.secondaryInk,
                                  ),
                                ),
                              ],
                            ),
                          );
                        },
                      ),
                    ),
        ),

        // Sticky Join Selected bar when 2+ clips selected
        if (_selectedPaths.length >= 2)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 6, 16, 86),
            child: SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                style: FilledButton.styleFrom(
                  backgroundColor: palette.secondary,
                ),
                onPressed: () {
                  final picked = widget.clips
                      .where((c) => _selectedPaths.contains(c.filePath))
                      .toList();
                  widget.onSendToJoin(picked);
                },
                icon: const Icon(Icons.layers_rounded),
                label: Text('${s.joinSelected} (${_selectedPaths.length})'),
              ),
            ),
          ),
      ],
    );
  }
}
