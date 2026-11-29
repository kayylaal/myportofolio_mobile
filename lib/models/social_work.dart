import 'package:json_annotation/json_annotation.dart';

part 'social_work.g.dart';

@JsonSerializable(fieldRename: FieldRename.snake)
class SocialWork {
  const SocialWork({
    this.id,
    required this.title,
    required this.description,
    this.photo,
    this.year,
    this.starCount = 0,
    this.isStarred = false,
    this.starredByNames = '',
  });

  factory SocialWork.fromJson(Map<String, dynamic> json) =>
      _$SocialWorkFromJson(json);

  @JsonKey(includeToJson: false)
  final int? id;

  final String title;
  final String description;
  final String? photo;
  final int? year;

  @JsonKey(includeToJson: false, defaultValue: 0)
  final int starCount;

  @JsonKey(includeToJson: false, defaultValue: false)
  final bool isStarred;

  @JsonKey(includeToJson: false, defaultValue: '')
  final String starredByNames;

  Map<String, dynamic> toJson() => _$SocialWorkToJson(this);
}
