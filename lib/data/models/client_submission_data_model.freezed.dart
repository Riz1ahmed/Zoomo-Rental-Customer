// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'client_submission_data_model.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$ClientSubmissionDataModel {

 String? get status; String? get infoSubmissionId; String? get passportUrl; String? get recepisseUrl; String? get domicileUrl;
/// Create a copy of ClientSubmissionDataModel
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ClientSubmissionDataModelCopyWith<ClientSubmissionDataModel> get copyWith => _$ClientSubmissionDataModelCopyWithImpl<ClientSubmissionDataModel>(this as ClientSubmissionDataModel, _$identity);

  /// Serializes this ClientSubmissionDataModel to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as ClientSubmissionDataModel;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ClientSubmissionDataModel&&(identical(other.status, _this.status) || other.status == _this.status)&&(identical(other.infoSubmissionId, _this.infoSubmissionId) || other.infoSubmissionId == _this.infoSubmissionId)&&(identical(other.passportUrl, _this.passportUrl) || other.passportUrl == _this.passportUrl)&&(identical(other.recepisseUrl, _this.recepisseUrl) || other.recepisseUrl == _this.recepisseUrl)&&(identical(other.domicileUrl, _this.domicileUrl) || other.domicileUrl == _this.domicileUrl));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as ClientSubmissionDataModel;
  return Object.hash(runtimeType,_this.status,_this.infoSubmissionId,_this.passportUrl,_this.recepisseUrl,_this.domicileUrl);
}

@override
String toString() {
  final _this = this as ClientSubmissionDataModel;
  return 'ClientSubmissionDataModel(status: ${_this.status}, infoSubmissionId: ${_this.infoSubmissionId}, passportUrl: ${_this.passportUrl}, recepisseUrl: ${_this.recepisseUrl}, domicileUrl: ${_this.domicileUrl})';
}


}

/// @nodoc
abstract mixin class $ClientSubmissionDataModelCopyWith<$Res>  {
  factory $ClientSubmissionDataModelCopyWith(ClientSubmissionDataModel value, $Res Function(ClientSubmissionDataModel) _then) = _$ClientSubmissionDataModelCopyWithImpl;
@useResult
$Res call({
 String? status, String? infoSubmissionId, String? passportUrl, String? recepisseUrl, String? domicileUrl
});




}
/// @nodoc
class _$ClientSubmissionDataModelCopyWithImpl<$Res>
    implements $ClientSubmissionDataModelCopyWith<$Res> {
  _$ClientSubmissionDataModelCopyWithImpl(this._self, this._then);

  final ClientSubmissionDataModel _self;
  final $Res Function(ClientSubmissionDataModel) _then;

/// Create a copy of ClientSubmissionDataModel
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? status = freezed,Object? infoSubmissionId = freezed,Object? passportUrl = freezed,Object? recepisseUrl = freezed,Object? domicileUrl = freezed,}) {
  return _then(ClientSubmissionDataModel(
status: freezed == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as String?,infoSubmissionId: freezed == infoSubmissionId ? _self.infoSubmissionId : infoSubmissionId // ignore: cast_nullable_to_non_nullable
as String?,passportUrl: freezed == passportUrl ? _self.passportUrl : passportUrl // ignore: cast_nullable_to_non_nullable
as String?,recepisseUrl: freezed == recepisseUrl ? _self.recepisseUrl : recepisseUrl // ignore: cast_nullable_to_non_nullable
as String?,domicileUrl: freezed == domicileUrl ? _self.domicileUrl : domicileUrl // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [ClientSubmissionDataModel].
extension ClientSubmissionDataModelPatterns on ClientSubmissionDataModel {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ClientSubmissionDataModel value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ClientSubmissionDataModel() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ClientSubmissionDataModel value)  $default,){
final _that = this;
switch (_that) {
case _ClientSubmissionDataModel():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ClientSubmissionDataModel value)?  $default,){
final _that = this;
switch (_that) {
case _ClientSubmissionDataModel() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String? status,  String? infoSubmissionId,  String? passportUrl,  String? recepisseUrl,  String? domicileUrl)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ClientSubmissionDataModel() when $default != null:
return $default(_that.status,_that.infoSubmissionId,_that.passportUrl,_that.recepisseUrl,_that.domicileUrl);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String? status,  String? infoSubmissionId,  String? passportUrl,  String? recepisseUrl,  String? domicileUrl)  $default,) {final _that = this;
switch (_that) {
case _ClientSubmissionDataModel():
return $default(_that.status,_that.infoSubmissionId,_that.passportUrl,_that.recepisseUrl,_that.domicileUrl);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String? status,  String? infoSubmissionId,  String? passportUrl,  String? recepisseUrl,  String? domicileUrl)?  $default,) {final _that = this;
switch (_that) {
case _ClientSubmissionDataModel() when $default != null:
return $default(_that.status,_that.infoSubmissionId,_that.passportUrl,_that.recepisseUrl,_that.domicileUrl);case _:
  return null;

}
}

}

/// @nodoc

@JsonSerializable(includeIfNull: false)
class _ClientSubmissionDataModel extends ClientSubmissionDataModel {
  const _ClientSubmissionDataModel({this.status, this.infoSubmissionId, this.passportUrl, this.recepisseUrl, this.domicileUrl}): super._();
  factory _ClientSubmissionDataModel.fromJson(Map<String, dynamic> json) => _$ClientSubmissionDataModelFromJson(json);

@override final  String? status;
@override final  String? infoSubmissionId;
@override final  String? passportUrl;
@override final  String? recepisseUrl;
@override final  String? domicileUrl;

/// Create a copy of ClientSubmissionDataModel
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ClientSubmissionDataModelCopyWith<_ClientSubmissionDataModel> get copyWith => __$ClientSubmissionDataModelCopyWithImpl<_ClientSubmissionDataModel>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ClientSubmissionDataModelToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ClientSubmissionDataModel&&(identical(other.status, status) || other.status == status)&&(identical(other.infoSubmissionId, infoSubmissionId) || other.infoSubmissionId == infoSubmissionId)&&(identical(other.passportUrl, passportUrl) || other.passportUrl == passportUrl)&&(identical(other.recepisseUrl, recepisseUrl) || other.recepisseUrl == recepisseUrl)&&(identical(other.domicileUrl, domicileUrl) || other.domicileUrl == domicileUrl));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,status,infoSubmissionId,passportUrl,recepisseUrl,domicileUrl);
}

@override
String toString() {
    return 'ClientSubmissionDataModel(status: $status, infoSubmissionId: $infoSubmissionId, passportUrl: $passportUrl, recepisseUrl: $recepisseUrl, domicileUrl: $domicileUrl)';
}


}

/// @nodoc
abstract mixin class _$ClientSubmissionDataModelCopyWith<$Res> implements $ClientSubmissionDataModelCopyWith<$Res> {
  factory _$ClientSubmissionDataModelCopyWith(_ClientSubmissionDataModel value, $Res Function(_ClientSubmissionDataModel) _then) = __$ClientSubmissionDataModelCopyWithImpl;
@override @useResult
$Res call({
 String? status, String? infoSubmissionId, String? passportUrl, String? recepisseUrl, String? domicileUrl
});




}
/// @nodoc
class __$ClientSubmissionDataModelCopyWithImpl<$Res>
    implements _$ClientSubmissionDataModelCopyWith<$Res> {
  __$ClientSubmissionDataModelCopyWithImpl(this._self, this._then);

  final _ClientSubmissionDataModel _self;
  final $Res Function(_ClientSubmissionDataModel) _then;

/// Create a copy of ClientSubmissionDataModel
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? status = freezed,Object? infoSubmissionId = freezed,Object? passportUrl = freezed,Object? recepisseUrl = freezed,Object? domicileUrl = freezed,}) {
  return _then(_ClientSubmissionDataModel(
status: freezed == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as String?,infoSubmissionId: freezed == infoSubmissionId ? _self.infoSubmissionId : infoSubmissionId // ignore: cast_nullable_to_non_nullable
as String?,passportUrl: freezed == passportUrl ? _self.passportUrl : passportUrl // ignore: cast_nullable_to_non_nullable
as String?,recepisseUrl: freezed == recepisseUrl ? _self.recepisseUrl : recepisseUrl // ignore: cast_nullable_to_non_nullable
as String?,domicileUrl: freezed == domicileUrl ? _self.domicileUrl : domicileUrl // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
