class GoogleAuthRequest {
  final String idToken;
  final String? accountType;

  const GoogleAuthRequest({required this.idToken, this.accountType});

  Map<String, dynamic> toJson() => {
    'idToken': idToken,
    if (accountType != null) 'accountType': accountType,
  };
}
