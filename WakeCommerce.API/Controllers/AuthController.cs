using Microsoft.AspNetCore.Mvc;
using WakeCommerce.Application.DTOs;
using WakeCommerce.Application.Services;

namespace WakeCommerce.API.Controllers;

[ApiController]
[Route("api/[controller]")]
public class AuthController : ControllerBase
{
    private readonly IAuthService _authService;

    public AuthController(IAuthService authService)
    {
        _authService = authService;
    }

    [HttpPost("login")]
    [ProducesResponseType(typeof(LoginResponse), StatusCodes.Status200OK)]
    [ProducesResponseType(StatusCodes.Status401Unauthorized)]
  public async Task<ActionResult<LoginResponse>> Login([FromBody] LoginRequest request)
  {
        var response = await _authService.AuthenticateAsync(request);

        if (response == null)
    {
            return Unauthorized(new { message = "Usuário ou senha inválidos." });
        }

        return Ok(response);
  }
}
