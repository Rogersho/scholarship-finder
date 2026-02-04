// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'application_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ApplicationModel _$ApplicationModelFromJson(Map<String, dynamic> json) =>
    ApplicationModel(
      id: json['id'] as String,
      scholarshipId: json['scholarship_id'] as String,
      applicantName: json['applicant_name'] as String,
      email: json['email'] as String,
      phone: json['phone'] as String,
      address: json['address'] as String,
      academicInfo: json['academic_info'] as String,
      motivation: json['motivation'] as String,
      fileUrls: (json['file_urls'] as List<dynamic>)
          .map((e) => e as String)
          .toList(),
      status: $enumDecode(_$ApplicationStatusEnumMap, json['status']),
      submittedAt: DateTime.parse(json['submitted_at'] as String),
    );

Map<String, dynamic> _$ApplicationModelToJson(ApplicationModel instance) =>
    <String, dynamic>{
      'id': instance.id,
      'scholarship_id': instance.scholarshipId,
      'applicant_name': instance.applicantName,
      'email': instance.email,
      'phone': instance.phone,
      'address': instance.address,
      'academic_info': instance.academicInfo,
      'motivation': instance.motivation,
      'file_urls': instance.fileUrls,
      'status': _$ApplicationStatusEnumMap[instance.status]!,
      'submitted_at': instance.submittedAt.toIso8601String(),
    };

const _$ApplicationStatusEnumMap = {
  ApplicationStatus.underReview: 'under_review',
  ApplicationStatus.accepted: 'accepted',
  ApplicationStatus.rejected: 'rejected',
};
