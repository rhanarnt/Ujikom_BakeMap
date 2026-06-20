class FavoritModel {
  int? id;
  int userId;
  int tokoId;

  FavoritModel({
    this.id,
    required this.userId,
    required this.tokoId,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'user_id': userId,
      'toko_id': tokoId,
    };
  }

  factory FavoritModel.fromMap(Map<String, dynamic> map) {
    return FavoritModel(
      id: map['id'],
      userId: map['user_id'],
      tokoId: map['toko_id'],
    );
  }
}
