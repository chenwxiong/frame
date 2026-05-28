import 'package:flutter/material.dart';

import 'frame_send_module.dart';
import 'prototype_data.dart';
import 'prototype_widgets.dart';

class SmartHomeScreen extends StatefulWidget {
  const SmartHomeScreen({super.key});

  @override
  State<SmartHomeScreen> createState() => _SmartHomeScreenState();
}

class _SmartHomeScreenState extends State<SmartHomeScreen> {
  int _bottomIndex = 1;
  String _room = '全部';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('我的家'),
        leading: IconButton(
          tooltip: '关闭',
          onPressed: () => Navigator.of(context).pop(),
          icon: const Icon(Icons.close_rounded),
        ),
        actions: [
          IconButton(
            key: const Key('smart-home-add'),
            tooltip: '添加',
            onPressed: _showAddMenu,
            icon: const Icon(Icons.add_rounded),
          ),
          IconButton(
            tooltip: '更多',
            onPressed: () {},
            icon: const Icon(Icons.more_horiz_rounded),
          ),
        ],
      ),
      body: PrototypePhoneFrame(
        child: _bottomIndex == 1 ? _buildSmartHome() : _buildPlaceholder(),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _bottomIndex,
        onDestinationSelected: (value) => setState(() => _bottomIndex = value),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home_rounded),
            label: '首页',
          ),
          NavigationDestination(
            icon: Icon(Icons.lightbulb_outline_rounded),
            selectedIcon: Icon(Icons.lightbulb_rounded),
            label: '智能家居',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline_rounded),
            selectedIcon: Icon(Icons.person_rounded),
            label: '我的',
          ),
        ],
      ),
    );
  }

  Widget _buildSmartHome() {
    return CustomScrollView(
      primary: false,
      slivers: [
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 10, 20, 18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(
                  spacing: 10,
                  children: [
                    for (final room in ['全部', '客厅', '书房', '卧室'])
                      ChoiceChip(
                        label: Text(room),
                        selected: _room == room,
                        onSelected: (_) => setState(() => _room = room),
                      ),
                  ],
                ),
                const SizedBox(height: 14),
                const Row(
                  children: [
                    StatusPill(
                      label: '相框服务已启用',
                      color: Color(0xFF2563EB),
                      icon: Icons.widgets_rounded,
                    ),
                    SizedBox(width: 8),
                    StatusPill(
                      label: '可局域网发送',
                      color: Color(0xFF16A34A),
                      icon: Icons.wifi_rounded,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 32),
          sliver: SliverGrid.builder(
            itemCount: _filteredFrames.length,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              mainAxisExtent: 172,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
            ),
            itemBuilder: (context, index) {
              final frame = _filteredFrames[index];
              return _FrameDeviceCard(
                frame: frame,
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => FrameDashboardScreen(frame: frame),
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  List<FrameDevice> get _filteredFrames {
    if (_room == '全部') return sampleFrames;
    return sampleFrames.where((frame) => frame.room == _room).toList();
  }

  Widget _buildPlaceholder() {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            _bottomIndex == 0 ? Icons.home_rounded : Icons.person_rounded,
            size: 56,
            color: const Color(0xFF9CA3AF),
          ),
          const SizedBox(height: 12),
          Text(
            _bottomIndex == 0 ? 'NAS 首页' : '我的',
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
          ),
        ],
      ),
    );
  }

  void _showAddMenu() {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (sheetContext) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  '添加设备',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.w900),
                ),
                const SizedBox(height: 12),
                ListTile(
                  key: const Key('add-ugreen-device'),
                  leading: const Icon(Icons.add_link_rounded),
                  title: const Text('添加绿联设备'),
                  subtitle: const Text('统一账号、自动扫描或手动选择'),
                  onTap: () {
                    Navigator.of(sheetContext).pop();
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => const AccountDeviceScreen(),
                      ),
                    );
                  },
                ),
                ListTile(
                  leading: const Icon(Icons.hub_outlined),
                  title: const Text('添加三方设备'),
                  subtitle: const Text('Matter 设备配对'),
                  onTap: () {
                    Navigator.of(sheetContext).pop();
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => const MatterDevicePlaceholderScreen(),
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _FrameDeviceCard extends StatelessWidget {
  const _FrameDeviceCard({required this.frame, required this.onTap});

  final FrameDevice frame;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return SectionCard(
      padding: EdgeInsets.zero,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 42,
                    height: 42,
                    decoration: BoxDecoration(
                      color: const Color(0xFFF3F4F6),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Icon(Icons.tablet_mac_rounded),
                  ),
                  const Spacer(),
                  Icon(
                    frame.connection == FrameConnection.offline
                        ? Icons.power_settings_new_rounded
                        : Icons.wifi_rounded,
                    color: connectionColor(frame.connection),
                  ),
                ],
              ),
              const Spacer(),
              Text(
                frame.name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w900,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                '${frame.room} · ${frame.statusLabel} · ${frame.battery}%',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(color: Color(0xFF6B7280)),
              ),
              const SizedBox(height: 8),
              LinearProgressIndicator(
                value: frame.battery / 100,
                minHeight: 5,
                borderRadius: BorderRadius.circular(999),
                color: frame.battery < 10
                    ? const Color(0xFFEF4444)
                    : const Color(0xFF16A34A),
                backgroundColor: const Color(0xFFE5E7EB),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class AccountDeviceScreen extends StatelessWidget {
  const AccountDeviceScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('添加我的绿联设备')),
      body: PrototypePhoneFrame(
        child: ListView.separated(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
          itemCount: pendingDevices.length + 1,
          separatorBuilder: (context, index) => const SizedBox(height: 12),
          itemBuilder: (context, index) {
            if (index == pendingDevices.length) {
              return TextButton.icon(
                onPressed: () => Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => const BleScanScreen()),
                ),
                icon: const Icon(Icons.radar_rounded),
                label: const Text('未找到设备？手动添加'),
              );
            }

            final device = pendingDevices[index];
            return SectionCard(
              child: Row(
                children: [
                  Container(
                    width: 52,
                    height: 52,
                    decoration: BoxDecoration(
                      color: const Color(0xFFF3F4F6),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Icon(
                      device.type == '相框'
                          ? Icons.tablet_mac_rounded
                          : Icons.videocam_rounded,
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          device.name,
                          style: const TextStyle(
                            fontWeight: FontWeight.w800,
                            fontSize: 16,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'IP：${device.ip}\nMAC：${device.mac}',
                          style: const TextStyle(
                            color: Color(0xFF6B7280),
                            height: 1.35,
                          ),
                        ),
                      ],
                    ),
                  ),
                  FilledButton.tonal(
                    key: index == 0 ? const Key('account-frame-add-0') : null,
                    onPressed: device.type == '相框'
                        ? () => Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) =>
                                  FrameSetupScreen(pendingDevice: device),
                            ),
                          )
                        : null,
                    child: const Text('添加'),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}

class BleScanScreen extends StatelessWidget {
  const BleScanScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('添加绿联设备'),
        actions: [
          IconButton(
            tooltip: '扫描',
            onPressed: () {},
            icon: const Icon(Icons.center_focus_strong_rounded),
          ),
        ],
      ),
      body: PrototypePhoneFrame(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 24, 20, 32),
          children: [
            SizedBox.square(
              dimension: 250,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  for (final size in [240.0, 172.0, 104.0])
                    Container(
                      width: size,
                      height: size,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: const Color(0xFFEFF6FF).withValues(alpha: 0.7),
                      ),
                    ),
                  const CircleAvatar(
                    radius: 48,
                    backgroundColor: Colors.white,
                    child: Icon(Icons.search_rounded, size: 42),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),
            const Center(
              child: Text(
                '手机尽量靠近需要添加的设备',
                style: TextStyle(fontWeight: FontWeight.w800),
              ),
            ),
            const SizedBox(height: 6),
            const Center(
              child: Text(
                '持续搜索中...',
                style: TextStyle(color: Color(0xFF9CA3AF)),
              ),
            ),
            const SizedBox(height: 28),
            const Text(
              '绿联设备',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900),
            ),
            const SizedBox(height: 12),
            GridView.count(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisCount: 2,
              mainAxisSpacing: 12,
              crossAxisSpacing: 12,
              childAspectRatio: 2.1,
              children: [
                _DeviceTypeTile(
                  icon: Icons.tablet_mac_rounded,
                  label: '相框',
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) =>
                          FrameSetupScreen(pendingDevice: pendingDevices.first),
                    ),
                  ),
                ),
                const _DeviceTypeTile(
                  icon: Icons.camera_alt_rounded,
                  label: '摄像机',
                ),
                const _DeviceTypeTile(
                  icon: Icons.sensors_rounded,
                  label: '传感器',
                ),
                const _DeviceTypeTile(
                  icon: Icons.more_horiz_rounded,
                  label: '其他',
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _DeviceTypeTile extends StatelessWidget {
  const _DeviceTypeTile({required this.icon, required this.label, this.onTap});

  final IconData icon;
  final String label;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return SectionCard(
      padding: EdgeInsets.zero,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: Theme.of(context).colorScheme.primary),
            const SizedBox(width: 8),
            Text(label, style: const TextStyle(fontWeight: FontWeight.w800)),
          ],
        ),
      ),
    );
  }
}

class FrameSetupScreen extends StatefulWidget {
  const FrameSetupScreen({super.key, required this.pendingDevice});

  final PendingDevice pendingDevice;

  @override
  State<FrameSetupScreen> createState() => _FrameSetupScreenState();
}

class _FrameSetupScreenState extends State<FrameSetupScreen> {
  String _room = '客厅';

  @override
  Widget build(BuildContext context) {
    final device = widget.pendingDevice;

    return Scaffold(
      appBar: AppBar(title: const Text('相框设置')),
      body: PrototypePhoneFrame(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 112),
          children: [
            const EInkPreview(
              colors: [Color(0xFFD1D5DB), Color(0xFFF9FAFB)],
              label: '待绑定',
            ),
            const SizedBox(height: 22),
            Center(
              child: Column(
                children: [
                  Text(
                    device.name,
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'IP：${device.ip}  MAC：${device.mac}',
                    style: const TextStyle(color: Color(0xFF6B7280)),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            SectionCard(
              padding: EdgeInsets.zero,
              child: Column(
                children: [
                  const ListTile(
                    title: Text('设备信息'),
                    trailing: Icon(Icons.chevron_right_rounded),
                  ),
                  const Divider(height: 1),
                  ListTile(
                    title: const Text('设备位置'),
                    trailing: DropdownButtonHideUnderline(
                      child: DropdownButton<String>(
                        value: _room,
                        items: const [
                          DropdownMenuItem(value: '客厅', child: Text('客厅')),
                          DropdownMenuItem(value: '书房', child: Text('书房')),
                          DropdownMenuItem(value: '卧室', child: Text('卧室')),
                        ],
                        onChanged: (value) {
                          if (value != null) setState(() => _room = value);
                        },
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: SafeArea(
        child: PrototypePhoneFrame(
          expandHeight: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 10, 20, 16),
            child: FilledButton(
              onPressed: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('${device.name} 已添加到 $_room')),
                );
                Navigator.of(context).pop();
              },
              child: const Text('添加'),
            ),
          ),
        ),
      ),
    );
  }
}

class FrameDashboardScreen extends StatelessWidget {
  const FrameDashboardScreen({super.key, required this.frame});

  final FrameDevice frame;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Column(
          children: [
            Text(frame.name),
            const SizedBox(height: 2),
            Text(
              '${frame.battery}% · ${frame.statusLabel}',
              style: const TextStyle(
                color: Color(0xFF6B7280),
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: '设置',
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) => FrameSettingsScreen(frame: frame),
              ),
            ),
            icon: const Icon(Icons.settings_rounded),
          ),
        ],
      ),
      body: PrototypePhoneFrame(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
          children: [
            EInkPreview(colors: frame.previewColors, label: '正在展示'),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: FilledButton.tonalIcon(
                    onPressed: () => _sendFromSmartHome(context),
                    icon: const Icon(Icons.add_photo_alternate_rounded),
                    label: const Text('发送照片'),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: FilledButton.tonalIcon(
                    onPressed: () {},
                    icon: const Icon(Icons.refresh_rounded),
                    label: const Text('刷新状态'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            SectionCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Row(
                    children: [
                      Icon(Icons.schedule_rounded),
                      SizedBox(width: 8),
                      Text(
                        '计划',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                      Spacer(),
                      Text(
                        '共 5 张 · 含定时',
                        style: TextStyle(color: Color(0xFF9CA3AF)),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  for (final item in _timelineItems) _TimelineRow(item: item),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _sendFromSmartHome(BuildContext context) async {
    final messenger = ScaffoldMessenger.of(context);
    final result = await FrameSendModule.open(
      context,
      FrameSendRequest(
        sourceApp: '智能家居套件',
        contentType: SendContentType.photoSet,
        title: '从相框主页选择照片',
        itemCount: 3,
        previewColors: frame.previewColors,
      ),
    );
    if (result == null) return;
    messenger.showSnackBar(const SnackBar(content: Text('照片发送成功，点击前往查看')));
  }
}

const _timelineItems = [
  _TimelineItem('15:30', '正在展示', [Color(0xFF111827), Color(0xFFE5E7EB)]),
  _TimelineItem('15:45', '待播放', [Color(0xFF374151), Color(0xFFF9FAFB)]),
  _TimelineItem('16:10', '待播放', [Color(0xFF6B7280), Color(0xFFD1D5DB)]),
  _TimelineItem('2026-05-22 09:00', '定时', [
    Color(0xFF334155),
    Color(0xFFCBD5E1),
  ]),
];

class _TimelineItem {
  const _TimelineItem(this.time, this.label, this.colors);

  final String time;
  final String label;
  final List<Color> colors;
}

class _TimelineRow extends StatelessWidget {
  const _TimelineRow({required this.item});

  final _TimelineItem item;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 82,
            child: Text(
              item.time,
              style: const TextStyle(fontWeight: FontWeight.w800),
            ),
          ),
          Column(
            children: [
              Container(
                width: 14,
                height: 14,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: item.label == '正在展示'
                      ? Theme.of(context).colorScheme.primary
                      : const Color(0xFFD1D5DB),
                ),
              ),
              Container(width: 2, height: 66, color: const Color(0xFFE5E7EB)),
            ],
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Row(
              children: [
                SizedBox(
                  width: 110,
                  height: 70,
                  child: PhotoTile(
                    colors: item.colors,
                    title: item.label,
                    showInk: true,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    item.label == '定时' ? '定时任务' : _frameSourceLabel(item),
                    style: const TextStyle(color: Color(0xFF6B7280)),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

String _frameSourceLabel(_TimelineItem item) {
  return item.label == '正在展示' ? 'NOW' : '待下次唤醒';
}

class FrameSettingsScreen extends StatelessWidget {
  const FrameSettingsScreen({super.key, required this.frame});

  final FrameDevice frame;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('设备设置')),
      body: PrototypePhoneFrame(
        child: ListView(
          padding: const EdgeInsets.only(bottom: 32),
          children: [
            _SettingsGroup(
              title: '设备信息',
              rows: [
                _SettingsRow('设备名称', frame.name),
                const _SettingsRow('序列号（SN）', 'SN1234567890'),
                const _SettingsRow('MAC 地址', 'AA:BB:CC:DD:EE:01'),
                const _SettingsRow('屏幕尺寸', '10.3 英寸'),
              ],
            ),
            const _SettingsGroup(
              title: '网络与展示',
              rows: [
                _SettingsRow('Wi-Fi 网络', 'UGREEN-5G'),
                _SettingsRow('展示方向', '横屏摆放'),
                _SettingsRow('相册自动适配', '智能铺满', subtitle: '轮播与下发照片的默认画幅策略'),
                _SettingsRow('唤醒间隔', '1 天'),
                _SettingsRow('夜间设置', '22:00-07:00'),
              ],
            ),
            const _SettingsGroup(
              title: '维护',
              rows: [
                _SettingsRow('固件升级', 'v1.2.3 可更新'),
                _SettingsRow('恢复出厂设置', ''),
                _SettingsRow('解除绑定', ''),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _SettingsGroup extends StatelessWidget {
  const _SettingsGroup({required this.title, required this.rows});

  final String title;
  final List<_SettingsRow> rows;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Text(
              title,
              style: const TextStyle(
                color: Color(0xFF9CA3AF),
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
          Card(
            shape: const RoundedRectangleBorder(),
            child: Column(
              children: [
                for (var index = 0; index < rows.length; index++) ...[
                  rows[index],
                  if (index != rows.length - 1) const Divider(height: 1),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SettingsRow extends StatelessWidget {
  const _SettingsRow(this.label, this.value, {this.subtitle});

  final String label;
  final String value;
  final String? subtitle;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      title: Text(label),
      subtitle: subtitle == null ? null : Text(subtitle!),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (value.isNotEmpty)
            Text(value, style: const TextStyle(color: Color(0xFF6B7280))),
          const Icon(Icons.chevron_right_rounded),
        ],
      ),
    );
  }
}

class MatterDevicePlaceholderScreen extends StatelessWidget {
  const MatterDevicePlaceholderScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('添加三方设备')),
      body: const Center(child: Text('Matter 设备配对')),
    );
  }
}
