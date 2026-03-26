import 'dart:convert';


class DoctorModel {
  String? name;
  String? type;
  String? description;
  double? rating;
  double? goodReviews;
  double? totalScore;
  double? satisfaction;
  bool? isfavourite;
  String? image;
  String? education;
  String? location;
  String? constFee;

  DoctorModel(
      {this.name,
      this.type,
      this.description,
      this.rating,
      this.goodReviews,
      this.totalScore,
      this.satisfaction,
      this.isfavourite,
      this.image,
      this.education,
      this.location,
      this.constFee});

  DoctorModel copyWith({
    String? name, String? type,
    String? description, double? rating,
    double? goodReviews, double? totalScore,
    double? satisfaction, bool? isfavourite,
    String? image, String? education,
    String? location, String? constFee,
  }) =>
      DoctorModel(
          name: name ?? this.name,
          type: type ?? this.type,
          description: description ?? this.description,
          rating: rating ?? this.rating,
          goodReviews: goodReviews ?? this.goodReviews,
          totalScore: totalScore ?? this.totalScore,
          satisfaction: satisfaction ?? this.satisfaction,
          isfavourite: isfavourite ?? this.isfavourite,
          image: image ?? this.image,
          education: education ?? this.education,
          location: location ?? this.location,
          constFee: constFee ?? this.constFee);

  factory DoctorModel.fromRawJson(String str) =>
      DoctorModel.fromJson(json.decode(str));

  String toRawJson() => json.encode(toJson());

  factory DoctorModel.fromJson(Map<String, dynamic> json) => DoctorModel(
        name: json["name"] == null ? null : json["name"],
        type: json["type"] == null ? null : json["type"],
        description: json["description"] == null ? null : json["description"],
        rating: json["rating"] == null ? null : json["rating"].toDouble(),
        goodReviews:
            json["goodReviews"] == null ? null : json["goodReviews"].toDouble(),
        totalScore:
            json["totalScore"] == null ? null : json["totalScore"].toDouble(),
        satisfaction: json["satisfaction"] == null
            ? null
            : json["satisfaction"].toDouble(),
        isfavourite: json["isfavourite"] == null ? null : json["isfavourite"],
        image: json["image"] == null ? null : json["image"],
        education: json["education"] == null ? null : json["education"],
        location: json["location"] == null ? null : json["location"],
        constFee: json["constFee"] == null ? null : json["constFee"],
      );

  Map<String, dynamic> toJson() => {
        "name": name,
        "type": type,
        "description": description,
        "rating": rating,
        "goodReviews": goodReviews,
        "totalScore": totalScore,
        "satisfaction": satisfaction,
        "isfavourite": isfavourite,
        "image": image,
        "education": education,
        "location": location,
        "constFee": constFee,
      };
}
