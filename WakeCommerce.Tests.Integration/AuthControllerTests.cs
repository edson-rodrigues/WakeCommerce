using System.Net;
using System.Net.Http.Json;
using System.Net.Http.Headers;
using Microsoft.AspNetCore.Mvc.Testing;
using Microsoft.EntityFrameworkCore;
using Microsoft.Extensions.DependencyInjection;
using Xunit;
using WakeCommerce.Application.DTOs;
using WakeCommerce.Infrastructure.Data;

namespace WakeCommerce.Tests.Integration;

public class AuthControllerTests : IClassFixture<WebApplicationFactory<Program>>
{
    private readonly WebApplicationFactory<Program> _factory;
    private readonly HttpClient _client;

 public AuthControllerTests(WebApplicationFactory<Program> factory)
  {
 _factory = factory.WithWebHostBuilder(builder =>
     {
      builder.ConfigureServices(services =>
  {
      var descriptor = services.SingleOrDefault(
           d => d.ServiceType == typeof(DbContextOptions<ApplicationDbContext>));
          if (descriptor != null)
        services.Remove(descriptor);

     services.AddDbContext<ApplicationDbContext>(options =>
  {
          options.UseInMemoryDatabase("TestDatabase");
                });

       var sp = services.BuildServiceProvider();
       using var scope = sp.CreateScope();
       var db = scope.ServiceProvider.GetRequiredService<ApplicationDbContext>();
     db.Database.EnsureCreated();
     });
   });

 _client = _factory.CreateClient();
    }

    [Fact]
  public async Task Login_ShouldReturnToken_WithValidCredentials()
    {
        var loginRequest = new LoginRequest("admin", "admin123");

        var response = await _client.PostAsJsonAsync("/api/auth/login", loginRequest);

   response.EnsureSuccessStatusCode();
    var loginResponse = await response.Content.ReadFromJsonAsync<LoginResponse>();
        
        Assert.NotNull(loginResponse);
     Assert.NotEmpty(loginResponse.Token);
     Assert.True(loginResponse.ExpiresAt > DateTime.UtcNow);
    }

    [Fact]
    public async Task Login_ShouldReturnUnauthorized_WithInvalidCredentials()
{
        var loginRequest = new LoginRequest("invalid", "invalid");

   var response = await _client.PostAsJsonAsync("/api/auth/login", loginRequest);

        Assert.Equal(HttpStatusCode.Unauthorized, response.StatusCode);
    }

    [Theory]
    [InlineData("admin", "admin123")]
    [InlineData("user", "user123")]
    public async Task Login_ShouldAcceptMultipleValidUsers(string username, string password)
    {
 var loginRequest = new LoginRequest(username, password);

        var response = await _client.PostAsJsonAsync("/api/auth/login", loginRequest);

        response.EnsureSuccessStatusCode();
        var loginResponse = await response.Content.ReadFromJsonAsync<LoginResponse>();
        Assert.NotNull(loginResponse);
    }

    [Fact]
    public async Task ProductsEndpoint_ShouldRequireAuthentication()
    {
   var response = await _client.GetAsync("/api/products");

    Assert.Equal(HttpStatusCode.Unauthorized, response.StatusCode);
    }

    [Fact]
    public async Task ProductsEndpoint_ShouldWork_WithValidToken()
  {
   var loginRequest = new LoginRequest("admin", "admin123");
    var loginResponse = await _client.PostAsJsonAsync("/api/auth/login", loginRequest);
        var login = await loginResponse.Content.ReadFromJsonAsync<LoginResponse>();
  
        _client.DefaultRequestHeaders.Authorization = 
            new AuthenticationHeaderValue("Bearer", login!.Token);

     var response = await _client.GetAsync("/api/products");

        response.EnsureSuccessStatusCode();
    }

    [Fact]
  public async Task ProductsEndpoint_ShouldRejectInvalidToken()
    {
        _client.DefaultRequestHeaders.Authorization = 
   new AuthenticationHeaderValue("Bearer", "invalid-token");

        var response = await _client.GetAsync("/api/products");

        Assert.Equal(HttpStatusCode.Unauthorized, response.StatusCode);
    }
}
