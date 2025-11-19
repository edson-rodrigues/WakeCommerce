using System.IdentityModel.Tokens.Jwt;
using System.Security.Claims;
using System.Text;
using Microsoft.Extensions.Configuration;
using Microsoft.IdentityModel.Tokens;
using WakeCommerce.Application.DTOs;

namespace WakeCommerce.Application.Services;

public class AuthService : IAuthService
{
    private readonly IConfiguration _configuration;
    private const int TokenExpirationMinutes = 5;

    public AuthService(IConfiguration configuration)
    {
        _configuration = configuration;
    }

    public Task<LoginResponse?> AuthenticateAsync(LoginRequest request)
    {
        if (!ValidateCredentials(request.Username, request.Password))
        {
            return Task.FromResult<LoginResponse?>(null);
        }

        var token = GenerateToken(request.Username);
        var expiresAt = DateTime.UtcNow.AddMinutes(TokenExpirationMinutes);

        return Task.FromResult<LoginResponse?>(new LoginResponse(token, expiresAt));
    }

    public string GenerateToken(string username)
    {
        var jwtSettings = _configuration.GetSection("JwtSettings");
        var secretKey = jwtSettings["SecretKey"] ?? throw new InvalidOperationException("JWT SecretKey não configurada");
        var issuer = jwtSettings["Issuer"] ?? "WakeCommerce";
        var audience = jwtSettings["Audience"] ?? "WakeCommerce";

        var securityKey = new SymmetricSecurityKey(Encoding.UTF8.GetBytes(secretKey));
        var credentials = new SigningCredentials(securityKey, SecurityAlgorithms.HmacSha256);

        var claims = new[]
        {
            new Claim(ClaimTypes.Name, username),
            new Claim(JwtRegisteredClaimNames.Sub, username),
            new Claim(JwtRegisteredClaimNames.Jti, Guid.NewGuid().ToString())
        };

        var token = new JwtSecurityToken(
            issuer: issuer,
            audience: audience,
            claims: claims,
            expires: DateTime.UtcNow.AddMinutes(TokenExpirationMinutes),
            signingCredentials: credentials
        );

        return new JwtSecurityTokenHandler().WriteToken(token);
    }

    private bool ValidateCredentials(string username, string password)
    {
        return (username == "admin" && password == "admin123") ||
               (username == "user" && password == "user123");
    }
}
