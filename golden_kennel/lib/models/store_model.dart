class StoreModel {
  final int productId;
  final String name;
  final int qty;         // ← new
  final double price;
  final String? description;
  final String? image;
  final int discount;
  final String petType;

  StoreModel({
    required this.productId,
    required this.name,
    required this.qty,
    required this.price,
    this.description,
    this.image,
    required this.discount,
    required this.petType,
  });

  factory StoreModel.fromJson(Map<String, dynamic> json) {
    return StoreModel(
      productId:   json['productId'],
      name:        json['name'],
      qty:         json['qty'],            // ← new
      price:       (json['price'] as num).toDouble(),
      description: json['description'],
      image:       json['image'],
      discount:    json['discount'],
      petType:     json['petType'],
    );
  }
}
