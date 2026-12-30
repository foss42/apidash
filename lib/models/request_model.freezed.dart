// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'request_model.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$RequestModel {

 String get id; APIType get apiType; String get name; String get description;@JsonKey(includeToJson: false) dynamic get requestTabIndex; HttpRequestModel? get httpRequestModel; int? get responseStatus; String? get message; HttpResponseModel? get httpResponseModel;@JsonKey(includeToJson: false) bool get isWorking;@JsonKey(includeToJson: false) DateTime? get sendingTime;@JsonKey(includeToJson: false) bool get isStreaming; String? get preRequestScript; String? get postRequestScript; AIRequestModel? get aiRequestModel; WebSocketRequestModel? get wsRequestModel; MQTTRequestModel? get mqttRequestModel; GrpcRequestModel? get grpcRequestModel;
/// Create a copy of RequestModel
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$RequestModelCopyWith<RequestModel> get copyWith => _$RequestModelCopyWithImpl<RequestModel>(this as RequestModel, _$identity);

  /// Serializes this RequestModel to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as RequestModel;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is RequestModel&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.apiType, _this.apiType) || other.apiType == _this.apiType)&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.description, _this.description) || other.description == _this.description)&&const DeepCollectionEquality().equals(other.requestTabIndex, _this.requestTabIndex)&&(identical(other.httpRequestModel, _this.httpRequestModel) || other.httpRequestModel == _this.httpRequestModel)&&(identical(other.responseStatus, _this.responseStatus) || other.responseStatus == _this.responseStatus)&&(identical(other.message, _this.message) || other.message == _this.message)&&(identical(other.httpResponseModel, _this.httpResponseModel) || other.httpResponseModel == _this.httpResponseModel)&&(identical(other.isWorking, _this.isWorking) || other.isWorking == _this.isWorking)&&(identical(other.sendingTime, _this.sendingTime) || other.sendingTime == _this.sendingTime)&&(identical(other.isStreaming, _this.isStreaming) || other.isStreaming == _this.isStreaming)&&(identical(other.preRequestScript, _this.preRequestScript) || other.preRequestScript == _this.preRequestScript)&&(identical(other.postRequestScript, _this.postRequestScript) || other.postRequestScript == _this.postRequestScript)&&(identical(other.aiRequestModel, _this.aiRequestModel) || other.aiRequestModel == _this.aiRequestModel)&&(identical(other.wsRequestModel, _this.wsRequestModel) || other.wsRequestModel == _this.wsRequestModel)&&(identical(other.mqttRequestModel, _this.mqttRequestModel) || other.mqttRequestModel == _this.mqttRequestModel)&&(identical(other.grpcRequestModel, _this.grpcRequestModel) || other.grpcRequestModel == _this.grpcRequestModel));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as RequestModel;
  return Object.hash(runtimeType,_this.id,_this.apiType,_this.name,_this.description,const DeepCollectionEquality().hash(_this.requestTabIndex),_this.httpRequestModel,_this.responseStatus,_this.message,_this.httpResponseModel,_this.isWorking,_this.sendingTime,_this.isStreaming,_this.preRequestScript,_this.postRequestScript,_this.aiRequestModel,_this.wsRequestModel,_this.mqttRequestModel,_this.grpcRequestModel);
}

@override
String toString() {
  final _this = this as RequestModel;
  return 'RequestModel(id: ${_this.id}, apiType: ${_this.apiType}, name: ${_this.name}, description: ${_this.description}, requestTabIndex: ${_this.requestTabIndex}, httpRequestModel: ${_this.httpRequestModel}, responseStatus: ${_this.responseStatus}, message: ${_this.message}, httpResponseModel: ${_this.httpResponseModel}, isWorking: ${_this.isWorking}, sendingTime: ${_this.sendingTime}, isStreaming: ${_this.isStreaming}, preRequestScript: ${_this.preRequestScript}, postRequestScript: ${_this.postRequestScript}, aiRequestModel: ${_this.aiRequestModel}, wsRequestModel: ${_this.wsRequestModel}, mqttRequestModel: ${_this.mqttRequestModel}, grpcRequestModel: ${_this.grpcRequestModel})';
}


}

/// @nodoc
abstract mixin class $RequestModelCopyWith<$Res>  {
  factory $RequestModelCopyWith(RequestModel value, $Res Function(RequestModel) _then) = _$RequestModelCopyWithImpl;
@useResult
$Res call({
 String id, APIType apiType, String name, String description,@JsonKey(includeToJson: false) dynamic requestTabIndex, HttpRequestModel? httpRequestModel, int? responseStatus, String? message, HttpResponseModel? httpResponseModel,@JsonKey(includeToJson: false) bool isWorking,@JsonKey(includeToJson: false) DateTime? sendingTime,@JsonKey(includeToJson: false) bool isStreaming, String? preRequestScript, String? postRequestScript, AIRequestModel? aiRequestModel, WebSocketRequestModel? wsRequestModel, MQTTRequestModel? mqttRequestModel, GrpcRequestModel? grpcRequestModel
});


$HttpRequestModelCopyWith<$Res>? get httpRequestModel;$HttpResponseModelCopyWith<$Res>? get httpResponseModel;$AIRequestModelCopyWith<$Res>? get aiRequestModel;$WebSocketRequestModelCopyWith<$Res>? get wsRequestModel;$MQTTRequestModelCopyWith<$Res>? get mqttRequestModel;$GrpcRequestModelCopyWith<$Res>? get grpcRequestModel;

}
/// @nodoc
class _$RequestModelCopyWithImpl<$Res>
    implements $RequestModelCopyWith<$Res> {
  _$RequestModelCopyWithImpl(this._self, this._then);

  final RequestModel _self;
  final $Res Function(RequestModel) _then;

/// Create a copy of RequestModel
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? apiType = null,Object? name = null,Object? description = null,Object? requestTabIndex = freezed,Object? httpRequestModel = freezed,Object? responseStatus = freezed,Object? message = freezed,Object? httpResponseModel = freezed,Object? isWorking = null,Object? sendingTime = freezed,Object? isStreaming = null,Object? preRequestScript = freezed,Object? postRequestScript = freezed,Object? aiRequestModel = freezed,Object? wsRequestModel = freezed,Object? mqttRequestModel = freezed,Object? grpcRequestModel = freezed,}) {
  return _then(RequestModel(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,apiType: null == apiType ? _self.apiType : apiType // ignore: cast_nullable_to_non_nullable
as APIType,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,description: null == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String,requestTabIndex: freezed == requestTabIndex ? _self.requestTabIndex : requestTabIndex // ignore: cast_nullable_to_non_nullable
as dynamic,httpRequestModel: freezed == httpRequestModel ? _self.httpRequestModel : httpRequestModel // ignore: cast_nullable_to_non_nullable
as HttpRequestModel?,responseStatus: freezed == responseStatus ? _self.responseStatus : responseStatus // ignore: cast_nullable_to_non_nullable
as int?,message: freezed == message ? _self.message : message // ignore: cast_nullable_to_non_nullable
as String?,httpResponseModel: freezed == httpResponseModel ? _self.httpResponseModel : httpResponseModel // ignore: cast_nullable_to_non_nullable
as HttpResponseModel?,isWorking: null == isWorking ? _self.isWorking : isWorking // ignore: cast_nullable_to_non_nullable
as bool,sendingTime: freezed == sendingTime ? _self.sendingTime : sendingTime // ignore: cast_nullable_to_non_nullable
as DateTime?,isStreaming: null == isStreaming ? _self.isStreaming : isStreaming // ignore: cast_nullable_to_non_nullable
as bool,preRequestScript: freezed == preRequestScript ? _self.preRequestScript : preRequestScript // ignore: cast_nullable_to_non_nullable
as String?,postRequestScript: freezed == postRequestScript ? _self.postRequestScript : postRequestScript // ignore: cast_nullable_to_non_nullable
as String?,aiRequestModel: freezed == aiRequestModel ? _self.aiRequestModel : aiRequestModel // ignore: cast_nullable_to_non_nullable
as AIRequestModel?,wsRequestModel: freezed == wsRequestModel ? _self.wsRequestModel : wsRequestModel // ignore: cast_nullable_to_non_nullable
as WebSocketRequestModel?,mqttRequestModel: freezed == mqttRequestModel ? _self.mqttRequestModel : mqttRequestModel // ignore: cast_nullable_to_non_nullable
as MQTTRequestModel?,grpcRequestModel: freezed == grpcRequestModel ? _self.grpcRequestModel : grpcRequestModel // ignore: cast_nullable_to_non_nullable
as GrpcRequestModel?,
  ));
}
/// Create a copy of RequestModel
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$HttpRequestModelCopyWith<$Res>? get httpRequestModel {
    if (_self.httpRequestModel == null) {
    return null;
  }

  return $HttpRequestModelCopyWith<$Res>(_self.httpRequestModel!, (value) {
    return _then(_self.copyWith(httpRequestModel: value));
  });
}/// Create a copy of RequestModel
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$HttpResponseModelCopyWith<$Res>? get httpResponseModel {
    if (_self.httpResponseModel == null) {
    return null;
  }

  return $HttpResponseModelCopyWith<$Res>(_self.httpResponseModel!, (value) {
    return _then(_self.copyWith(httpResponseModel: value));
  });
}/// Create a copy of RequestModel
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$AIRequestModelCopyWith<$Res>? get aiRequestModel {
    if (_self.aiRequestModel == null) {
    return null;
  }

  return $AIRequestModelCopyWith<$Res>(_self.aiRequestModel!, (value) {
    return _then(_self.copyWith(aiRequestModel: value));
  });
}/// Create a copy of RequestModel
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$WebSocketRequestModelCopyWith<$Res>? get wsRequestModel {
    if (_self.wsRequestModel == null) {
    return null;
  }

  return $WebSocketRequestModelCopyWith<$Res>(_self.wsRequestModel!, (value) {
    return _then(_self.copyWith(wsRequestModel: value));
  });
}/// Create a copy of RequestModel
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$MQTTRequestModelCopyWith<$Res>? get mqttRequestModel {
    if (_self.mqttRequestModel == null) {
    return null;
  }

  return $MQTTRequestModelCopyWith<$Res>(_self.mqttRequestModel!, (value) {
    return _then(_self.copyWith(mqttRequestModel: value));
  });
}/// Create a copy of RequestModel
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$GrpcRequestModelCopyWith<$Res>? get grpcRequestModel {
    if (_self.grpcRequestModel == null) {
    return null;
  }

  return $GrpcRequestModelCopyWith<$Res>(_self.grpcRequestModel!, (value) {
    return _then(_self.copyWith(grpcRequestModel: value));
  });
}
}


/// Adds pattern-matching-related methods to [RequestModel].
extension RequestModelPatterns on RequestModel {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _RequestModel value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _RequestModel() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _RequestModel value)  $default,){
final _that = this;
switch (_that) {
case _RequestModel():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _RequestModel value)?  $default,){
final _that = this;
switch (_that) {
case _RequestModel() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  APIType apiType,  String name,  String description, @JsonKey(includeToJson: false)  dynamic requestTabIndex,  HttpRequestModel? httpRequestModel,  int? responseStatus,  String? message,  HttpResponseModel? httpResponseModel, @JsonKey(includeToJson: false)  bool isWorking, @JsonKey(includeToJson: false)  DateTime? sendingTime, @JsonKey(includeToJson: false)  bool isStreaming,  String? preRequestScript,  String? postRequestScript,  AIRequestModel? aiRequestModel,  WebSocketRequestModel? wsRequestModel,  MQTTRequestModel? mqttRequestModel,  GrpcRequestModel? grpcRequestModel)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _RequestModel() when $default != null:
return $default(_that.id,_that.apiType,_that.name,_that.description,_that.requestTabIndex,_that.httpRequestModel,_that.responseStatus,_that.message,_that.httpResponseModel,_that.isWorking,_that.sendingTime,_that.isStreaming,_that.preRequestScript,_that.postRequestScript,_that.aiRequestModel,_that.wsRequestModel,_that.mqttRequestModel,_that.grpcRequestModel);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  APIType apiType,  String name,  String description, @JsonKey(includeToJson: false)  dynamic requestTabIndex,  HttpRequestModel? httpRequestModel,  int? responseStatus,  String? message,  HttpResponseModel? httpResponseModel, @JsonKey(includeToJson: false)  bool isWorking, @JsonKey(includeToJson: false)  DateTime? sendingTime, @JsonKey(includeToJson: false)  bool isStreaming,  String? preRequestScript,  String? postRequestScript,  AIRequestModel? aiRequestModel,  WebSocketRequestModel? wsRequestModel,  MQTTRequestModel? mqttRequestModel,  GrpcRequestModel? grpcRequestModel)  $default,) {final _that = this;
switch (_that) {
case _RequestModel():
return $default(_that.id,_that.apiType,_that.name,_that.description,_that.requestTabIndex,_that.httpRequestModel,_that.responseStatus,_that.message,_that.httpResponseModel,_that.isWorking,_that.sendingTime,_that.isStreaming,_that.preRequestScript,_that.postRequestScript,_that.aiRequestModel,_that.wsRequestModel,_that.mqttRequestModel,_that.grpcRequestModel);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  APIType apiType,  String name,  String description, @JsonKey(includeToJson: false)  dynamic requestTabIndex,  HttpRequestModel? httpRequestModel,  int? responseStatus,  String? message,  HttpResponseModel? httpResponseModel, @JsonKey(includeToJson: false)  bool isWorking, @JsonKey(includeToJson: false)  DateTime? sendingTime, @JsonKey(includeToJson: false)  bool isStreaming,  String? preRequestScript,  String? postRequestScript,  AIRequestModel? aiRequestModel,  WebSocketRequestModel? wsRequestModel,  MQTTRequestModel? mqttRequestModel,  GrpcRequestModel? grpcRequestModel)?  $default,) {final _that = this;
switch (_that) {
case _RequestModel() when $default != null:
return $default(_that.id,_that.apiType,_that.name,_that.description,_that.requestTabIndex,_that.httpRequestModel,_that.responseStatus,_that.message,_that.httpResponseModel,_that.isWorking,_that.sendingTime,_that.isStreaming,_that.preRequestScript,_that.postRequestScript,_that.aiRequestModel,_that.wsRequestModel,_that.mqttRequestModel,_that.grpcRequestModel);case _:
  return null;

}
}

}

/// @nodoc

@JsonSerializable(explicitToJson: true, anyMap: true)
class _RequestModel extends RequestModel {
  const _RequestModel({required this.id, this.apiType = APIType.rest, this.name = "", this.description = "", @JsonKey(includeToJson: false) this.requestTabIndex = 0, this.httpRequestModel, this.responseStatus, this.message, this.httpResponseModel, @JsonKey(includeToJson: false) this.isWorking = false, @JsonKey(includeToJson: false) this.sendingTime, @JsonKey(includeToJson: false) this.isStreaming = false, this.preRequestScript, this.postRequestScript, this.aiRequestModel, this.wsRequestModel, this.mqttRequestModel, this.grpcRequestModel}): super._();
  factory _RequestModel.fromJson(Map<String, dynamic> json) => _$RequestModelFromJson(json);

@override final  String id;
@override@JsonKey() final  APIType apiType;
@override@JsonKey() final  String name;
@override@JsonKey() final  String description;
@override@JsonKey(includeToJson: false) final  dynamic requestTabIndex;
@override final  HttpRequestModel? httpRequestModel;
@override final  int? responseStatus;
@override final  String? message;
@override final  HttpResponseModel? httpResponseModel;
@override@JsonKey(includeToJson: false) final  bool isWorking;
@override@JsonKey(includeToJson: false) final  DateTime? sendingTime;
@override@JsonKey(includeToJson: false) final  bool isStreaming;
@override final  String? preRequestScript;
@override final  String? postRequestScript;
@override final  AIRequestModel? aiRequestModel;
@override final  WebSocketRequestModel? wsRequestModel;
@override final  MQTTRequestModel? mqttRequestModel;
@override final  GrpcRequestModel? grpcRequestModel;

/// Create a copy of RequestModel
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$RequestModelCopyWith<_RequestModel> get copyWith => __$RequestModelCopyWithImpl<_RequestModel>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$RequestModelToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _RequestModel&&(identical(other.id, id) || other.id == id)&&(identical(other.apiType, apiType) || other.apiType == apiType)&&(identical(other.name, name) || other.name == name)&&(identical(other.description, description) || other.description == description)&&const DeepCollectionEquality().equals(other.requestTabIndex, requestTabIndex)&&(identical(other.httpRequestModel, httpRequestModel) || other.httpRequestModel == httpRequestModel)&&(identical(other.responseStatus, responseStatus) || other.responseStatus == responseStatus)&&(identical(other.message, message) || other.message == message)&&(identical(other.httpResponseModel, httpResponseModel) || other.httpResponseModel == httpResponseModel)&&(identical(other.isWorking, isWorking) || other.isWorking == isWorking)&&(identical(other.sendingTime, sendingTime) || other.sendingTime == sendingTime)&&(identical(other.isStreaming, isStreaming) || other.isStreaming == isStreaming)&&(identical(other.preRequestScript, preRequestScript) || other.preRequestScript == preRequestScript)&&(identical(other.postRequestScript, postRequestScript) || other.postRequestScript == postRequestScript)&&(identical(other.aiRequestModel, aiRequestModel) || other.aiRequestModel == aiRequestModel)&&(identical(other.wsRequestModel, wsRequestModel) || other.wsRequestModel == wsRequestModel)&&(identical(other.mqttRequestModel, mqttRequestModel) || other.mqttRequestModel == mqttRequestModel)&&(identical(other.grpcRequestModel, grpcRequestModel) || other.grpcRequestModel == grpcRequestModel));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,apiType,name,description,const DeepCollectionEquality().hash(requestTabIndex),httpRequestModel,responseStatus,message,httpResponseModel,isWorking,sendingTime,isStreaming,preRequestScript,postRequestScript,aiRequestModel,wsRequestModel,mqttRequestModel,grpcRequestModel);
}

@override
String toString() {
    return 'RequestModel(id: $id, apiType: $apiType, name: $name, description: $description, requestTabIndex: $requestTabIndex, httpRequestModel: $httpRequestModel, responseStatus: $responseStatus, message: $message, httpResponseModel: $httpResponseModel, isWorking: $isWorking, sendingTime: $sendingTime, isStreaming: $isStreaming, preRequestScript: $preRequestScript, postRequestScript: $postRequestScript, aiRequestModel: $aiRequestModel, wsRequestModel: $wsRequestModel, mqttRequestModel: $mqttRequestModel, grpcRequestModel: $grpcRequestModel)';
}


}

/// @nodoc
abstract mixin class _$RequestModelCopyWith<$Res> implements $RequestModelCopyWith<$Res> {
  factory _$RequestModelCopyWith(_RequestModel value, $Res Function(_RequestModel) _then) = __$RequestModelCopyWithImpl;
@override @useResult
$Res call({
 String id, APIType apiType, String name, String description,@JsonKey(includeToJson: false) dynamic requestTabIndex, HttpRequestModel? httpRequestModel, int? responseStatus, String? message, HttpResponseModel? httpResponseModel,@JsonKey(includeToJson: false) bool isWorking,@JsonKey(includeToJson: false) DateTime? sendingTime,@JsonKey(includeToJson: false) bool isStreaming, String? preRequestScript, String? postRequestScript, AIRequestModel? aiRequestModel, WebSocketRequestModel? wsRequestModel, MQTTRequestModel? mqttRequestModel, GrpcRequestModel? grpcRequestModel
});


@override $HttpRequestModelCopyWith<$Res>? get httpRequestModel;@override $HttpResponseModelCopyWith<$Res>? get httpResponseModel;@override $AIRequestModelCopyWith<$Res>? get aiRequestModel;@override $WebSocketRequestModelCopyWith<$Res>? get wsRequestModel;@override $MQTTRequestModelCopyWith<$Res>? get mqttRequestModel;@override $GrpcRequestModelCopyWith<$Res>? get grpcRequestModel;

}
/// @nodoc
class __$RequestModelCopyWithImpl<$Res>
    implements _$RequestModelCopyWith<$Res> {
  __$RequestModelCopyWithImpl(this._self, this._then);

  final _RequestModel _self;
  final $Res Function(_RequestModel) _then;

/// Create a copy of RequestModel
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? apiType = null,Object? name = null,Object? description = null,Object? requestTabIndex = freezed,Object? httpRequestModel = freezed,Object? responseStatus = freezed,Object? message = freezed,Object? httpResponseModel = freezed,Object? isWorking = null,Object? sendingTime = freezed,Object? isStreaming = null,Object? preRequestScript = freezed,Object? postRequestScript = freezed,Object? aiRequestModel = freezed,Object? wsRequestModel = freezed,Object? mqttRequestModel = freezed,Object? grpcRequestModel = freezed,}) {
  return _then(_RequestModel(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,apiType: null == apiType ? _self.apiType : apiType // ignore: cast_nullable_to_non_nullable
as APIType,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,description: null == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String,requestTabIndex: freezed == requestTabIndex ? _self.requestTabIndex : requestTabIndex // ignore: cast_nullable_to_non_nullable
as dynamic,httpRequestModel: freezed == httpRequestModel ? _self.httpRequestModel : httpRequestModel // ignore: cast_nullable_to_non_nullable
as HttpRequestModel?,responseStatus: freezed == responseStatus ? _self.responseStatus : responseStatus // ignore: cast_nullable_to_non_nullable
as int?,message: freezed == message ? _self.message : message // ignore: cast_nullable_to_non_nullable
as String?,httpResponseModel: freezed == httpResponseModel ? _self.httpResponseModel : httpResponseModel // ignore: cast_nullable_to_non_nullable
as HttpResponseModel?,isWorking: null == isWorking ? _self.isWorking : isWorking // ignore: cast_nullable_to_non_nullable
as bool,sendingTime: freezed == sendingTime ? _self.sendingTime : sendingTime // ignore: cast_nullable_to_non_nullable
as DateTime?,isStreaming: null == isStreaming ? _self.isStreaming : isStreaming // ignore: cast_nullable_to_non_nullable
as bool,preRequestScript: freezed == preRequestScript ? _self.preRequestScript : preRequestScript // ignore: cast_nullable_to_non_nullable
as String?,postRequestScript: freezed == postRequestScript ? _self.postRequestScript : postRequestScript // ignore: cast_nullable_to_non_nullable
as String?,aiRequestModel: freezed == aiRequestModel ? _self.aiRequestModel : aiRequestModel // ignore: cast_nullable_to_non_nullable
as AIRequestModel?,wsRequestModel: freezed == wsRequestModel ? _self.wsRequestModel : wsRequestModel // ignore: cast_nullable_to_non_nullable
as WebSocketRequestModel?,mqttRequestModel: freezed == mqttRequestModel ? _self.mqttRequestModel : mqttRequestModel // ignore: cast_nullable_to_non_nullable
as MQTTRequestModel?,grpcRequestModel: freezed == grpcRequestModel ? _self.grpcRequestModel : grpcRequestModel // ignore: cast_nullable_to_non_nullable
as GrpcRequestModel?,
  ));
}

/// Create a copy of RequestModel
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$HttpRequestModelCopyWith<$Res>? get httpRequestModel {
    if (_self.httpRequestModel == null) {
    return null;
  }

  return $HttpRequestModelCopyWith<$Res>(_self.httpRequestModel!, (value) {
    return _then(_self.copyWith(httpRequestModel: value));
  });
}/// Create a copy of RequestModel
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$HttpResponseModelCopyWith<$Res>? get httpResponseModel {
    if (_self.httpResponseModel == null) {
    return null;
  }

  return $HttpResponseModelCopyWith<$Res>(_self.httpResponseModel!, (value) {
    return _then(_self.copyWith(httpResponseModel: value));
  });
}/// Create a copy of RequestModel
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$AIRequestModelCopyWith<$Res>? get aiRequestModel {
    if (_self.aiRequestModel == null) {
    return null;
  }

  return $AIRequestModelCopyWith<$Res>(_self.aiRequestModel!, (value) {
    return _then(_self.copyWith(aiRequestModel: value));
  });
}/// Create a copy of RequestModel
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$WebSocketRequestModelCopyWith<$Res>? get wsRequestModel {
    if (_self.wsRequestModel == null) {
    return null;
  }

  return $WebSocketRequestModelCopyWith<$Res>(_self.wsRequestModel!, (value) {
    return _then(_self.copyWith(wsRequestModel: value));
  });
}/// Create a copy of RequestModel
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$MQTTRequestModelCopyWith<$Res>? get mqttRequestModel {
    if (_self.mqttRequestModel == null) {
    return null;
  }

  return $MQTTRequestModelCopyWith<$Res>(_self.mqttRequestModel!, (value) {
    return _then(_self.copyWith(mqttRequestModel: value));
  });
}/// Create a copy of RequestModel
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$GrpcRequestModelCopyWith<$Res>? get grpcRequestModel {
    if (_self.grpcRequestModel == null) {
    return null;
  }

  return $GrpcRequestModelCopyWith<$Res>(_self.grpcRequestModel!, (value) {
    return _then(_self.copyWith(grpcRequestModel: value));
  });
}
}

// dart format on
