enum AuthStatus {
  authorized,
  unauthorizedSignature,
  unauthorizedDevice,
}

class AuthResult {
  final AuthStatus status;
  final String? message;

  const AuthResult(this.status, [this.message]);
  
  bool get isAuthorized => status == AuthStatus.authorized;
}
