import 'package:flutter/material.dart';

enum FrameConnection { lanOnline, remoteOnline, offline }

enum SendContentType { singlePhoto, photoSet, album }

enum SendPlaybackMode { immediate, scheduled, playlist, albumLoop }

class PhotoAsset {
  const PhotoAsset({
    required this.id,
    required this.title,
    required this.album,
    required this.colors,
    this.isVideo = false,
  });

  final String id;
  final String title;
  final String album;
  final List<Color> colors;
  final bool isVideo;
}

class PhotoAlbum {
  const PhotoAlbum({
    required this.id,
    required this.title,
    required this.month,
    required this.count,
    required this.coverColors,
  });

  final String id;
  final String title;
  final String month;
  final int count;
  final List<Color> coverColors;
}

class FrameDevice {
  const FrameDevice({
    required this.id,
    required this.name,
    required this.home,
    required this.room,
    required this.battery,
    required this.connection,
    required this.currentSource,
    required this.previewColors,
    this.lanRequired = false,
  });

  final String id;
  final String name;
  final String home;
  final String room;
  final int battery;
  final FrameConnection connection;
  final String currentSource;
  final List<Color> previewColors;
  final bool lanRequired;

  String get statusLabel {
    return switch (connection) {
      FrameConnection.lanOnline => '局域网在线',
      FrameConnection.remoteOnline => '远程在线',
      FrameConnection.offline => '离线',
    };
  }
}

class PendingDevice {
  const PendingDevice({
    required this.name,
    required this.ip,
    required this.mac,
    required this.type,
  });

  final String name;
  final String ip;
  final String mac;
  final String type;
}

class FrameSendRequest {
  const FrameSendRequest({
    required this.sourceApp,
    required this.contentType,
    required this.title,
    required this.itemCount,
    required this.previewColors,
  });

  final String sourceApp;
  final SendContentType contentType;
  final String title;
  final int itemCount;
  final List<Color> previewColors;

  String get typeLabel {
    return switch (contentType) {
      SendContentType.singlePhoto => '单张照片',
      SendContentType.photoSet => '多张照片',
      SendContentType.album => '相册',
    };
  }
}

class FrameSendResult {
  const FrameSendResult({required this.frameNames, required this.mode});

  final List<String> frameNames;
  final SendPlaybackMode mode;
}

const samplePhotos = <PhotoAsset>[
  PhotoAsset(
    id: 'p1',
    title: '东京塔夜景',
    album: '法罗群岛',
    colors: [Color(0xFF243B55), Color(0xFFF45B69)],
  ),
  PhotoAsset(
    id: 'p2',
    title: '雪山',
    album: '法罗群岛',
    colors: [Color(0xFFB7E4F9), Color(0xFF607D8B)],
  ),
  PhotoAsset(
    id: 'p3',
    title: '日落海面',
    album: '旅行',
    colors: [Color(0xFFFFB84D), Color(0xFF1677FF)],
    isVideo: true,
  ),
  PhotoAsset(
    id: 'p4',
    title: '寺院',
    album: '京都',
    colors: [Color(0xFFD9A441), Color(0xFF0EA5E9)],
  ),
  PhotoAsset(
    id: 'p5',
    title: '湖面晨雾',
    album: '旅行',
    colors: [Color(0xFFF8E7C9), Color(0xFF94A3B8)],
  ),
  PhotoAsset(
    id: 'p6',
    title: '海边灯塔',
    album: '法罗群岛',
    colors: [Color(0xFF9AD0C2), Color(0xFFF6F1D1)],
  ),
  PhotoAsset(
    id: 'p7',
    title: '山谷',
    album: '秋日',
    colors: [Color(0xFFC2410C), Color(0xFFCBD5E1)],
  ),
  PhotoAsset(
    id: 'p8',
    title: '沙丘',
    album: '旅行',
    colors: [Color(0xFFE9C46A), Color(0xFF2A9D8F)],
  ),
  PhotoAsset(
    id: 'p9',
    title: '紫色峡湾',
    album: '法罗群岛',
    colors: [Color(0xFF7C3AED), Color(0xFFF472B6)],
  ),
];

const sampleAlbums = <PhotoAlbum>[
  PhotoAlbum(
    id: 'a1',
    title: '法罗群岛',
    month: '2024年5月',
    count: 2313,
    coverColors: [Color(0xFF243B55), Color(0xFF9AD0C2)],
  ),
  PhotoAlbum(
    id: 'a2',
    title: '京都',
    month: '2025年4月',
    count: 128,
    coverColors: [Color(0xFFD9A441), Color(0xFFB45309)],
  ),
  PhotoAlbum(
    id: 'a3',
    title: '家庭精选',
    month: '2026年5月',
    count: 87,
    coverColors: [Color(0xFF14B8A6), Color(0xFF0F766E)],
  ),
];

const sampleFrames = <FrameDevice>[
  FrameDevice(
    id: 'living-room',
    name: '客厅相框',
    home: '我的家',
    room: '客厅',
    battery: 85,
    connection: FrameConnection.lanOnline,
    currentSource: 'NAS 播放列表',
    previewColors: [Color(0xFF0F172A), Color(0xFFE2E8F0)],
  ),
  FrameDevice(
    id: 'study',
    name: '书房相框',
    home: '我的家',
    room: '书房',
    battery: 40,
    connection: FrameConnection.remoteOnline,
    currentSource: 'AIOT 云端照片',
    previewColors: [Color(0xFF6B7280), Color(0xFFF8FAFC)],
  ),
  FrameDevice(
    id: 'bedroom',
    name: '卧室相框',
    home: '我的家',
    room: '卧室',
    battery: 9,
    connection: FrameConnection.offline,
    currentSource: '相册轮播',
    previewColors: [Color(0xFF52525B), Color(0xFFD4D4D8)],
  ),
];

const pendingDevices = <PendingDevice>[
  PendingDevice(
    name: 'UGREEN 墨水屏相框',
    ip: '192.168.2.235',
    mac: '48:5F:08:DA:5D:25',
    type: '相框',
  ),
  PendingDevice(
    name: '客厅相框',
    ip: '192.168.2.118',
    mac: 'AA:BB:CC:DD:EE:01',
    type: '相框',
  ),
  PendingDevice(
    name: 'ID500 Pro',
    ip: '192.168.2.236',
    mac: '48:BE:9P:2A:25:5D',
    type: '摄像机',
  ),
];
