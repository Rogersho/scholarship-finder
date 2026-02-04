import 'package:equatable/equatable.dart';
import 'package:json_annotation/json_annotation.dart';

part 'scholarship_model.g.dart';

@JsonSerializable()
class ScholarshipModel extends Equatable {
  final String id;
  final String title;
  final String description;
  final String eligibility;
  final DateTime deadline;
  final String benefits;
  @JsonKey(name: 'image_url')
  final String? imageUrl;
  @JsonKey(name: 'created_at')
  final DateTime createdAt;
  @JsonKey(name: 'updated_at')
  final DateTime updatedAt;

  const ScholarshipModel({
    required this.id,
    required this.title,
    required this.description,
    required this.eligibility,
    required this.deadline,
    required this.benefits,
    this.imageUrl,
    required this.createdAt,
    required this.updatedAt,
  });

  factory ScholarshipModel.fromJson(Map<String, dynamic> json) =>
      _$ScholarshipModelFromJson(json);

  Map<String, dynamic> toJson() => _$ScholarshipModelToJson(this);

  bool get isExpired => DateTime.now().isAfter(deadline);

  int get daysUntilDeadline => deadline.difference(DateTime.now()).inDays;

  @override
  List<Object?> get props => [
    id,
    title,
    description,
    eligibility,
    deadline,
    benefits,
    imageUrl,
    createdAt,
    updatedAt,
  ];
}
