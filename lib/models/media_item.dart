import 'dart:typed_data';

import 'package:icf_app/core/widgets/media_preview_grid.dart';

/// Firestore 및 로컬 미디어 첨부 모델.
///
/// Firestore 저장 시에는 반드시 `toFirestoreJson()`을 통해
/// `url`이 존재하는 항목의 `{ type, url, name }`만 기록합니다
/// (`bytes`, `dataUrl`, `previewUrl` 제외 — 문서 1MB 제한 보호).
class MediaItem {
  const MediaItem({
    this.type = 'image',
    this.url,
    this.name = '',
    this.bytes,
    this.dataUrl,
    this.previewUrl,
  });

  final String type;
  final String? url;
  final String name;

  /// 업로드 전 메모리 바이트 (Firestore에 절대 저장하지 않음).
  final Uint8List? bytes;

  /// 구버전 웹 캐시 호환용 읽기 전용 필드 (Firestore에 절대 저장하지 않음).
  final String? dataUrl;

  /// 구버전 웹 캐시 호환용 읽기 전용 필드 (Firestore에 절대 저장하지 않음).
  final String? previewUrl;

  bool get isVideo => type.toLowerCase().startsWith('video');

  bool get hasRemoteUrl => url != null && url!.trim().isNotEmpty;

  bool get needsUpload => !hasRemoteUrl && bytes != null && bytes!.isNotEmpty;

  factory MediaItem.fromJson(Map<String, dynamic> json) {
    final rawUrl = json['url']?.toString().trim();
    return MediaItem(
      type: (json['type']?.toString().trim().isNotEmpty ?? false)
          ? json['type'].toString().trim()
          : 'image',
      url: (rawUrl != null && rawUrl.isNotEmpty) ? rawUrl : null,
      name: json['name']?.toString() ?? '',
      dataUrl: json['dataUrl']?.toString(),
      previewUrl: json['previewUrl']?.toString(),
    );
  }

  /// Firestore 저장용 정제 맵 (`type`, `url`, `name`만 포함).
  Map<String, dynamic> toFirestoreJson() {
    return <String, dynamic>{
      'type': type,
      'url': url!.trim(),
      'name': name,
    };
  }

  /// 로컬 캐시 저장용 맵 (`bytes`는 제외하고 원격 `url`만 유지).
  Map<String, dynamic> toCacheJson() {
    return <String, dynamic>{
      'type': type,
      if (hasRemoteUrl) 'url': url!.trim(),
      'name': name,
    };
  }

  MediaPreviewItem toPreviewItem() {
    return MediaPreviewItem(
      url: hasRemoteUrl ? url : null,
      bytes: bytes,
      type: type,
      name: name,
    );
  }

  MediaItem copyWith({
    String? type,
    String? url,
    String? name,
    Uint8List? bytes,
    bool clearBytes = false,
  }) {
    return MediaItem(
      type: type ?? this.type,
      url: url ?? this.url,
      name: name ?? this.name,
      bytes: clearBytes ? null : (bytes ?? this.bytes),
    );
  }

  /// 리스트 JSON에서 `MediaItem` 목록을 안전하게 파싱합니다.
  static List<MediaItem> listFromJson(dynamic raw) {
    if (raw is! List) return const [];
    final result = <MediaItem>[];
    for (final entry in raw) {
      if (entry is Map) {
        result.add(MediaItem.fromJson(Map<String, dynamic>.from(entry)));
      }
    }
    return result;
  }

  /// Firestore 저장 전 미디어 배열 정제 (`firebase-service.js` `sanitizeForFirestore` 동등).
  static List<Map<String, dynamic>> sanitizeListForFirestore(
    List<MediaItem> media,
  ) {
    return media
        .where((m) => m.hasRemoteUrl)
        .map((m) => m.toFirestoreJson())
        .toList(growable: false);
  }
}

/// Firestore 저장 전 원시 맵 아이템 배열에서 `media`의 base64/blob/임시 바이트를 제거합니다.
List<Map<String, dynamic>> sanitizeItemsForFirestore(
  List<Map<String, dynamic>> items,
) {
  return items
      .map((item) {
        final copy = Map<String, dynamic>.from(item);
        final rawMedia = copy['media'];
        if (rawMedia is List) {
          final cleaned = <Map<String, dynamic>>[];
          for (final entry in rawMedia) {
            if (entry is Map) {
              final map = Map<String, dynamic>.from(entry);
              final url = map['url']?.toString().trim() ?? '';
              if (url.isNotEmpty) {
                cleaned.add(<String, dynamic>{
                  'type': map['type']?.toString() ?? 'image',
                  'url': url,
                  'name': map['name']?.toString() ?? '',
                });
              }
            }
          }
          copy['media'] = cleaned;
        }
        return copy;
      })
      .toList(growable: false);
}
