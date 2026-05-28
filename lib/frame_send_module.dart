import 'package:flutter/material.dart';

import 'prototype_data.dart';
import 'prototype_widgets.dart';

class FrameSendModule {
  const FrameSendModule._();

  static Future<FrameSendResult?> open(
    BuildContext context,
    FrameSendRequest request,
  ) {
    return Navigator.of(context).push<FrameSendResult>(
      MaterialPageRoute(
        builder: (_) => FrameSendSettingsPage(request: request),
      ),
    );
  }
}

class FrameSendSettingsPage extends StatefulWidget {
  const FrameSendSettingsPage({super.key, required this.request});

  final FrameSendRequest request;

  @override
  State<FrameSendSettingsPage> createState() => _FrameSendSettingsPageState();
}

class _FrameSendSettingsPageState extends State<FrameSendSettingsPage> {
  final Set<String> _selectedFrameIds = {};
  SendPlaybackMode _mode = SendPlaybackMode.immediate;
  String _interval = '1天';
  String _order = '顺序播放';
  String _effect = '标准';
  String _fit = '智能铺满';
  bool _restoreAfterInterruption = true;

  @override
  Widget build(BuildContext context) {
    final request = widget.request;

    return Scaffold(
      appBar: AppBar(
        title: const Text('发送设置'),
        actions: [
          IconButton(
            tooltip: '预览',
            onPressed: _openFullscreenPreview,
            icon: const Icon(Icons.visibility_outlined),
          ),
        ],
      ),
      body: PrototypePhoneFrame(
        child: ListView(
          primary: false,
          controller: ScrollController(),
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 112),
          children: [
            _ContentSummary(request: request),
            const SizedBox(height: 12),
            _Section(
              title: '选择相框',
              trailing: Text(
                '可多选',
                style: TextStyle(color: Theme.of(context).colorScheme.primary),
              ),
              child: Column(
                children: [
                  for (final frame in sampleFrames) ...[
                    _FrameTargetTile(
                      key: Key('target-frame-${frame.id}'),
                      frame: frame,
                      selected: _selectedFrameIds.contains(frame.id),
                      onTap: () => _toggleFrame(frame.id),
                    ),
                    if (frame != sampleFrames.last)
                      const Divider(height: 1, indent: 64),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 12),
            _Section(
              title: '播放方式',
              child: Column(
                children: [
                  _ModeTile(
                    mode: SendPlaybackMode.immediate,
                    groupValue: _mode,
                    title: '立即播放',
                    subtitle: '作为临时插播任务，播放结束后恢复原内容',
                    icon: Icons.play_arrow_rounded,
                    onChanged: _setMode,
                  ),
                  _ModeTile(
                    mode: SendPlaybackMode.scheduled,
                    groupValue: _mode,
                    title: '定时播放',
                    subtitle: '到指定时间生成播放任务',
                    icon: Icons.schedule_rounded,
                    onChanged: _setMode,
                  ),
                  _ModeTile(
                    mode: SendPlaybackMode.playlist,
                    groupValue: _mode,
                    title: '加入播放列表',
                    subtitle: '追加到已有列表，或创建新播放列表',
                    icon: Icons.playlist_add_rounded,
                    onChanged: _setMode,
                  ),
                  if (request.contentType == SendContentType.album)
                    _ModeTile(
                      mode: SendPlaybackMode.albumLoop,
                      groupValue: _mode,
                      title: '设为相册轮播',
                      subtitle: '将相册作为长期内容源',
                      icon: Icons.repeat_rounded,
                      onChanged: _setMode,
                    ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            _Section(
              title: '播放设置',
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (_mode == SendPlaybackMode.scheduled)
                    const _SettingLine(
                      icon: Icons.event_available_rounded,
                      label: '执行时间',
                      value: '今天 20:30',
                    ),
                  if (_mode == SendPlaybackMode.playlist)
                    const _SettingLine(
                      icon: Icons.queue_music_rounded,
                      label: '播放列表',
                      value: '客厅相框 · 每日精选',
                    ),
                  if (_mode != SendPlaybackMode.playlist)
                    _ChoiceLine(
                      label: '刷新间隔',
                      values: const ['1小时', '6小时', '12小时', '1天', '1周'],
                      value: _interval,
                      onChanged: (value) => setState(() => _interval = value),
                    ),
                  if (request.itemCount > 1)
                    _ChoiceLine(
                      label: '播放顺序',
                      values: const ['顺序播放', '随机播放'],
                      value: _order,
                      onChanged: (value) => setState(() => _order = value),
                    ),
                  _ChoiceLine(
                    label: '画面适配',
                    values: const ['智能铺满', '完整显示', '居中裁剪'],
                    value: _fit,
                    onChanged: (value) => setState(() => _fit = value),
                  ),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    value: _restoreAfterInterruption,
                    title: const Text('插播后恢复原播放内容'),
                    subtitle: const Text('单图展示一个刷新间隔，多图播放一轮'),
                    onChanged: _mode == SendPlaybackMode.immediate
                        ? (value) =>
                              setState(() => _restoreAfterInterruption = value)
                        : null,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            _Section(
              title: '预览效果',
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  EInkPreview(colors: request.previewColors, label: _effect),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final value in ['标准', '鲜艳', '明亮', '对比', '风格', '灰阶'])
                        ChoiceChip(
                          label: Text(value),
                          selected: _effect == value,
                          onSelected: (_) => setState(() => _effect = value),
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 16),
          child: FilledButton(
            key: const Key('confirm-send'),
            onPressed: _confirmSend,
            child: const Text('确认发送'),
          ),
        ),
      ),
    );
  }

  void _toggleFrame(String frameId) {
    setState(() {
      if (_selectedFrameIds.contains(frameId)) {
        _selectedFrameIds.remove(frameId);
      } else {
        _selectedFrameIds.add(frameId);
      }
    });
  }

  void _setMode(SendPlaybackMode mode) {
    setState(() {
      _mode = mode;
    });
  }

  void _confirmSend() {
    if (_selectedFrameIds.isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('请选择至少一个目标相框')));
      return;
    }

    final names = sampleFrames
        .where((frame) => _selectedFrameIds.contains(frame.id))
        .map((frame) => frame.name)
        .toList();
    Navigator.of(context).pop(FrameSendResult(frameNames: names, mode: _mode));
  }

  void _openFullscreenPreview() {
    showDialog<void>(
      context: context,
      builder: (context) => Dialog.fullscreen(
        child: Scaffold(
          appBar: AppBar(title: const Text('墨水屏预览')),
          body: Center(
            child: Padding(
              padding: const EdgeInsets.all(28),
              child: EInkPreview(
                colors: widget.request.previewColors,
                label: _effect,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ContentSummary extends StatelessWidget {
  const _ContentSummary({required this.request});

  final FrameSendRequest request;

  @override
  Widget build(BuildContext context) {
    return SectionCard(
      child: Row(
        children: [
          SizedBox(
            width: 88,
            child: EInkPreview(colors: request.previewColors, compact: true),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  request.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  '${request.sourceApp} · ${request.typeLabel} · '
                  '${request.itemCount}项',
                  style: const TextStyle(color: Color(0xFF6B7280)),
                ),
                const SizedBox(height: 8),
                const StatusPill(
                  label: 'NAS 相框服务处理',
                  color: Color(0xFF2563EB),
                  icon: Icons.hub_rounded,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Section extends StatelessWidget {
  const _Section({required this.title, required this.child, this.trailing});

  final String title;
  final Widget child;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return SectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              ?trailing,
            ],
          ),
          const SizedBox(height: 12),
          child,
        ],
      ),
    );
  }
}

class _FrameTargetTile extends StatelessWidget {
  const _FrameTargetTile({
    super.key,
    required this.frame,
    required this.selected,
    required this.onTap,
  });

  final FrameDevice frame;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = connectionColor(frame.connection);

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 12),
        child: Row(
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: const Color(0xFFF3F4F6),
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Icon(Icons.tablet_mac_rounded),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    frame.name,
                    style: const TextStyle(fontWeight: FontWeight.w800),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${frame.home} / ${frame.room} · ${frame.currentSource}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Color(0xFF6B7280),
                      fontSize: 12,
                    ),
                  ),
                  const SizedBox(height: 6),
                  StatusPill(
                    label: frame.statusLabel,
                    color: color,
                    icon: frame.connection == FrameConnection.offline
                        ? Icons.cloud_off_rounded
                        : Icons.wifi_rounded,
                  ),
                ],
              ),
            ),
            Checkbox(value: selected, onChanged: (_) => onTap()),
          ],
        ),
      ),
    );
  }
}

class _ModeTile extends StatelessWidget {
  const _ModeTile({
    required this.mode,
    required this.groupValue,
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.onChanged,
  });

  final SendPlaybackMode mode;
  final SendPlaybackMode groupValue;
  final String title;
  final String subtitle;
  final IconData icon;
  final ValueChanged<SendPlaybackMode> onChanged;

  @override
  Widget build(BuildContext context) {
    final selected = mode == groupValue;

    return InkWell(
      onTap: () => onChanged(mode),
      borderRadius: BorderRadius.circular(8),
      child: Container(
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: selected
                ? Theme.of(context).colorScheme.primary
                : const Color(0xFFE5E7EB),
          ),
        ),
        child: Row(
          children: [
            Icon(
              icon,
              color: selected
                  ? Theme.of(context).colorScheme.primary
                  : const Color(0xFF6B7280),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(fontWeight: FontWeight.w800),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    subtitle,
                    style: const TextStyle(
                      color: Color(0xFF6B7280),
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
            Icon(
              selected
                  ? Icons.radio_button_checked_rounded
                  : Icons.radio_button_unchecked_rounded,
              color: selected
                  ? Theme.of(context).colorScheme.primary
                  : const Color(0xFF9CA3AF),
            ),
          ],
        ),
      ),
    );
  }
}

class _SettingLine extends StatelessWidget {
  const _SettingLine({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Icon(icon),
      title: Text(label),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(value, style: const TextStyle(color: Color(0xFF6B7280))),
          const Icon(Icons.chevron_right_rounded),
        ],
      ),
    );
  }
}

class _ChoiceLine extends StatelessWidget {
  const _ChoiceLine({
    required this.label,
    required this.values,
    required this.value,
    required this.onChanged,
  });

  final String label;
  final List<String> values;
  final String value;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: const TextStyle(fontWeight: FontWeight.w700)),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final item in values)
                ChoiceChip(
                  label: Text(item),
                  selected: value == item,
                  onSelected: (_) => onChanged(item),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
