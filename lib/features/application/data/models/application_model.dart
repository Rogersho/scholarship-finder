import 'package:equatable/equatable.dart';
import 'package:json_annotation/json_annotation.dart';

part 'application_model.g.dart';

enum ApplicationStatus {
  @JsonValue('under_review')
  underReview,
  @JsonValue('accepted')
  accepted,
  @JsonValue('rejected')
  rejected,
}

@JsonSerializable()
class ApplicationModel extends Equatable {
  final String id;
  @JsonKey(name: 'scholarship_id')
  final String scholarshipId;
  @JsonKey(name: 'applicant_name')
  final String applicantName;
  final String email;
  final String phone;
  final String address;
  @JsonKey(name: 'academic_info')
  final String academicInfo;
  final String motivation;
  @JsonKey(name: 'file_urls')
  final List<String> fileUrls;
  final ApplicationStatus status;
  @JsonKey(name: 'submitted_at')
  final DateTime submittedAt;

  const ApplicationModel({
    required this.id,
    required this.scholarshipId,
    required this.applicantName,
    required this.email,
    required this.phone,
    required this.address,
    required this.academicInfo,
    required this.motivation,
    required this.fileUrls,
    required this.status,
    required this.submittedAt,
  });

  factory ApplicationModel.fromJson(Map<String, dynamic> json) =>
      _$ApplicationModelFromJson(json);

  Map<String, dynamic> toJson() => _$ApplicationModelToJson(this);

  ApplicationModel copyWith({
    String? id,
    String? scholarshipId,
    String? applicantName,
    String? email,
    String? phone,
    String? address,
    String? academicInfo,
    String? motivation,
    List<String>? fileUrls,
    ApplicationStatus? status,
    DateTime? submittedAt,
  }) {
    return ApplicationModel(
      id: id ?? this.id,
      scholarshipId: scholarshipId ?? this.scholarshipId,
      applicantName: applicantName ?? this.applicantName,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      address: address ?? this.address,
      academicInfo: academicInfo ?? this.academicInfo,
      motivation: motivation ?? this.motivation,
      fileUrls: fileUrls ?? this.fileUrls,
      status: status ?? this.status,
      submittedAt: submittedAt ?? this.submittedAt,
    );
  }

  @override
  List<Object?> get props => [
    id,
    scholarshipId,
    applicantName,
    email,
    phone,
    address,
    academicInfo,
    motivation,
    fileUrls,
    status,
    submittedAt,
  ];
}
