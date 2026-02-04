// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'scholarship_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ScholarshipModel _$ScholarshipModelFromJson(Map<String, dynamic> json) =>
    ScholarshipModel(
      id: json['id'] as String,
      title: json['title'] as String,
      description: json['description'] as String,
      eligibility: json['eligibility'] as String,
      deadline: DateTime.parse(json['deadline'] as String),
      benefits: json['benefits'] as String,
      imageUrl: json['image_url'] as String?,
      createdAt: DateTime.parse(json['created_at'] as String),
      updatedAt: DateTime.parse(json['updated_at'] as String),
    );

Map<String, dynamic> _$ScholarshipModelToJson(ScholarshipModel instance) =>
    <String, dynamic>{
      'id': instance.id,
      'title': instance.title,
      'description': instance.description,
      'eligibility': instance.eligibility,
      'deadline': instance.deadline.toIso8601String(),
      'benefits': instance.benefits,
      'image_url': instance.imageUrl,
      'created_at': instance.createdAt.toIso8601String(),
      'updated_at': instance.updatedAt.toIso8601String(),
    };
