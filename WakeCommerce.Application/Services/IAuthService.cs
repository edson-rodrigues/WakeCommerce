using WakeCommerce.Application.DTOs;

namespace WakeCommerce.Application.Services;

public interface IAuthService
{
    Task<LoginResponse?> AuthenticateAsync(LoginRequest request);
    string GenerateToken(string username);
}
