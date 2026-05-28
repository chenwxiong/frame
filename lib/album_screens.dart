import 'package:flutter/material.dart';

import 'frame_send_module.dart';
import 'prototype_data.dart';
import 'prototype_widgets.dart';

class AlbumScreen extends StatefulWidget {
  const AlbumScreen({super.key});

  @override
  State<AlbumScreen> createState() => _AlbumScreenState();
}

class _AlbumScreenState extends State<AlbumScreen> {
  int _tabIndex = 0;
  final Set<String> _selectedPhotoIds = {};

  bool get _selectionMode => _selectedPhotoIds.isNotEmpty;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_tabIndex == 2 ? '相册' : '图库'),
        actions: [
          IconButton(
            tooltip: '搜索',
            onPressed: () {},
            icon: const Icon(Icons.search_rounded),
          ),
          IconButton(
            tooltip: _selectionMode ? '取消选择' : '选择',
            onPressed: _toggleSelectionMode,
            icon: Icon(
              _selectionMode
                  ? Icons.close_rounded
                  : Icons.check_circle_outline_rounded,
            ),
          ),
        ],
      ),
      body: PrototypePhoneFrame(child: _buildCurrentTab()),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tabIndex,
        onDestinationSelected: (value) {
          setState(() {
            _tabIndex = value;
            _selectedPhotoIds.clear();
          });
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.image_outlined),
            selectedIcon: Icon(Icons.image_rounded),
            label: '图库',
          ),
          NavigationDestination(
            icon: Icon(Icons.auto_awesome_outlined),
            selectedIcon: Icon(Icons.auto_awesome_rounded),
            label: '智能分类',
          ),
          NavigationDestination(
            icon: Icon(Icons.photo_album_outlined),
            selectedIcon: Icon(Icons.photo_album_rounded),
            label: '相册',
          ),
          NavigationDestination(
            icon: Icon(Icons.settings_outlined),
            selectedIcon: Icon(Icons.settings_rounded),
            label: '设置',
          ),
        ],
      ),
      floatingActionButton: _selectionMode
          ? FloatingActionButton.extended(
              onPressed: _showSelectedActionSheet,
              icon: const Icon(Icons.tablet_mac_rounded),
              label: Text('发送 ${_selectedPhotoIds.length} 张到相框'),
            )
          : null,
    );
  }

  Widget _buildCurrentTab() {
    return switch (_tabIndex) {
      0 => _buildPhotoLibrary(),
      1 => const _SmartClassifyPlaceholder(),
      2 => _AlbumListView(onSend: _sendAlbum),
      _ => const _AlbumSettingsView(),
    };
  }

  Widget _buildPhotoLibrary() {
    return ListView(
      primary: false,
      controller: ScrollController(),
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 10),
          child: Row(
            children: [
              const Expanded(
                child: Text(
                  '12,368个项目',
                  style: TextStyle(
                    color: Color(0xFF6B7280),
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              SegmentedButton<int>(
                segments: const [
                  ButtonSegment(value: 0, label: Text('日')),
                  ButtonSegment(value: 1, label: Text('月')),
                  ButtonSegment(value: 2, label: Text('年')),
                ],
                selected: const {0},
                onSelectionChanged: (_) {},
                showSelectedIcon: false,
              ),
            ],
          ),
        ),
        GridView.builder(
          primary: false,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 96),
          itemCount: samplePhotos.length,
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 3,
            crossAxisSpacing: 4,
            mainAxisSpacing: 4,
            mainAxisExtent: 126,
          ),
          itemBuilder: (context, index) {
            final photo = samplePhotos[index];
            final selected = _selectedPhotoIds.contains(photo.id);
            return _PhotoGridItem(
              photo: photo,
              selected: selected,
              moreKey: index == 0 ? const Key('album-more-first') : null,
              onTap: () {
                if (_selectionMode) {
                  _togglePhoto(photo.id);
                } else {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) =>
                          PhotoDetailScreen(photo: photo, onSend: _sendPhoto),
                    ),
                  );
                }
              },
              onLongPress: () => _togglePhoto(photo.id),
              onMore: () => _showPhotoActionSheet(photo),
            );
          },
        ),
      ],
    );
  }

  void _toggleSelectionMode() {
    setState(() {
      if (_selectionMode) {
        _selectedPhotoIds.clear();
      } else {
        _selectedPhotoIds.add(samplePhotos.first.id);
      }
    });
  }

  void _togglePhoto(String id) {
    setState(() {
      if (_selectedPhotoIds.contains(id)) {
        _selectedPhotoIds.remove(id);
      } else {
        _selectedPhotoIds.add(id);
      }
    });
  }

  void _showPhotoActionSheet(PhotoAsset photo) {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (sheetContext) => _AlbumActionSheet(
        title: photo.title,
        subtitle: '照片操作',
        onSend: () {
          Navigator.of(sheetContext).pop();
          _sendPhoto(photo);
        },
      ),
    );
  }

  void _showSelectedActionSheet() {
    final selected = samplePhotos
        .where((photo) => _selectedPhotoIds.contains(photo.id))
        .toList();
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (sheetContext) => _AlbumActionSheet(
        title: '已选择 ${selected.length} 张照片',
        subtitle: '照片操作',
        onSend: () {
          Navigator.of(sheetContext).pop();
          _sendPhotoSet(selected);
        },
      ),
    );
  }

  Future<void> _sendPhoto(PhotoAsset photo) async {
    final messenger = ScaffoldMessenger.of(context);
    final result = await FrameSendModule.open(
      context,
      FrameSendRequest(
        sourceApp: '相册套件',
        contentType: SendContentType.singlePhoto,
        title: photo.title,
        itemCount: 1,
        previewColors: photo.colors,
      ),
    );
    if (!mounted || result == null) return;
    messenger.showSnackBar(const SnackBar(content: Text('照片发送成功，点击前往查看')));
  }

  Future<void> _sendPhotoSet(List<PhotoAsset> photos) async {
    if (photos.isEmpty) return;
    final messenger = ScaffoldMessenger.of(context);
    final result = await FrameSendModule.open(
      context,
      FrameSendRequest(
        sourceApp: '相册套件',
        contentType: SendContentType.photoSet,
        title: '已选择 ${photos.length} 张照片',
        itemCount: photos.length,
        previewColors: photos.first.colors,
      ),
    );
    if (!mounted || result == null) return;
    setState(_selectedPhotoIds.clear);
    messenger.showSnackBar(const SnackBar(content: Text('照片发送成功，点击前往查看')));
  }

  Future<void> _sendAlbum(PhotoAlbum album) async {
    final messenger = ScaffoldMessenger.of(context);
    final result = await FrameSendModule.open(
      context,
      FrameSendRequest(
        sourceApp: '相册套件',
        contentType: SendContentType.album,
        title: album.title,
        itemCount: album.count,
        previewColors: album.coverColors,
      ),
    );
    if (!mounted || result == null) return;
    messenger.showSnackBar(const SnackBar(content: Text('相册发送成功，点击前往查看')));
  }
}

class _PhotoGridItem extends StatelessWidget {
  const _PhotoGridItem({
    required this.photo,
    required this.selected,
    required this.onTap,
    required this.onLongPress,
    required this.onMore,
    this.moreKey,
  });

  final PhotoAsset photo;
  final bool selected;
  final VoidCallback onTap;
  final VoidCallback onLongPress;
  final VoidCallback onMore;
  final Key? moreKey;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      onLongPress: onLongPress,
      child: Stack(
        fit: StackFit.expand,
        children: [
          PhotoTile(colors: photo.colors, title: photo.title),
          if (photo.isVideo)
            const Positioned(
              left: 8,
              bottom: 8,
              child: Icon(Icons.play_circle_fill_rounded, color: Colors.white),
            ),
          Positioned(
            top: 4,
            right: 4,
            child: Material(
              color: Colors.black26,
              shape: const CircleBorder(),
              child: IconButton(
                key: moreKey,
                constraints: const BoxConstraints.tightFor(
                  width: 34,
                  height: 34,
                ),
                padding: EdgeInsets.zero,
                onPressed: onMore,
                icon: const Icon(
                  Icons.more_horiz_rounded,
                  color: Colors.white,
                  size: 20,
                ),
              ),
            ),
          ),
          if (selected)
            Positioned.fill(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: Colors.black.withValues(alpha: 0.35),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: Theme.of(context).colorScheme.primary,
                    width: 3,
                  ),
                ),
                child: const Align(
                  alignment: Alignment.topLeft,
                  child: Padding(
                    padding: EdgeInsets.all(8),
                    child: Icon(
                      Icons.check_circle_rounded,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _AlbumActionSheet extends StatelessWidget {
  const _AlbumActionSheet({
    required this.title,
    required this.subtitle,
    required this.onSend,
  });

  final String title;
  final String subtitle;
  final VoidCallback onSend;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(subtitle, style: const TextStyle(color: Color(0xFF9CA3AF))),
            const SizedBox(height: 8),
            Text(
              title,
              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w900),
            ),
            const SizedBox(height: 14),
            ListTile(
              key: const Key('action-send-to-frame'),
              leading: const Icon(Icons.tablet_mac_rounded),
              title: const Text('发送到相框'),
              onTap: onSend,
            ),
            const ListTile(
              leading: Icon(Icons.ios_share_rounded),
              title: Text('分享'),
            ),
            const ListTile(
              leading: Icon(Icons.file_download_outlined),
              title: Text('下载'),
            ),
            const ListTile(
              leading: Icon(Icons.create_new_folder_outlined),
              title: Text('加入相册'),
            ),
            const ListTile(
              leading: Icon(Icons.delete_outline_rounded),
              title: Text('删除'),
            ),
          ],
        ),
      ),
    );
  }
}

class PhotoDetailScreen extends StatelessWidget {
  const PhotoDetailScreen({
    super.key,
    required this.photo,
    required this.onSend,
  });

  final PhotoAsset photo;
  final ValueChanged<PhotoAsset> onSend;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
        title: Text(photo.title),
        actions: [
          IconButton(
            tooltip: '更多',
            onPressed: () {
              showModalBottomSheet<void>(
                context: context,
                showDragHandle: true,
                builder: (sheetContext) => _AlbumActionSheet(
                  title: photo.title,
                  subtitle: '照片操作',
                  onSend: () {
                    Navigator.of(sheetContext).pop();
                    onSend(photo);
                  },
                ),
              );
            },
            icon: const Icon(Icons.more_horiz_rounded),
          ),
        ],
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: PhotoTile(
            colors: photo.colors,
            height: 520,
            title: photo.album,
          ),
        ),
      ),
    );
  }
}

class _AlbumListView extends StatelessWidget {
  const _AlbumListView({required this.onSend});

  final ValueChanged<PhotoAlbum> onSend;

  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 96),
      itemCount: sampleAlbums.length,
      separatorBuilder: (context, index) => const SizedBox(height: 12),
      itemBuilder: (context, index) {
        final album = sampleAlbums[index];
        return SectionCard(
          padding: EdgeInsets.zero,
          child: InkWell(
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) => AlbumDetailScreen(album: album, onSend: onSend),
              ),
            ),
            borderRadius: BorderRadius.circular(8),
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Row(
                children: [
                  SizedBox(
                    width: 84,
                    height: 84,
                    child: PhotoTile(
                      colors: album.coverColors,
                      title: '${album.count}',
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          album.title,
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          '${album.month} · ${album.count} 张 · 普通相册',
                          style: const TextStyle(color: Color(0xFF6B7280)),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    tooltip: '发送到相框',
                    onPressed: () => onSend(album),
                    icon: const Icon(Icons.tablet_mac_rounded),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class AlbumDetailScreen extends StatelessWidget {
  const AlbumDetailScreen({
    super.key,
    required this.album,
    required this.onSend,
  });

  final PhotoAlbum album;
  final ValueChanged<PhotoAlbum> onSend;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(album.title),
        actions: [
          IconButton(
            tooltip: '发送到相框',
            onPressed: () => onSend(album),
            icon: const Icon(Icons.tablet_mac_rounded),
          ),
        ],
      ),
      body: PrototypePhoneFrame(
        child: CustomScrollView(
          primary: false,
          slivers: [
            SliverToBoxAdapter(
              child: SizedBox(
                height: 180,
                child: PhotoTile(
                  colors: album.coverColors,
                  title: '${album.month} · ${album.count} 张',
                ),
              ),
            ),
            SliverPadding(
              padding: const EdgeInsets.all(4),
              sliver: SliverGrid.builder(
                itemCount: samplePhotos.length,
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 3,
                  crossAxisSpacing: 4,
                  mainAxisSpacing: 4,
                  mainAxisExtent: 132,
                ),
                itemBuilder: (context, index) {
                  final photo = samplePhotos[index];
                  return PhotoTile(colors: photo.colors, title: photo.title);
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SmartClassifyPlaceholder extends StatelessWidget {
  const _SmartClassifyPlaceholder();

  @override
  Widget build(BuildContext context) {
    return GridView.count(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 96),
      crossAxisCount: 2,
      mainAxisSpacing: 12,
      crossAxisSpacing: 12,
      children: const [
        _ClassifyCard(icon: Icons.face_rounded, label: '人物'),
        _ClassifyCard(icon: Icons.landscape_rounded, label: '风景'),
        _ClassifyCard(icon: Icons.restaurant_rounded, label: '美食'),
        _ClassifyCard(icon: Icons.pets_rounded, label: '宠物'),
      ],
    );
  }
}

class _ClassifyCard extends StatelessWidget {
  const _ClassifyCard({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return SectionCard(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: 40, color: Theme.of(context).colorScheme.primary),
          const SizedBox(height: 12),
          Text(label, style: const TextStyle(fontWeight: FontWeight.w800)),
        ],
      ),
    );
  }
}

class _AlbumSettingsView extends StatelessWidget {
  const _AlbumSettingsView();

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 96),
      children: const [
        SectionCard(
          child: ListTile(
            contentPadding: EdgeInsets.zero,
            leading: Icon(Icons.auto_awesome_rounded),
            title: Text('照片推荐发送到相框'),
            subtitle: Text('用户确认后发送'),
            trailing: Switch(value: true, onChanged: null),
          ),
        ),
      ],
    );
  }
}
