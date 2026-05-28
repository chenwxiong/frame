import 'package:flutter/material.dart';

import 'album_screens.dart';
import 'smart_home_screens.dart';
import 'prototype_widgets.dart';

class NasHomeScreen extends StatelessWidget {
  const NasHomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final apps = [
      _SuiteEntry(
        key: const Key('suite-album'),
        icon: Icons.photo_library_rounded,
        label: '相册',
        color: const Color(0xFF0284C7),
        onTap: () => Navigator.of(
          context,
        ).push(MaterialPageRoute(builder: (_) => const AlbumScreen())),
      ),
      _SuiteEntry(
        key: const Key('suite-smart-home'),
        icon: Icons.lightbulb_rounded,
        label: '智能家居',
        color: const Color(0xFF0EA5E9),
        onTap: () => Navigator.of(
          context,
        ).push(MaterialPageRoute(builder: (_) => const SmartHomeScreen())),
      ),
      _SuiteEntry(
        key: const Key('suite-file-manager'),
        icon: Icons.folder_rounded,
        label: '文件管理器',
        color: const Color(0xFF2563EB),
      ),
      _SuiteEntry(
        key: const Key('suite-control'),
        icon: Icons.tune_rounded,
        label: '控制面板',
        color: const Color(0xFF64748B),
      ),
      _SuiteEntry(
        key: const Key('suite-storage'),
        icon: Icons.dns_rounded,
        label: '存储管理器',
        color: const Color(0xFF334155),
      ),
      _SuiteEntry(
        key: const Key('suite-app-center'),
        icon: Icons.apps_rounded,
        label: '应用中心',
        color: const Color(0xFFF97316),
      ),
      _SuiteEntry(
        key: const Key('suite-task'),
        icon: Icons.query_stats_rounded,
        label: '任务管理器',
        color: const Color(0xFF38BDF8),
      ),
      _SuiteEntry(
        key: const Key('suite-search'),
        icon: Icons.manage_search_rounded,
        label: '全局搜索',
        color: const Color(0xFF475569),
      ),
      _SuiteEntry(
        key: const Key('suite-music'),
        icon: Icons.music_note_rounded,
        label: '音乐',
        color: const Color(0xFF8B5CF6),
      ),
      _SuiteEntry(
        key: const Key('suite-sync'),
        icon: Icons.sync_rounded,
        label: '同步与备份',
        color: const Color(0xFF10B981),
      ),
      _SuiteEntry(
        key: const Key('suite-download'),
        icon: Icons.file_download_rounded,
        label: '下载中心',
        color: const Color(0xFF22C55E),
      ),
      _SuiteEntry(
        key: const Key('suite-all'),
        icon: Icons.grid_view_rounded,
        label: '全部',
        color: const Color(0xFF6366F1),
      ),
    ];

    return Scaffold(
      body: PrototypePhoneFrame(
        child: SafeArea(
          child: CustomScrollView(
            slivers: [
              SliverToBoxAdapter(child: _HomeHero()),
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
                sliver: SliverGrid.builder(
                  itemCount: apps.length,
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 4,
                    mainAxisExtent: 92,
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 10,
                  ),
                  itemBuilder: (context, index) => _SuiteButton(apps[index]),
                ),
              ),
              const SliverPadding(
                padding: EdgeInsets.fromLTRB(20, 0, 20, 24),
                sliver: SliverToBoxAdapter(child: _ResourceCard()),
              ),
              const SliverPadding(
                padding: EdgeInsets.fromLTRB(20, 0, 20, 32),
                sliver: SliverToBoxAdapter(child: _SystemCard()),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _HomeHero extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const CircleAvatar(
                radius: 22,
                backgroundColor: Color(0xFFDCFCE7),
                child: Icon(Icons.eco_rounded, color: Color(0xFF16A34A)),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.7),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                    child: Row(
                      children: [
                        Icon(Icons.search_rounded, color: Color(0xFF9CA3AF)),
                        SizedBox(width: 8),
                        Text(
                          '搜索全部',
                          style: TextStyle(color: Color(0xFF9CA3AF)),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              const Badge(
                label: Text('99+'),
                child: Icon(Icons.notifications_none_rounded, size: 28),
              ),
              const SizedBox(width: 12),
              const Icon(Icons.chat_bubble_outline_rounded, size: 28),
            ],
          ),
          const SizedBox(height: 34),
          Row(
            children: [
              const Expanded(
                child: Text(
                  'DXP4800-5032',
                  style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0,
                  ),
                ),
              ),
              Container(
                width: 92,
                height: 72,
                decoration: BoxDecoration(
                  color: const Color(0xFFE5E7EB),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: const Color(0xFFD1D5DB)),
                ),
                child: const Icon(Icons.storage_rounded, size: 42),
              ),
            ],
          ),
          const SizedBox(height: 8),
          const Row(
            children: [
              StatusPill(
                label: '局域网在线',
                color: Color(0xFF16A34A),
                icon: Icons.wifi_rounded,
              ),
              SizedBox(width: 8),
              StatusPill(
                label: '已安装相框服务',
                color: Color(0xFF2563EB),
                icon: Icons.widgets_rounded,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _SuiteEntry {
  const _SuiteEntry({
    required this.key,
    required this.icon,
    required this.label,
    required this.color,
    this.onTap,
  });

  final Key key;
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback? onTap;
}

class _SuiteButton extends StatelessWidget {
  const _SuiteButton(this.entry);

  final _SuiteEntry entry;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      key: entry.key,
      onTap: entry.onTap,
      borderRadius: BorderRadius.circular(8),
      child: Column(
        children: [
          Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(
              color: entry.color,
              borderRadius: BorderRadius.circular(8),
              boxShadow: [
                BoxShadow(
                  color: entry.color.withValues(alpha: 0.18),
                  blurRadius: 16,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: Icon(entry.icon, color: Colors.white, size: 30),
          ),
          const SizedBox(height: 8),
          Text(
            entry.label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }
}

class _ResourceCard extends StatelessWidget {
  const _ResourceCard();

  @override
  Widget build(BuildContext context) {
    return SectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Expanded(
                child: Text(
                  '设备资源监测',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
                ),
              ),
              Icon(Icons.chevron_right_rounded, color: Color(0xFF9CA3AF)),
            ],
          ),
          const SizedBox(height: 20),
          Row(
            children: const [
              Expanded(
                child: _RingMetric(label: 'CPU占用', value: '34%'),
              ),
              Expanded(
                child: _RingMetric(
                  label: 'RAM占用',
                  value: '24%',
                  color: Color(0xFF2563EB),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _RingMetric extends StatelessWidget {
  const _RingMetric({
    required this.label,
    required this.value,
    this.color = const Color(0xFF22C55E),
  });

  final String label;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        SizedBox.square(
          dimension: 74,
          child: Stack(
            fit: StackFit.expand,
            children: [
              CircularProgressIndicator(
                value: 0.72,
                strokeWidth: 8,
                backgroundColor: color.withValues(alpha: 0.08),
                color: color,
                strokeCap: StrokeCap.round,
              ),
              Center(
                child: Text(
                  value,
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        Text(label, style: const TextStyle(color: Color(0xFF6B7280))),
      ],
    );
  }
}

class _SystemCard extends StatelessWidget {
  const _SystemCard();

  @override
  Widget build(BuildContext context) {
    return SectionCard(
      child: Row(
        children: [
          const CircleAvatar(
            radius: 28,
            backgroundColor: Color(0xFF22C55E),
            child: Icon(Icons.check_rounded, color: Colors.white, size: 34),
          ),
          const SizedBox(width: 18),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '良好',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
                ),
                SizedBox(height: 4),
                Text('系统运转正常', style: TextStyle(color: Color(0xFF6B7280))),
              ],
            ),
          ),
          IconButton(
            onPressed: () {},
            icon: const Icon(Icons.chevron_right_rounded),
          ),
        ],
      ),
    );
  }
}
