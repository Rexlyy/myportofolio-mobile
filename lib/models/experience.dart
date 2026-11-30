
import 'package:json_annotation/json_annotation.dart';

part 'experience.g.dart';

@JsonSerializable(fieldRename: FieldRename.snake)
class Experience {
  @JsonKey(includeToJson: false)
  final String id;

  final String title;
  final String description;
  final String category;
  final String? thumbnail;

  @JsonKey(includeToJson: false)
  final DateTime startedAt;

  final DateTime? endedAt;

  Experience({
    required this.id,
    required this.title,
    required this.description,
    required this.category,
    this.thumbnail,
    required this.startedAt,
    this.endedAt,
  });

  factory Experience.fromJson(Map<String, dynamic> json) =>
      _$ExperienceFromJson(json);

  Map<String, dynamic> toJson() => _$ExperienceToJson(this);
}
