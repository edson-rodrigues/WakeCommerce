using Moq;
using Xunit;
using Microsoft.Extensions.Configuration;
using WakeCommerce.Application.DTOs;
using WakeCommerce.Application.Services;

namespace WakeCommerce.Tests.Unit.Application;

public class AuthServiceTests
{
    private readonly Mock<IConfiguration> _mockConfiguration;
    private readonly AuthService _service;

    public AuthServiceTests()
    {
        _mockConfiguration = new Mock<IConfiguration>();
        
 var jwtSettingsSection = new Mock<IConfigurationSection>();
        jwtSettingsSection.Setup(x => x["SecretKey"]).Returns("WakeCommerce_SuperSecretKey_2024_MinimumLength32Characters!");
        jwtSettingsSection.Setup(x => x["Issuer"]).Returns("WakeCommerce");
        jwtSettingsSection.Setup(x => x["Audience"]).Returns("WakeCommerce");
  
        _mockConfiguration.Setup(x => x.GetSection("JwtSettings")).Returns(jwtSettingsSection.Object);
        
    _service = new AuthService(_mockConfiguration.Object);
    }

    [Fact]
    public async Task AuthenticateAsync_ShouldReturnToken_WithValidCredentials()
    {
     var request = new LoginRequest("admin", "admin123");

     var result = await _service.AuthenticateAsync(request);

  Assert.NotNull(result);
        Assert.NotEmpty(result.Token);
  Assert.True(result.ExpiresAt > DateTime.UtcNow);
    }

    [Fact]
    public async Task AuthenticateAsync_ShouldReturnNull_WithInvalidCredentials()
    {
    var request = new LoginRequest("invalid", "invalid");

        var result = await _service.AuthenticateAsync(request);

 Assert.Null(result);
    }

    [Theory]
    [InlineData("admin", "admin123")]
    [InlineData("user", "user123")]
    public async Task AuthenticateAsync_ShouldAcceptMultipleValidUsers(string username, string password)
    {
        var request = new LoginRequest(username, password);

        var result = await _service.AuthenticateAsync(request);

     Assert.NotNull(result);
    }

    [Fact]
    public void GenerateToken_ShouldReturnValidJwt()
  {
        var token = _service.GenerateToken("testuser");

      Assert.NotEmpty(token);
        Assert.Contains(".", token);
 }

    [Fact]
public async Task AuthenticateAsync_TokenShouldExpireIn5Minutes()
    {
    var request = new LoginRequest("admin", "admin123");

        var result = await _service.AuthenticateAsync(request);

        Assert.NotNull(result);
        var expectedExpiration = DateTime.UtcNow.AddMinutes(5);
    var tolerance = TimeSpan.FromSeconds(10);
  
      Assert.True(Math.Abs((result.ExpiresAt - expectedExpiration).TotalSeconds) < tolerance.TotalSeconds);
    }
}
