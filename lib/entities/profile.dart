class User {
  int? id;
  String? lastName;
  String? name;
  String? email;
  String? avatar;
  String? dateCreate;
  String? dateLastEntered;
  String? message;
  int? code;
  bool success;
  String? password;

  int? get getId => this.id;
  void setId(int? id) => this.id = id;

  String? get getLastName => this.lastName;
  void setLastName(lastName) => this.lastName = lastName;

  String? get getName => this.name;
  void setName(name) => this.name = name;

  String? get getEmail => this.email;
  void setEmail(email) => this.email = email;

  String? get getAvatar => this.avatar;
  void setAvatar(avatar) => this.avatar = avatar;

  String? get getDateCreate => this.dateCreate;
  void setDateCreate(dateCreate) => this.dateCreate = dateCreate;

  String? get getDateLastEntered => this.dateLastEntered;
  void setDateLastEntered(dateLastEntered) =>
      this.dateLastEntered = dateLastEntered;

  String? get getMessage => this.message;
  void setMeessage(message) => this.message = message;

  int? get getCode => this.code;
  void setCode(code) => this.code = code;

  bool? get getSuccess => success;
  void setSuccess(success) => this.success = success;

  String? get getPassword => password;
  void setPasswd(password) => this.password = password;


  User({
    this.id,
    this.lastName,
    this.name,
    this.email,
    this.avatar,
    this.dateCreate,
    this.dateLastEntered,
    this.message,
    this.code,
    this.success = false,
    this.password
  });

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['id'],
      lastName: json['lastName'],
      name: json['name'],
      email: json['email'],
      avatar: json['avatar'],
      dateCreate: json['dateCreate'],
      dateLastEntered: json['dateLastEntered'],
      password: json['password']
      // message: json['message'],
      // code: json['code'],
    );
  }
}
