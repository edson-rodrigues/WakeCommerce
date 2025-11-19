using System.Net;
using System.Net.Http.Json;
using Microsoft.AspNetCore.Mvc.Testing;
using Microsoft.EntityFrameworkCore;
using Microsoft.Extensions.DependencyInjection;
using Xunit;
using WakeCommerce.Application.DTOs;
using WakeCommerce.Infrastructure.Data;

namespace WakeCommerce.Tests.Integration;

public class ProductsControllerTests : IClassFixture<WebApplicationFactory<Program>>
{
    private readonly WebApplicationFactory<Program> _factory;
    private readonly HttpClient _client;

    public ProductsControllerTests(WebApplicationFactory<Program> factory)
    {
        _factory = factory.WithWebHostBuilder(builder =>
        {
      builder.ConfigureServices(services =>
        {
             var descriptor = services.SingleOrDefault(
    d => d.ServiceType == typeof(DbContextOptions<ApplicationDbContext>));
      if (descriptor != null)
   services.Remove(descriptor);

      // Adiciona DbContext com banco em memória
              services.AddDbContext<ApplicationDbContext>(options =>
      {
         options.UseInMemoryDatabase("TestDatabase");
    });

                // Garantir que o banco seja criado
  var sp = services.BuildServiceProvider();
       using var scope = sp.CreateScope();
       var db = scope.ServiceProvider.GetRequiredService<ApplicationDbContext>();
          db.Database.EnsureCreated();
            });
        });

        _client = _factory.CreateClient();
    }

    [Fact]
    public async Task GetAll_ShouldReturnProducts()
    {
        var response = await _client.GetAsync("/api/products");

        response.EnsureSuccessStatusCode();
        var products = await response.Content.ReadFromJsonAsync<List<ProductDto>>();
        Assert.NotNull(products);
        Assert.NotEmpty(products);
    }

    [Fact]
    public async Task GetById_ShouldReturnProduct_WhenProductExists()
    {
        var response = await _client.GetAsync("/api/products/1");

  response.EnsureSuccessStatusCode();
        var product = await response.Content.ReadFromJsonAsync<ProductDto>();
        Assert.NotNull(product);
        Assert.Equal(1, product.Id);
    }

    [Fact]
public async Task GetById_ShouldReturnNotFound_WhenProductDoesNotExist()
 {
        var response = await _client.GetAsync("/api/products/9999");

      Assert.Equal(HttpStatusCode.NotFound, response.StatusCode);
    }

    [Fact]
    public async Task Create_ShouldCreateProduct_WithValidData()
    {
        var newProduct = new CreateProductDto("Teclado Gamer", 20, 350.00m);

        var response = await _client.PostAsJsonAsync("/api/products", newProduct);

        response.EnsureSuccessStatusCode();
        Assert.Equal(HttpStatusCode.Created, response.StatusCode);
        
        var product = await response.Content.ReadFromJsonAsync<ProductDto>();
     Assert.NotNull(product);
        Assert.Equal("Teclado Gamer", product.Name);
        Assert.Equal(20, product.Stock);
        Assert.Equal(350.00m, product.Price);
    }

    [Fact]
    public async Task Create_ShouldReturnBadRequest_WhenPriceIsNegative()
 {
      var newProduct = new CreateProductDto("Produto Inválido", 10, -100.00m);

        var response = await _client.PostAsJsonAsync("/api/products", newProduct);

        Assert.Equal(HttpStatusCode.BadRequest, response.StatusCode);
    }

    [Fact]
    public async Task Update_ShouldUpdateProduct_WhenProductExists()
    {
   var updateDto = new UpdateProductDto("Notebook Dell Atualizado", 20, 4000.00m);

        var response = await _client.PutAsJsonAsync("/api/products/1", updateDto);

        response.EnsureSuccessStatusCode();
        var product = await response.Content.ReadFromJsonAsync<ProductDto>();
        Assert.NotNull(product);
Assert.Equal("Notebook Dell Atualizado", product.Name);
        Assert.Equal(20, product.Stock);
        Assert.Equal(4000.00m, product.Price);
    }

    [Fact]
    public async Task Update_ShouldReturnNotFound_WhenProductDoesNotExist()
    {
 var updateDto = new UpdateProductDto("Produto", 10, 100.00m);

        var response = await _client.PutAsJsonAsync("/api/products/9999", updateDto);

        Assert.Equal(HttpStatusCode.NotFound, response.StatusCode);
    }

    [Fact]
    public async Task Delete_ShouldDeleteProduct_WhenProductExists()
    {
    var newProduct = new CreateProductDto("Produto Temporário", 5, 50.00m);
        var createResponse = await _client.PostAsJsonAsync("/api/products", newProduct);
        var createdProduct = await createResponse.Content.ReadFromJsonAsync<ProductDto>();

        var response = await _client.DeleteAsync($"/api/products/{createdProduct!.Id}");

      Assert.Equal(HttpStatusCode.OK, response.StatusCode);
        
        var deletedProduct = await response.Content.ReadFromJsonAsync<ProductDto>();
     Assert.NotNull(deletedProduct);
   Assert.Equal(createdProduct.Id, deletedProduct.Id);
        Assert.Equal("Produto Temporário", deletedProduct.Name);

        var getResponse = await _client.GetAsync($"/api/products/{createdProduct.Id}");
        Assert.Equal(HttpStatusCode.NotFound, getResponse.StatusCode);
    }

    [Fact]
    public async Task Delete_ShouldReturnNotFound_WhenProductDoesNotExist()
    {
     var response = await _client.DeleteAsync("/api/products/9999");

        Assert.Equal(HttpStatusCode.NotFound, response.StatusCode);
    }

    [Fact]
    public async Task GetAll_ShouldOrderByName_WhenOrderByParameterIsProvided()
    {
   var response = await _client.GetAsync("/api/products?orderBy=name");

        response.EnsureSuccessStatusCode();
        var products = await response.Content.ReadFromJsonAsync<List<ProductDto>>();
        Assert.NotNull(products);
    Assert.True(products.Count > 1);
        Assert.True(products[0].Name.CompareTo(products[1].Name) <= 0);
    }

    [Fact]
    public async Task GetAll_ShouldFilterByName_WhenSearchTermIsProvided()
    {
        var response = await _client.GetAsync("/api/products?searchTerm=Logitech");

        response.EnsureSuccessStatusCode();
        var products = await response.Content.ReadFromJsonAsync<List<ProductDto>>();
        Assert.NotNull(products);
  Assert.All(products, p => Assert.Contains("Logitech", p.Name));
    }
}
