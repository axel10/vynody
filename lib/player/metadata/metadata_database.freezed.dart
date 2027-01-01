// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'metadata_database.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$SongMetadata implements DiagnosticableTreeMixin {

 int? get id; int? get mediaId; String get path; String get title; String get album; String get artist; String? get albumArtist; int? get duration; String? get artworkPath; String? get thumbnailPath; String? get videoCoverPath; int? get artworkWidth; int? get artworkHeight; int? get trackNumber; int? get discNumber; int? get discTotal; int? get sourceFlags; Uint8List? get themeColorsBlob; Uint8List? get waveformBlob; int? get lastModifiedTime; int? get metadataTextScanned; int? get metadataImgScanned; int? get createdAt; int? get deletedAt; List<String>? get genres; bool get isAppModified; bool? get hasArtwork; int? get bitrate; int? get sampleRate; int? get channels; int? get bitDepth; String? get format; String? get codec; int? get fileRating; int? get year; double? get trackLufs; double? get trackPeak; double? get albumLufs; double? get albumPeak; int? get loudnessSource; int? get loudnessAnalyzedAt; int get artworkSource; int? get artworkUpdatedAt;
/// Create a copy of SongMetadata
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SongMetadataCopyWith<SongMetadata> get copyWith => _$SongMetadataCopyWithImpl<SongMetadata>(this as SongMetadata, _$identity);


@override
void debugFillProperties(DiagnosticPropertiesBuilder properties) {
  properties
    ..add(DiagnosticsProperty('type', 'SongMetadata'))
    ..add(DiagnosticsProperty('id', id))..add(DiagnosticsProperty('mediaId', mediaId))..add(DiagnosticsProperty('path', path))..add(DiagnosticsProperty('title', title))..add(DiagnosticsProperty('album', album))..add(DiagnosticsProperty('artist', artist))..add(DiagnosticsProperty('albumArtist', albumArtist))..add(DiagnosticsProperty('duration', duration))..add(DiagnosticsProperty('artworkPath', artworkPath))..add(DiagnosticsProperty('thumbnailPath', thumbnailPath))..add(DiagnosticsProperty('videoCoverPath', videoCoverPath))..add(DiagnosticsProperty('artworkWidth', artworkWidth))..add(DiagnosticsProperty('artworkHeight', artworkHeight))..add(DiagnosticsProperty('trackNumber', trackNumber))..add(DiagnosticsProperty('discNumber', discNumber))..add(DiagnosticsProperty('discTotal', discTotal))..add(DiagnosticsProperty('sourceFlags', sourceFlags))..add(DiagnosticsProperty('themeColorsBlob', themeColorsBlob))..add(DiagnosticsProperty('waveformBlob', waveformBlob))..add(DiagnosticsProperty('lastModifiedTime', lastModifiedTime))..add(DiagnosticsProperty('metadataTextScanned', metadataTextScanned))..add(DiagnosticsProperty('metadataImgScanned', metadataImgScanned))..add(DiagnosticsProperty('createdAt', createdAt))..add(DiagnosticsProperty('deletedAt', deletedAt))..add(DiagnosticsProperty('genres', genres))..add(DiagnosticsProperty('isAppModified', isAppModified))..add(DiagnosticsProperty('hasArtwork', hasArtwork))..add(DiagnosticsProperty('bitrate', bitrate))..add(DiagnosticsProperty('sampleRate', sampleRate))..add(DiagnosticsProperty('channels', channels))..add(DiagnosticsProperty('bitDepth', bitDepth))..add(DiagnosticsProperty('format', format))..add(DiagnosticsProperty('codec', codec))..add(DiagnosticsProperty('fileRating', fileRating))..add(DiagnosticsProperty('year', year))..add(DiagnosticsProperty('trackLufs', trackLufs))..add(DiagnosticsProperty('trackPeak', trackPeak))..add(DiagnosticsProperty('albumLufs', albumLufs))..add(DiagnosticsProperty('albumPeak', albumPeak))..add(DiagnosticsProperty('loudnessSource', loudnessSource))..add(DiagnosticsProperty('loudnessAnalyzedAt', loudnessAnalyzedAt))..add(DiagnosticsProperty('artworkSource', artworkSource))..add(DiagnosticsProperty('artworkUpdatedAt', artworkUpdatedAt));
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SongMetadata&&(identical(other.id, id) || other.id == id)&&(identical(other.mediaId, mediaId) || other.mediaId == mediaId)&&(identical(other.path, path) || other.path == path)&&(identical(other.title, title) || other.title == title)&&(identical(other.album, album) || other.album == album)&&(identical(other.artist, artist) || other.artist == artist)&&(identical(other.albumArtist, albumArtist) || other.albumArtist == albumArtist)&&(identical(other.duration, duration) || other.duration == duration)&&(identical(other.artworkPath, artworkPath) || other.artworkPath == artworkPath)&&(identical(other.thumbnailPath, thumbnailPath) || other.thumbnailPath == thumbnailPath)&&(identical(other.videoCoverPath, videoCoverPath) || other.videoCoverPath == videoCoverPath)&&(identical(other.artworkWidth, artworkWidth) || other.artworkWidth == artworkWidth)&&(identical(other.artworkHeight, artworkHeight) || other.artworkHeight == artworkHeight)&&(identical(other.trackNumber, trackNumber) || other.trackNumber == trackNumber)&&(identical(other.discNumber, discNumber) || other.discNumber == discNumber)&&(identical(other.discTotal, discTotal) || other.discTotal == discTotal)&&(identical(other.sourceFlags, sourceFlags) || other.sourceFlags == sourceFlags)&&const DeepCollectionEquality().equals(other.themeColorsBlob, themeColorsBlob)&&const DeepCollectionEquality().equals(other.waveformBlob, waveformBlob)&&(identical(other.lastModifiedTime, lastModifiedTime) || other.lastModifiedTime == lastModifiedTime)&&(identical(other.metadataTextScanned, metadataTextScanned) || other.metadataTextScanned == metadataTextScanned)&&(identical(other.metadataImgScanned, metadataImgScanned) || other.metadataImgScanned == metadataImgScanned)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.deletedAt, deletedAt) || other.deletedAt == deletedAt)&&const DeepCollectionEquality().equals(other.genres, genres)&&(identical(other.isAppModified, isAppModified) || other.isAppModified == isAppModified)&&(identical(other.hasArtwork, hasArtwork) || other.hasArtwork == hasArtwork)&&(identical(other.bitrate, bitrate) || other.bitrate == bitrate)&&(identical(other.sampleRate, sampleRate) || other.sampleRate == sampleRate)&&(identical(other.channels, channels) || other.channels == channels)&&(identical(other.bitDepth, bitDepth) || other.bitDepth == bitDepth)&&(identical(other.format, format) || other.format == format)&&(identical(other.codec, codec) || other.codec == codec)&&(identical(other.fileRating, fileRating) || other.fileRating == fileRating)&&(identical(other.year, year) || other.year == year)&&(identical(other.trackLufs, trackLufs) || other.trackLufs == trackLufs)&&(identical(other.trackPeak, trackPeak) || other.trackPeak == trackPeak)&&(identical(other.albumLufs, albumLufs) || other.albumLufs == albumLufs)&&(identical(other.albumPeak, albumPeak) || other.albumPeak == albumPeak)&&(identical(other.loudnessSource, loudnessSource) || other.loudnessSource == loudnessSource)&&(identical(other.loudnessAnalyzedAt, loudnessAnalyzedAt) || other.loudnessAnalyzedAt == loudnessAnalyzedAt)&&(identical(other.artworkSource, artworkSource) || other.artworkSource == artworkSource)&&(identical(other.artworkUpdatedAt, artworkUpdatedAt) || other.artworkUpdatedAt == artworkUpdatedAt));
}


@override
int get hashCode => Object.hashAll([runtimeType,id,mediaId,path,title,album,artist,albumArtist,duration,artworkPath,thumbnailPath,videoCoverPath,artworkWidth,artworkHeight,trackNumber,discNumber,discTotal,sourceFlags,const DeepCollectionEquality().hash(themeColorsBlob),const DeepCollectionEquality().hash(waveformBlob),lastModifiedTime,metadataTextScanned,metadataImgScanned,createdAt,deletedAt,const DeepCollectionEquality().hash(genres),isAppModified,hasArtwork,bitrate,sampleRate,channels,bitDepth,format,codec,fileRating,year,trackLufs,trackPeak,albumLufs,albumPeak,loudnessSource,loudnessAnalyzedAt,artworkSource,artworkUpdatedAt]);

@override
String toString({ DiagnosticLevel minLevel = DiagnosticLevel.info }) {
  return 'SongMetadata(id: $id, mediaId: $mediaId, path: $path, title: $title, album: $album, artist: $artist, albumArtist: $albumArtist, duration: $duration, artworkPath: $artworkPath, thumbnailPath: $thumbnailPath, videoCoverPath: $videoCoverPath, artworkWidth: $artworkWidth, artworkHeight: $artworkHeight, trackNumber: $trackNumber, discNumber: $discNumber, discTotal: $discTotal, sourceFlags: $sourceFlags, themeColorsBlob: $themeColorsBlob, waveformBlob: $waveformBlob, lastModifiedTime: $lastModifiedTime, metadataTextScanned: $metadataTextScanned, metadataImgScanned: $metadataImgScanned, createdAt: $createdAt, deletedAt: $deletedAt, genres: $genres, isAppModified: $isAppModified, hasArtwork: $hasArtwork, bitrate: $bitrate, sampleRate: $sampleRate, channels: $channels, bitDepth: $bitDepth, format: $format, codec: $codec, fileRating: $fileRating, year: $year, trackLufs: $trackLufs, trackPeak: $trackPeak, albumLufs: $albumLufs, albumPeak: $albumPeak, loudnessSource: $loudnessSource, loudnessAnalyzedAt: $loudnessAnalyzedAt, artworkSource: $artworkSource, artworkUpdatedAt: $artworkUpdatedAt)';
}


}

/// @nodoc
abstract mixin class $SongMetadataCopyWith<$Res>  {
  factory $SongMetadataCopyWith(SongMetadata value, $Res Function(SongMetadata) _then) = _$SongMetadataCopyWithImpl;
@useResult
$Res call({
 int? id, int? mediaId, String path, String title, String album, String artist, String? albumArtist, int? duration, String? artworkPath, String? thumbnailPath, String? videoCoverPath, int? artworkWidth, int? artworkHeight, int? trackNumber, int? discNumber, int? discTotal, int? sourceFlags, Uint8List? themeColorsBlob, Uint8List? waveformBlob, int? lastModifiedTime, int? metadataTextScanned, int? metadataImgScanned, int? createdAt, int? deletedAt, List<String>? genres, bool isAppModified, bool? hasArtwork, int? bitrate, int? sampleRate, int? channels, int? bitDepth, String? format, String? codec, int? fileRating, int? year, double? trackLufs, double? trackPeak, double? albumLufs, double? albumPeak, int? loudnessSource, int? loudnessAnalyzedAt, int artworkSource, int? artworkUpdatedAt
});




}
/// @nodoc
class _$SongMetadataCopyWithImpl<$Res>
    implements $SongMetadataCopyWith<$Res> {
  _$SongMetadataCopyWithImpl(this._self, this._then);

  final SongMetadata _self;
  final $Res Function(SongMetadata) _then;

/// Create a copy of SongMetadata
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = freezed,Object? mediaId = freezed,Object? path = null,Object? title = null,Object? album = null,Object? artist = null,Object? albumArtist = freezed,Object? duration = freezed,Object? artworkPath = freezed,Object? thumbnailPath = freezed,Object? videoCoverPath = freezed,Object? artworkWidth = freezed,Object? artworkHeight = freezed,Object? trackNumber = freezed,Object? discNumber = freezed,Object? discTotal = freezed,Object? sourceFlags = freezed,Object? themeColorsBlob = freezed,Object? waveformBlob = freezed,Object? lastModifiedTime = freezed,Object? metadataTextScanned = freezed,Object? metadataImgScanned = freezed,Object? createdAt = freezed,Object? deletedAt = freezed,Object? genres = freezed,Object? isAppModified = null,Object? hasArtwork = freezed,Object? bitrate = freezed,Object? sampleRate = freezed,Object? channels = freezed,Object? bitDepth = freezed,Object? format = freezed,Object? codec = freezed,Object? fileRating = freezed,Object? year = freezed,Object? trackLufs = freezed,Object? trackPeak = freezed,Object? albumLufs = freezed,Object? albumPeak = freezed,Object? loudnessSource = freezed,Object? loudnessAnalyzedAt = freezed,Object? artworkSource = null,Object? artworkUpdatedAt = freezed,}) {
  return _then(_self.copyWith(
id: freezed == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int?,mediaId: freezed == mediaId ? _self.mediaId : mediaId // ignore: cast_nullable_to_non_nullable
as int?,path: null == path ? _self.path : path // ignore: cast_nullable_to_non_nullable
as String,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,album: null == album ? _self.album : album // ignore: cast_nullable_to_non_nullable
as String,artist: null == artist ? _self.artist : artist // ignore: cast_nullable_to_non_nullable
as String,albumArtist: freezed == albumArtist ? _self.albumArtist : albumArtist // ignore: cast_nullable_to_non_nullable
as String?,duration: freezed == duration ? _self.duration : duration // ignore: cast_nullable_to_non_nullable
as int?,artworkPath: freezed == artworkPath ? _self.artworkPath : artworkPath // ignore: cast_nullable_to_non_nullable
as String?,thumbnailPath: freezed == thumbnailPath ? _self.thumbnailPath : thumbnailPath // ignore: cast_nullable_to_non_nullable
as String?,videoCoverPath: freezed == videoCoverPath ? _self.videoCoverPath : videoCoverPath // ignore: cast_nullable_to_non_nullable
as String?,artworkWidth: freezed == artworkWidth ? _self.artworkWidth : artworkWidth // ignore: cast_nullable_to_non_nullable
as int?,artworkHeight: freezed == artworkHeight ? _self.artworkHeight : artworkHeight // ignore: cast_nullable_to_non_nullable
as int?,trackNumber: freezed == trackNumber ? _self.trackNumber : trackNumber // ignore: cast_nullable_to_non_nullable
as int?,discNumber: freezed == discNumber ? _self.discNumber : discNumber // ignore: cast_nullable_to_non_nullable
as int?,discTotal: freezed == discTotal ? _self.discTotal : discTotal // ignore: cast_nullable_to_non_nullable
as int?,sourceFlags: freezed == sourceFlags ? _self.sourceFlags : sourceFlags // ignore: cast_nullable_to_non_nullable
as int?,themeColorsBlob: freezed == themeColorsBlob ? _self.themeColorsBlob : themeColorsBlob // ignore: cast_nullable_to_non_nullable
as Uint8List?,waveformBlob: freezed == waveformBlob ? _self.waveformBlob : waveformBlob // ignore: cast_nullable_to_non_nullable
as Uint8List?,lastModifiedTime: freezed == lastModifiedTime ? _self.lastModifiedTime : lastModifiedTime // ignore: cast_nullable_to_non_nullable
as int?,metadataTextScanned: freezed == metadataTextScanned ? _self.metadataTextScanned : metadataTextScanned // ignore: cast_nullable_to_non_nullable
as int?,metadataImgScanned: freezed == metadataImgScanned ? _self.metadataImgScanned : metadataImgScanned // ignore: cast_nullable_to_non_nullable
as int?,createdAt: freezed == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as int?,deletedAt: freezed == deletedAt ? _self.deletedAt : deletedAt // ignore: cast_nullable_to_non_nullable
as int?,genres: freezed == genres ? _self.genres : genres // ignore: cast_nullable_to_non_nullable
as List<String>?,isAppModified: null == isAppModified ? _self.isAppModified : isAppModified // ignore: cast_nullable_to_non_nullable
as bool,hasArtwork: freezed == hasArtwork ? _self.hasArtwork : hasArtwork // ignore: cast_nullable_to_non_nullable
as bool?,bitrate: freezed == bitrate ? _self.bitrate : bitrate // ignore: cast_nullable_to_non_nullable
as int?,sampleRate: freezed == sampleRate ? _self.sampleRate : sampleRate // ignore: cast_nullable_to_non_nullable
as int?,channels: freezed == channels ? _self.channels : channels // ignore: cast_nullable_to_non_nullable
as int?,bitDepth: freezed == bitDepth ? _self.bitDepth : bitDepth // ignore: cast_nullable_to_non_nullable
as int?,format: freezed == format ? _self.format : format // ignore: cast_nullable_to_non_nullable
as String?,codec: freezed == codec ? _self.codec : codec // ignore: cast_nullable_to_non_nullable
as String?,fileRating: freezed == fileRating ? _self.fileRating : fileRating // ignore: cast_nullable_to_non_nullable
as int?,year: freezed == year ? _self.year : year // ignore: cast_nullable_to_non_nullable
as int?,trackLufs: freezed == trackLufs ? _self.trackLufs : trackLufs // ignore: cast_nullable_to_non_nullable
as double?,trackPeak: freezed == trackPeak ? _self.trackPeak : trackPeak // ignore: cast_nullable_to_non_nullable
as double?,albumLufs: freezed == albumLufs ? _self.albumLufs : albumLufs // ignore: cast_nullable_to_non_nullable
as double?,albumPeak: freezed == albumPeak ? _self.albumPeak : albumPeak // ignore: cast_nullable_to_non_nullable
as double?,loudnessSource: freezed == loudnessSource ? _self.loudnessSource : loudnessSource // ignore: cast_nullable_to_non_nullable
as int?,loudnessAnalyzedAt: freezed == loudnessAnalyzedAt ? _self.loudnessAnalyzedAt : loudnessAnalyzedAt // ignore: cast_nullable_to_non_nullable
as int?,artworkSource: null == artworkSource ? _self.artworkSource : artworkSource // ignore: cast_nullable_to_non_nullable
as int,artworkUpdatedAt: freezed == artworkUpdatedAt ? _self.artworkUpdatedAt : artworkUpdatedAt // ignore: cast_nullable_to_non_nullable
as int?,
  ));
}

}


/// Adds pattern-matching-related methods to [SongMetadata].
extension SongMetadataPatterns on SongMetadata {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _SongMetadata value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _SongMetadata() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _SongMetadata value)  $default,){
final _that = this;
switch (_that) {
case _SongMetadata():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _SongMetadata value)?  $default,){
final _that = this;
switch (_that) {
case _SongMetadata() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int? id,  int? mediaId,  String path,  String title,  String album,  String artist,  String? albumArtist,  int? duration,  String? artworkPath,  String? thumbnailPath,  String? videoCoverPath,  int? artworkWidth,  int? artworkHeight,  int? trackNumber,  int? discNumber,  int? discTotal,  int? sourceFlags,  Uint8List? themeColorsBlob,  Uint8List? waveformBlob,  int? lastModifiedTime,  int? metadataTextScanned,  int? metadataImgScanned,  int? createdAt,  int? deletedAt,  List<String>? genres,  bool isAppModified,  bool? hasArtwork,  int? bitrate,  int? sampleRate,  int? channels,  int? bitDepth,  String? format,  String? codec,  int? fileRating,  int? year,  double? trackLufs,  double? trackPeak,  double? albumLufs,  double? albumPeak,  int? loudnessSource,  int? loudnessAnalyzedAt,  int artworkSource,  int? artworkUpdatedAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _SongMetadata() when $default != null:
return $default(_that.id,_that.mediaId,_that.path,_that.title,_that.album,_that.artist,_that.albumArtist,_that.duration,_that.artworkPath,_that.thumbnailPath,_that.videoCoverPath,_that.artworkWidth,_that.artworkHeight,_that.trackNumber,_that.discNumber,_that.discTotal,_that.sourceFlags,_that.themeColorsBlob,_that.waveformBlob,_that.lastModifiedTime,_that.metadataTextScanned,_that.metadataImgScanned,_that.createdAt,_that.deletedAt,_that.genres,_that.isAppModified,_that.hasArtwork,_that.bitrate,_that.sampleRate,_that.channels,_that.bitDepth,_that.format,_that.codec,_that.fileRating,_that.year,_that.trackLufs,_that.trackPeak,_that.albumLufs,_that.albumPeak,_that.loudnessSource,_that.loudnessAnalyzedAt,_that.artworkSource,_that.artworkUpdatedAt);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int? id,  int? mediaId,  String path,  String title,  String album,  String artist,  String? albumArtist,  int? duration,  String? artworkPath,  String? thumbnailPath,  String? videoCoverPath,  int? artworkWidth,  int? artworkHeight,  int? trackNumber,  int? discNumber,  int? discTotal,  int? sourceFlags,  Uint8List? themeColorsBlob,  Uint8List? waveformBlob,  int? lastModifiedTime,  int? metadataTextScanned,  int? metadataImgScanned,  int? createdAt,  int? deletedAt,  List<String>? genres,  bool isAppModified,  bool? hasArtwork,  int? bitrate,  int? sampleRate,  int? channels,  int? bitDepth,  String? format,  String? codec,  int? fileRating,  int? year,  double? trackLufs,  double? trackPeak,  double? albumLufs,  double? albumPeak,  int? loudnessSource,  int? loudnessAnalyzedAt,  int artworkSource,  int? artworkUpdatedAt)  $default,) {final _that = this;
switch (_that) {
case _SongMetadata():
return $default(_that.id,_that.mediaId,_that.path,_that.title,_that.album,_that.artist,_that.albumArtist,_that.duration,_that.artworkPath,_that.thumbnailPath,_that.videoCoverPath,_that.artworkWidth,_that.artworkHeight,_that.trackNumber,_that.discNumber,_that.discTotal,_that.sourceFlags,_that.themeColorsBlob,_that.waveformBlob,_that.lastModifiedTime,_that.metadataTextScanned,_that.metadataImgScanned,_that.createdAt,_that.deletedAt,_that.genres,_that.isAppModified,_that.hasArtwork,_that.bitrate,_that.sampleRate,_that.channels,_that.bitDepth,_that.format,_that.codec,_that.fileRating,_that.year,_that.trackLufs,_that.trackPeak,_that.albumLufs,_that.albumPeak,_that.loudnessSource,_that.loudnessAnalyzedAt,_that.artworkSource,_that.artworkUpdatedAt);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int? id,  int? mediaId,  String path,  String title,  String album,  String artist,  String? albumArtist,  int? duration,  String? artworkPath,  String? thumbnailPath,  String? videoCoverPath,  int? artworkWidth,  int? artworkHeight,  int? trackNumber,  int? discNumber,  int? discTotal,  int? sourceFlags,  Uint8List? themeColorsBlob,  Uint8List? waveformBlob,  int? lastModifiedTime,  int? metadataTextScanned,  int? metadataImgScanned,  int? createdAt,  int? deletedAt,  List<String>? genres,  bool isAppModified,  bool? hasArtwork,  int? bitrate,  int? sampleRate,  int? channels,  int? bitDepth,  String? format,  String? codec,  int? fileRating,  int? year,  double? trackLufs,  double? trackPeak,  double? albumLufs,  double? albumPeak,  int? loudnessSource,  int? loudnessAnalyzedAt,  int artworkSource,  int? artworkUpdatedAt)?  $default,) {final _that = this;
switch (_that) {
case _SongMetadata() when $default != null:
return $default(_that.id,_that.mediaId,_that.path,_that.title,_that.album,_that.artist,_that.albumArtist,_that.duration,_that.artworkPath,_that.thumbnailPath,_that.videoCoverPath,_that.artworkWidth,_that.artworkHeight,_that.trackNumber,_that.discNumber,_that.discTotal,_that.sourceFlags,_that.themeColorsBlob,_that.waveformBlob,_that.lastModifiedTime,_that.metadataTextScanned,_that.metadataImgScanned,_that.createdAt,_that.deletedAt,_that.genres,_that.isAppModified,_that.hasArtwork,_that.bitrate,_that.sampleRate,_that.channels,_that.bitDepth,_that.format,_that.codec,_that.fileRating,_that.year,_that.trackLufs,_that.trackPeak,_that.albumLufs,_that.albumPeak,_that.loudnessSource,_that.loudnessAnalyzedAt,_that.artworkSource,_that.artworkUpdatedAt);case _:
  return null;

}
}

}

/// @nodoc


class _SongMetadata extends SongMetadata with DiagnosticableTreeMixin {
  const _SongMetadata({this.id, this.mediaId, required this.path, required this.title, required this.album, required this.artist, this.albumArtist, this.duration, this.artworkPath, this.thumbnailPath, this.videoCoverPath, this.artworkWidth, this.artworkHeight, this.trackNumber, this.discNumber, this.discTotal, this.sourceFlags, this.themeColorsBlob, this.waveformBlob, this.lastModifiedTime, this.metadataTextScanned, this.metadataImgScanned, this.createdAt, this.deletedAt, final  List<String>? genres, this.isAppModified = false, this.hasArtwork, this.bitrate, this.sampleRate, this.channels, this.bitDepth, this.format, this.codec, this.fileRating, this.year, this.trackLufs, this.trackPeak, this.albumLufs, this.albumPeak, this.loudnessSource, this.loudnessAnalyzedAt, this.artworkSource = 0, this.artworkUpdatedAt}): _genres = genres,super._();
  

@override final  int? id;
@override final  int? mediaId;
@override final  String path;
@override final  String title;
@override final  String album;
@override final  String artist;
@override final  String? albumArtist;
@override final  int? duration;
@override final  String? artworkPath;
@override final  String? thumbnailPath;
@override final  String? videoCoverPath;
@override final  int? artworkWidth;
@override final  int? artworkHeight;
@override final  int? trackNumber;
@override final  int? discNumber;
@override final  int? discTotal;
@override final  int? sourceFlags;
@override final  Uint8List? themeColorsBlob;
@override final  Uint8List? waveformBlob;
@override final  int? lastModifiedTime;
@override final  int? metadataTextScanned;
@override final  int? metadataImgScanned;
@override final  int? createdAt;
@override final  int? deletedAt;
 final  List<String>? _genres;
@override List<String>? get genres {
  final value = _genres;
  if (value == null) return null;
  if (_genres is EqualUnmodifiableListView) return _genres;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(value);
}

@override@JsonKey() final  bool isAppModified;
@override final  bool? hasArtwork;
@override final  int? bitrate;
@override final  int? sampleRate;
@override final  int? channels;
@override final  int? bitDepth;
@override final  String? format;
@override final  String? codec;
@override final  int? fileRating;
@override final  int? year;
@override final  double? trackLufs;
@override final  double? trackPeak;
@override final  double? albumLufs;
@override final  double? albumPeak;
@override final  int? loudnessSource;
@override final  int? loudnessAnalyzedAt;
@override@JsonKey() final  int artworkSource;
@override final  int? artworkUpdatedAt;

/// Create a copy of SongMetadata
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$SongMetadataCopyWith<_SongMetadata> get copyWith => __$SongMetadataCopyWithImpl<_SongMetadata>(this, _$identity);


@override
void debugFillProperties(DiagnosticPropertiesBuilder properties) {
  properties
    ..add(DiagnosticsProperty('type', 'SongMetadata'))
    ..add(DiagnosticsProperty('id', id))..add(DiagnosticsProperty('mediaId', mediaId))..add(DiagnosticsProperty('path', path))..add(DiagnosticsProperty('title', title))..add(DiagnosticsProperty('album', album))..add(DiagnosticsProperty('artist', artist))..add(DiagnosticsProperty('albumArtist', albumArtist))..add(DiagnosticsProperty('duration', duration))..add(DiagnosticsProperty('artworkPath', artworkPath))..add(DiagnosticsProperty('thumbnailPath', thumbnailPath))..add(DiagnosticsProperty('videoCoverPath', videoCoverPath))..add(DiagnosticsProperty('artworkWidth', artworkWidth))..add(DiagnosticsProperty('artworkHeight', artworkHeight))..add(DiagnosticsProperty('trackNumber', trackNumber))..add(DiagnosticsProperty('discNumber', discNumber))..add(DiagnosticsProperty('discTotal', discTotal))..add(DiagnosticsProperty('sourceFlags', sourceFlags))..add(DiagnosticsProperty('themeColorsBlob', themeColorsBlob))..add(DiagnosticsProperty('waveformBlob', waveformBlob))..add(DiagnosticsProperty('lastModifiedTime', lastModifiedTime))..add(DiagnosticsProperty('metadataTextScanned', metadataTextScanned))..add(DiagnosticsProperty('metadataImgScanned', metadataImgScanned))..add(DiagnosticsProperty('createdAt', createdAt))..add(DiagnosticsProperty('deletedAt', deletedAt))..add(DiagnosticsProperty('genres', genres))..add(DiagnosticsProperty('isAppModified', isAppModified))..add(DiagnosticsProperty('hasArtwork', hasArtwork))..add(DiagnosticsProperty('bitrate', bitrate))..add(DiagnosticsProperty('sampleRate', sampleRate))..add(DiagnosticsProperty('channels', channels))..add(DiagnosticsProperty('bitDepth', bitDepth))..add(DiagnosticsProperty('format', format))..add(DiagnosticsProperty('codec', codec))..add(DiagnosticsProperty('fileRating', fileRating))..add(DiagnosticsProperty('year', year))..add(DiagnosticsProperty('trackLufs', trackLufs))..add(DiagnosticsProperty('trackPeak', trackPeak))..add(DiagnosticsProperty('albumLufs', albumLufs))..add(DiagnosticsProperty('albumPeak', albumPeak))..add(DiagnosticsProperty('loudnessSource', loudnessSource))..add(DiagnosticsProperty('loudnessAnalyzedAt', loudnessAnalyzedAt))..add(DiagnosticsProperty('artworkSource', artworkSource))..add(DiagnosticsProperty('artworkUpdatedAt', artworkUpdatedAt));
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _SongMetadata&&(identical(other.id, id) || other.id == id)&&(identical(other.mediaId, mediaId) || other.mediaId == mediaId)&&(identical(other.path, path) || other.path == path)&&(identical(other.title, title) || other.title == title)&&(identical(other.album, album) || other.album == album)&&(identical(other.artist, artist) || other.artist == artist)&&(identical(other.albumArtist, albumArtist) || other.albumArtist == albumArtist)&&(identical(other.duration, duration) || other.duration == duration)&&(identical(other.artworkPath, artworkPath) || other.artworkPath == artworkPath)&&(identical(other.thumbnailPath, thumbnailPath) || other.thumbnailPath == thumbnailPath)&&(identical(other.videoCoverPath, videoCoverPath) || other.videoCoverPath == videoCoverPath)&&(identical(other.artworkWidth, artworkWidth) || other.artworkWidth == artworkWidth)&&(identical(other.artworkHeight, artworkHeight) || other.artworkHeight == artworkHeight)&&(identical(other.trackNumber, trackNumber) || other.trackNumber == trackNumber)&&(identical(other.discNumber, discNumber) || other.discNumber == discNumber)&&(identical(other.discTotal, discTotal) || other.discTotal == discTotal)&&(identical(other.sourceFlags, sourceFlags) || other.sourceFlags == sourceFlags)&&const DeepCollectionEquality().equals(other.themeColorsBlob, themeColorsBlob)&&const DeepCollectionEquality().equals(other.waveformBlob, waveformBlob)&&(identical(other.lastModifiedTime, lastModifiedTime) || other.lastModifiedTime == lastModifiedTime)&&(identical(other.metadataTextScanned, metadataTextScanned) || other.metadataTextScanned == metadataTextScanned)&&(identical(other.metadataImgScanned, metadataImgScanned) || other.metadataImgScanned == metadataImgScanned)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.deletedAt, deletedAt) || other.deletedAt == deletedAt)&&const DeepCollectionEquality().equals(other._genres, _genres)&&(identical(other.isAppModified, isAppModified) || other.isAppModified == isAppModified)&&(identical(other.hasArtwork, hasArtwork) || other.hasArtwork == hasArtwork)&&(identical(other.bitrate, bitrate) || other.bitrate == bitrate)&&(identical(other.sampleRate, sampleRate) || other.sampleRate == sampleRate)&&(identical(other.channels, channels) || other.channels == channels)&&(identical(other.bitDepth, bitDepth) || other.bitDepth == bitDepth)&&(identical(other.format, format) || other.format == format)&&(identical(other.codec, codec) || other.codec == codec)&&(identical(other.fileRating, fileRating) || other.fileRating == fileRating)&&(identical(other.year, year) || other.year == year)&&(identical(other.trackLufs, trackLufs) || other.trackLufs == trackLufs)&&(identical(other.trackPeak, trackPeak) || other.trackPeak == trackPeak)&&(identical(other.albumLufs, albumLufs) || other.albumLufs == albumLufs)&&(identical(other.albumPeak, albumPeak) || other.albumPeak == albumPeak)&&(identical(other.loudnessSource, loudnessSource) || other.loudnessSource == loudnessSource)&&(identical(other.loudnessAnalyzedAt, loudnessAnalyzedAt) || other.loudnessAnalyzedAt == loudnessAnalyzedAt)&&(identical(other.artworkSource, artworkSource) || other.artworkSource == artworkSource)&&(identical(other.artworkUpdatedAt, artworkUpdatedAt) || other.artworkUpdatedAt == artworkUpdatedAt));
}


@override
int get hashCode => Object.hashAll([runtimeType,id,mediaId,path,title,album,artist,albumArtist,duration,artworkPath,thumbnailPath,videoCoverPath,artworkWidth,artworkHeight,trackNumber,discNumber,discTotal,sourceFlags,const DeepCollectionEquality().hash(themeColorsBlob),const DeepCollectionEquality().hash(waveformBlob),lastModifiedTime,metadataTextScanned,metadataImgScanned,createdAt,deletedAt,const DeepCollectionEquality().hash(_genres),isAppModified,hasArtwork,bitrate,sampleRate,channels,bitDepth,format,codec,fileRating,year,trackLufs,trackPeak,albumLufs,albumPeak,loudnessSource,loudnessAnalyzedAt,artworkSource,artworkUpdatedAt]);

@override
String toString({ DiagnosticLevel minLevel = DiagnosticLevel.info }) {
  return 'SongMetadata(id: $id, mediaId: $mediaId, path: $path, title: $title, album: $album, artist: $artist, albumArtist: $albumArtist, duration: $duration, artworkPath: $artworkPath, thumbnailPath: $thumbnailPath, videoCoverPath: $videoCoverPath, artworkWidth: $artworkWidth, artworkHeight: $artworkHeight, trackNumber: $trackNumber, discNumber: $discNumber, discTotal: $discTotal, sourceFlags: $sourceFlags, themeColorsBlob: $themeColorsBlob, waveformBlob: $waveformBlob, lastModifiedTime: $lastModifiedTime, metadataTextScanned: $metadataTextScanned, metadataImgScanned: $metadataImgScanned, createdAt: $createdAt, deletedAt: $deletedAt, genres: $genres, isAppModified: $isAppModified, hasArtwork: $hasArtwork, bitrate: $bitrate, sampleRate: $sampleRate, channels: $channels, bitDepth: $bitDepth, format: $format, codec: $codec, fileRating: $fileRating, year: $year, trackLufs: $trackLufs, trackPeak: $trackPeak, albumLufs: $albumLufs, albumPeak: $albumPeak, loudnessSource: $loudnessSource, loudnessAnalyzedAt: $loudnessAnalyzedAt, artworkSource: $artworkSource, artworkUpdatedAt: $artworkUpdatedAt)';
}


}

/// @nodoc
abstract mixin class _$SongMetadataCopyWith<$Res> implements $SongMetadataCopyWith<$Res> {
  factory _$SongMetadataCopyWith(_SongMetadata value, $Res Function(_SongMetadata) _then) = __$SongMetadataCopyWithImpl;
@override @useResult
$Res call({
 int? id, int? mediaId, String path, String title, String album, String artist, String? albumArtist, int? duration, String? artworkPath, String? thumbnailPath, String? videoCoverPath, int? artworkWidth, int? artworkHeight, int? trackNumber, int? discNumber, int? discTotal, int? sourceFlags, Uint8List? themeColorsBlob, Uint8List? waveformBlob, int? lastModifiedTime, int? metadataTextScanned, int? metadataImgScanned, int? createdAt, int? deletedAt, List<String>? genres, bool isAppModified, bool? hasArtwork, int? bitrate, int? sampleRate, int? channels, int? bitDepth, String? format, String? codec, int? fileRating, int? year, double? trackLufs, double? trackPeak, double? albumLufs, double? albumPeak, int? loudnessSource, int? loudnessAnalyzedAt, int artworkSource, int? artworkUpdatedAt
});




}
/// @nodoc
class __$SongMetadataCopyWithImpl<$Res>
    implements _$SongMetadataCopyWith<$Res> {
  __$SongMetadataCopyWithImpl(this._self, this._then);

  final _SongMetadata _self;
  final $Res Function(_SongMetadata) _then;

/// Create a copy of SongMetadata
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = freezed,Object? mediaId = freezed,Object? path = null,Object? title = null,Object? album = null,Object? artist = null,Object? albumArtist = freezed,Object? duration = freezed,Object? artworkPath = freezed,Object? thumbnailPath = freezed,Object? videoCoverPath = freezed,Object? artworkWidth = freezed,Object? artworkHeight = freezed,Object? trackNumber = freezed,Object? discNumber = freezed,Object? discTotal = freezed,Object? sourceFlags = freezed,Object? themeColorsBlob = freezed,Object? waveformBlob = freezed,Object? lastModifiedTime = freezed,Object? metadataTextScanned = freezed,Object? metadataImgScanned = freezed,Object? createdAt = freezed,Object? deletedAt = freezed,Object? genres = freezed,Object? isAppModified = null,Object? hasArtwork = freezed,Object? bitrate = freezed,Object? sampleRate = freezed,Object? channels = freezed,Object? bitDepth = freezed,Object? format = freezed,Object? codec = freezed,Object? fileRating = freezed,Object? year = freezed,Object? trackLufs = freezed,Object? trackPeak = freezed,Object? albumLufs = freezed,Object? albumPeak = freezed,Object? loudnessSource = freezed,Object? loudnessAnalyzedAt = freezed,Object? artworkSource = null,Object? artworkUpdatedAt = freezed,}) {
  return _then(_SongMetadata(
id: freezed == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int?,mediaId: freezed == mediaId ? _self.mediaId : mediaId // ignore: cast_nullable_to_non_nullable
as int?,path: null == path ? _self.path : path // ignore: cast_nullable_to_non_nullable
as String,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,album: null == album ? _self.album : album // ignore: cast_nullable_to_non_nullable
as String,artist: null == artist ? _self.artist : artist // ignore: cast_nullable_to_non_nullable
as String,albumArtist: freezed == albumArtist ? _self.albumArtist : albumArtist // ignore: cast_nullable_to_non_nullable
as String?,duration: freezed == duration ? _self.duration : duration // ignore: cast_nullable_to_non_nullable
as int?,artworkPath: freezed == artworkPath ? _self.artworkPath : artworkPath // ignore: cast_nullable_to_non_nullable
as String?,thumbnailPath: freezed == thumbnailPath ? _self.thumbnailPath : thumbnailPath // ignore: cast_nullable_to_non_nullable
as String?,videoCoverPath: freezed == videoCoverPath ? _self.videoCoverPath : videoCoverPath // ignore: cast_nullable_to_non_nullable
as String?,artworkWidth: freezed == artworkWidth ? _self.artworkWidth : artworkWidth // ignore: cast_nullable_to_non_nullable
as int?,artworkHeight: freezed == artworkHeight ? _self.artworkHeight : artworkHeight // ignore: cast_nullable_to_non_nullable
as int?,trackNumber: freezed == trackNumber ? _self.trackNumber : trackNumber // ignore: cast_nullable_to_non_nullable
as int?,discNumber: freezed == discNumber ? _self.discNumber : discNumber // ignore: cast_nullable_to_non_nullable
as int?,discTotal: freezed == discTotal ? _self.discTotal : discTotal // ignore: cast_nullable_to_non_nullable
as int?,sourceFlags: freezed == sourceFlags ? _self.sourceFlags : sourceFlags // ignore: cast_nullable_to_non_nullable
as int?,themeColorsBlob: freezed == themeColorsBlob ? _self.themeColorsBlob : themeColorsBlob // ignore: cast_nullable_to_non_nullable
as Uint8List?,waveformBlob: freezed == waveformBlob ? _self.waveformBlob : waveformBlob // ignore: cast_nullable_to_non_nullable
as Uint8List?,lastModifiedTime: freezed == lastModifiedTime ? _self.lastModifiedTime : lastModifiedTime // ignore: cast_nullable_to_non_nullable
as int?,metadataTextScanned: freezed == metadataTextScanned ? _self.metadataTextScanned : metadataTextScanned // ignore: cast_nullable_to_non_nullable
as int?,metadataImgScanned: freezed == metadataImgScanned ? _self.metadataImgScanned : metadataImgScanned // ignore: cast_nullable_to_non_nullable
as int?,createdAt: freezed == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as int?,deletedAt: freezed == deletedAt ? _self.deletedAt : deletedAt // ignore: cast_nullable_to_non_nullable
as int?,genres: freezed == genres ? _self._genres : genres // ignore: cast_nullable_to_non_nullable
as List<String>?,isAppModified: null == isAppModified ? _self.isAppModified : isAppModified // ignore: cast_nullable_to_non_nullable
as bool,hasArtwork: freezed == hasArtwork ? _self.hasArtwork : hasArtwork // ignore: cast_nullable_to_non_nullable
as bool?,bitrate: freezed == bitrate ? _self.bitrate : bitrate // ignore: cast_nullable_to_non_nullable
as int?,sampleRate: freezed == sampleRate ? _self.sampleRate : sampleRate // ignore: cast_nullable_to_non_nullable
as int?,channels: freezed == channels ? _self.channels : channels // ignore: cast_nullable_to_non_nullable
as int?,bitDepth: freezed == bitDepth ? _self.bitDepth : bitDepth // ignore: cast_nullable_to_non_nullable
as int?,format: freezed == format ? _self.format : format // ignore: cast_nullable_to_non_nullable
as String?,codec: freezed == codec ? _self.codec : codec // ignore: cast_nullable_to_non_nullable
as String?,fileRating: freezed == fileRating ? _self.fileRating : fileRating // ignore: cast_nullable_to_non_nullable
as int?,year: freezed == year ? _self.year : year // ignore: cast_nullable_to_non_nullable
as int?,trackLufs: freezed == trackLufs ? _self.trackLufs : trackLufs // ignore: cast_nullable_to_non_nullable
as double?,trackPeak: freezed == trackPeak ? _self.trackPeak : trackPeak // ignore: cast_nullable_to_non_nullable
as double?,albumLufs: freezed == albumLufs ? _self.albumLufs : albumLufs // ignore: cast_nullable_to_non_nullable
as double?,albumPeak: freezed == albumPeak ? _self.albumPeak : albumPeak // ignore: cast_nullable_to_non_nullable
as double?,loudnessSource: freezed == loudnessSource ? _self.loudnessSource : loudnessSource // ignore: cast_nullable_to_non_nullable
as int?,loudnessAnalyzedAt: freezed == loudnessAnalyzedAt ? _self.loudnessAnalyzedAt : loudnessAnalyzedAt // ignore: cast_nullable_to_non_nullable
as int?,artworkSource: null == artworkSource ? _self.artworkSource : artworkSource // ignore: cast_nullable_to_non_nullable
as int,artworkUpdatedAt: freezed == artworkUpdatedAt ? _self.artworkUpdatedAt : artworkUpdatedAt // ignore: cast_nullable_to_non_nullable
as int?,
  ));
}


}

// dart format on
