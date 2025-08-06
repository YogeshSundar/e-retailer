class UserModel{
  String name,email, address, phone,image;
  String? id;
  UserModel({
    this.id,
    required this.name,
    required this.address,
    required this.email,
    required this.phone,
    required this.image
  });

  // convert the json to object model
  factory UserModel.fromJson(Map<String,dynamic> json){
    return UserModel(name: json["name"]??"",
        address: json["address"]??"",
        id: json["id"]??"",
        email:json["email"]??"",
        image:json["image"]??"",
        phone: json["phone"]??"");
  }
}