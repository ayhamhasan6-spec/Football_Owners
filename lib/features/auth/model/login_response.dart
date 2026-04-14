class LoginResponse {
  final String? access;
  final String? refresh;
  final String? error;

  LoginResponse({this.access, this.refresh, this.error});

  factory LoginResponse.fromJson(Map<String, dynamic> json) {
    return LoginResponse(
      access: json['access'],
      refresh: json['refresh'],
      error: json['detail'] ?? json['message'] ?? json['error'],
    );
  }
}
