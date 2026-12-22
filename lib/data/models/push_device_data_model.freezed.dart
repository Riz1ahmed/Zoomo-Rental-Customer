// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'push_device_data_model.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$PushDeviceDataModel {

@JsonKey(includeFromJson: false, includeToJson: false) String get id; String? get clientId; String? get token; String? get platform; String? get deviceModel; String? get osVersion; String? get appVersion; bool? get enabled;@FirestoreTimestampConverter() Timestamp? get updatedAt;
/// Create a copy of PushDeviceDataModel
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PushDeviceDataModelCopyWith<PushDeviceDataModel> get copyWith => _$PushDeviceDataModelCopyWithImpl<PushDeviceDataModel>(this as PushDeviceDataModel, _$identity);

  /// Serializes this PushDeviceDataModel to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as PushDeviceDataModel;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PushDeviceDataModel&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.clientId, _this.clientId) || other.clientId == _this.clientId)&&(identical(other.token, _this.token) || other.token == _this.token)&&(identical(other.platform, _this.platform) || other.platform == _this.platform)&&(identical(other.deviceModel, _this.deviceModel) || other.deviceModel == _this.deviceModel)&&(identical(other.osVersion, _this.osVersion) || other.osVersion == _this.osVersion)&&(identical(other.appVersion, _this.appVersion) || other.appVersion == _this.appVersion)&&(identical(other.enabled, _this.enabled) || other.enabled == _this.enabled)&&(identical(other.updatedAt, _this.updatedAt) || other.updatedAt == _this.updatedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as PushDeviceDataModel;
  return Object.hash(runtimeType,_this.id,_this.clientId,_this.token,_this.platform,_this.deviceModel,_this.osVersion,_this.appVersion,_this.enabled,_this.updatedAt);
}

@override
String toString() {
  final _this = this as PushDeviceDataModel;
  return 'PushDeviceDataModel(id: ${_this.id}, clientId: ${_this.clientId}, token: ${_this.token}, platform: ${_this.platform}, deviceModel: ${_this.deviceModel}, osVersion: ${_this.osVersion}, appVersion: ${_this.appVersion}, enabled: ${_this.enabled}, updatedAt: ${_this.updatedAt})';
}


}

/// @nodoc
abstract mixin class $PushDeviceDataModelCopyWith<$Res>  {
  factory $PushDeviceDataModelCopyWith(PushDeviceDataModel value, $Res Function(PushDeviceDataModel) _then) = _$PushDeviceDataModelCopyWithImpl;
@useResult
$Res call({
@JsonKey(includeFromJson: false, includeToJson: false) String id, String? clientId, String? token, String? platform, String? deviceModel, String? osVersion, String? appVersion, bool? enabled,@FirestoreTimestampConverter() Timestamp? updatedAt
});




}
/// @nodoc
class _$PushDeviceDataModelCopyWithImpl<$Res>
    implements $PushDeviceDataModelCopyWith<$Res> {
  _$PushDeviceDataModelCopyWithImpl(this._self, this._then);

  final PushDeviceDataModel _self;
  final $Res Function(PushDeviceDataModel) _then;

/// Create a copy of PushDeviceDataModel
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? clientId = freezed,Object? token = freezed,Object? platform = freezed,Object? deviceModel = freezed,Object? osVersion = freezed,Object? appVersion = freezed,Object? enabled = freezed,Object? updatedAt = freezed,}) {
  return _then(PushDeviceDataModel(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,clientId: freezed == clientId ? _self.clientId : clientId // ignore: cast_nullable_to_non_nullable
as String?,token: freezed == token ? _self.token : token // ignore: cast_nullable_to_non_nullable
as String?,platform: freezed == platform ? _self.platform : platform // ignore: cast_nullable_to_non_nullable
as String?,deviceModel: freezed == deviceModel ? _self.deviceModel : deviceModel // ignore: cast_nullable_to_non_nullable
as String?,osVersion: freezed == osVersion ? _self.osVersion : osVersion // ignore: cast_nullable_to_non_nullable
as String?,appVersion: freezed == appVersion ? _self.appVersion : appVersion // ignore: cast_nullable_to_non_nullable
as String?,enabled: freezed == enabled ? _self.enabled : enabled // ignore: cast_nullable_to_non_nullable
as bool?,updatedAt: freezed == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as Timestamp?,
  ));
}

}


/// Adds pattern-matching-related methods to [PushDeviceDataModel].
extension PushDeviceDataModelPatterns on PushDeviceDataModel {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PushDeviceDataModel value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PushDeviceDataModel() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PushDeviceDataModel value)  $default,){
final _that = this;
switch (_that) {
case _PushDeviceDataModel():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PushDeviceDataModel value)?  $default,){
final _that = this;
switch (_that) {
case _PushDeviceDataModel() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(includeFromJson: false, includeToJson: false)  String id,  String? clientId,  String? token,  String? platform,  String? deviceModel,  String? osVersion,  String? appVersion,  bool? enabled, @FirestoreTimestampConverter()  Timestamp? updatedAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PushDeviceDataModel() when $default != null:
return $default(_that.id,_that.clientId,_that.token,_that.platform,_that.deviceModel,_that.osVersion,_that.appVersion,_that.enabled,_that.updatedAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(includeFromJson: false, includeToJson: false)  String id,  String? clientId,  String? token,  String? platform,  String? deviceModel,  String? osVersion,  String? appVersion,  bool? enabled, @FirestoreTimestampConverter()  Timestamp? updatedAt)  $default,) {final _that = this;
switch (_that) {
case _PushDeviceDataModel():
return $default(_that.id,_that.clientId,_that.token,_that.platform,_that.deviceModel,_that.osVersion,_that.appVersion,_that.enabled,_that.updatedAt);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(includeFromJson: false, includeToJson: false)  String id,  String? clientId,  String? token,  String? platform,  String? deviceModel,  String? osVersion,  String? appVersion,  bool? enabled, @FirestoreTimestampConverter()  Timestamp? updatedAt)?  $default,) {final _that = this;
switch (_that) {
case _PushDeviceDataModel() when $default != null:
return $default(_that.id,_that.clientId,_that.token,_that.platform,_that.deviceModel,_that.osVersion,_that.appVersion,_that.enabled,_that.updatedAt);case _:
  return null;

}
}

}

/// @nodoc

@JsonSerializable(includeIfNull: false)
class _PushDeviceDataModel extends PushDeviceDataModel {
  const _PushDeviceDataModel({@JsonKey(includeFromJson: false, includeToJson: false) this.id = '', this.clientId, this.token, this.platform, this.deviceModel, this.osVersion, this.appVersion, this.enabled, @FirestoreTimestampConverter() this.updatedAt}): super._();
  factory _PushDeviceDataModel.fromJson(Map<String, dynamic> json) => _$PushDeviceDataModelFromJson(json);

@override@JsonKey(includeFromJson: false, includeToJson: false) final  String id;
@override final  String? clientId;
@override final  String? token;
@override final  String? platform;
@override final  String? deviceModel;
@override final  String? osVersion;
@override final  String? appVersion;
@override final  bool? enabled;
@override@FirestoreTimestampConverter() final  Timestamp? updatedAt;

/// Create a copy of PushDeviceDataModel
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PushDeviceDataModelCopyWith<_PushDeviceDataModel> get copyWith => __$PushDeviceDataModelCopyWithImpl<_PushDeviceDataModel>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$PushDeviceDataModelToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _PushDeviceDataModel&&(identical(other.id, id) || other.id == id)&&(identical(other.clientId, clientId) || other.clientId == clientId)&&(identical(other.token, token) || other.token == token)&&(identical(other.platform, platform) || other.platform == platform)&&(identical(other.deviceModel, deviceModel) || other.deviceModel == deviceModel)&&(identical(other.osVersion, osVersion) || other.osVersion == osVersion)&&(identical(other.appVersion, appVersion) || other.appVersion == appVersion)&&(identical(other.enabled, enabled) || other.enabled == enabled)&&(identical(other.updatedAt, updatedAt) || other.updatedAt == updatedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,clientId,token,platform,deviceModel,osVersion,appVersion,enabled,updatedAt);
}

@override
String toString() {
    return 'PushDeviceDataModel(id: $id, clientId: $clientId, token: $token, platform: $platform, deviceModel: $deviceModel, osVersion: $osVersion, appVersion: $appVersion, enabled: $enabled, updatedAt: $updatedAt)';
}


}

/// @nodoc
abstract mixin class _$PushDeviceDataModelCopyWith<$Res> implements $PushDeviceDataModelCopyWith<$Res> {
  factory _$PushDeviceDataModelCopyWith(_PushDeviceDataModel value, $Res Function(_PushDeviceDataModel) _then) = __$PushDeviceDataModelCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(includeFromJson: false, includeToJson: false) String id, String? clientId, String? token, String? platform, String? deviceModel, String? osVersion, String? appVersion, bool? enabled,@FirestoreTimestampConverter() Timestamp? updatedAt
});




}
/// @nodoc
class __$PushDeviceDataModelCopyWithImpl<$Res>
    implements _$PushDeviceDataModelCopyWith<$Res> {
  __$PushDeviceDataModelCopyWithImpl(this._self, this._then);

  final _PushDeviceDataModel _self;
  final $Res Function(_PushDeviceDataModel) _then;

/// Create a copy of PushDeviceDataModel
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? clientId = freezed,Object? token = freezed,Object? platform = freezed,Object? deviceModel = freezed,Object? osVersion = freezed,Object? appVersion = freezed,Object? enabled = freezed,Object? updatedAt = freezed,}) {
  return _then(_PushDeviceDataModel(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,clientId: freezed == clientId ? _self.clientId : clientId // ignore: cast_nullable_to_non_nullable
as String?,token: freezed == token ? _self.token : token // ignore: cast_nullable_to_non_nullable
as String?,platform: freezed == platform ? _self.platform : platform // ignore: cast_nullable_to_non_nullable
as String?,deviceModel: freezed == deviceModel ? _self.deviceModel : deviceModel // ignore: cast_nullable_to_non_nullable
as String?,osVersion: freezed == osVersion ? _self.osVersion : osVersion // ignore: cast_nullable_to_non_nullable
as String?,appVersion: freezed == appVersion ? _self.appVersion : appVersion // ignore: cast_nullable_to_non_nullable
as String?,enabled: freezed == enabled ? _self.enabled : enabled // ignore: cast_nullable_to_non_nullable
as bool?,updatedAt: freezed == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as Timestamp?,
  ));
}


}

// dart format on
