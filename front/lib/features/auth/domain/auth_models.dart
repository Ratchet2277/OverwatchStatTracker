import '../../../api/generated/api_models.dart';

export '../../../api/generated/api_models.dart'
    show
        AuthConfigDto,
        CurrentUserDto,
        ExchangeRequest,
        LoginRequest,
        LogoutRequest,
        RefreshRequest,
        RegisterRequest,
        TokenPairDto;

extension AuthUserAuthorization on CurrentUserDto {
  bool get isAdmin => roles.contains('Admin');
}