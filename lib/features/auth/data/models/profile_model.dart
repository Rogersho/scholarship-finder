import 'package:equatable/equatable.dart';
import 'package:json_annotation/json_annotation.dart';

part 'profile_model.g.dart';

enum UserRole {
  @JsonValue('admin')
  admin,
  @JsonValue('user')
  user,
}

@JsonSerializable()
class ProfileModel extends Equatable {
  final String id;
  final String? email;
  final UserRole role;
  @JsonKey(name: 'created_at')
  final DateTime createdAt;

  const ProfileModel({
    required this.id,
    this.email,
    required this.role,
    required this.createdAt,
  });

  factory ProfileModel.fromJson(Map<String, dynamic> json) =>
      _$ProfileModelFromJson(json);

  Map<String, dynamic> toJson() => _$ProfileModelToJson(this);

  bool get isAdmin => role == UserRole.admin;

  @override
  List<Object?> get props => [id, email, role, createdAt];
}
