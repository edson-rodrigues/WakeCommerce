using Moq;
using Xunit;
using WakeCommerce.Application.DTOs;
using WakeCommerce.Application.Services;
using WakeCommerce.Domain.Entities;
using WakeCommerce.Domain.Interfaces;

namespace WakeCommerce.Tests.Unit.Application;

public class ProductServiceTests
{
    private readonly Mock<IProductRepository> _mockRepository;
    private readonly ProductService _service;

    public ProductServiceTests()
    {
        _mockRepository = new Mock<IProductRepository>();
        _service = new ProductService(_mockRepository.Object);
    }

    [Fact]
    public async Task GetByIdAsync_ShouldReturnProduct_WhenProductExists()
    {
        var product = new Product("Notebook", 10, 2500.00m);
        _mockRepository.Setup(r => r.GetByIdAsync(1)).ReturnsAsync(product);

        var result = await _service.GetByIdAsync(1);

        Assert.NotNull(result);
        Assert.Equal("Notebook", result.Name);
    }

    [Fact]
    public async Task GetByIdAsync_ShouldReturnNull_WhenProductDoesNotExist()
    {
        _mockRepository.Setup(r => r.GetByIdAsync(999)).ReturnsAsync((Product?)null);

        var result = await _service.GetByIdAsync(999);

        Assert.Null(result);
    }

    [Fact]
    public async Task GetAllAsync_ShouldReturnAllProducts()
    {
        var products = new List<Product>
        {
            new Product("Notebook", 10, 2500.00m),
            new Product("Mouse", 50, 150.00m)
        };
        _mockRepository.Setup(r => r.GetAllAsync(null, null)).ReturnsAsync(products);

        var result = await _service.GetAllAsync();

        Assert.Equal(2, result.Count());
    }

    [Fact]
    public async Task CreateAsync_ShouldCreateAndReturnProduct()
    {
        var dto = new CreateProductDto("Notebook", 10, 2500.00m);
        _mockRepository.Setup(r => r.AddAsync(It.IsAny<Product>()))
            .ReturnsAsync((Product p) => p);

        var result = await _service.CreateAsync(dto);

        Assert.NotNull(result);
        Assert.Equal("Notebook", result.Name);
        Assert.Equal(10, result.Stock);
        Assert.Equal(2500.00m, result.Price);
        _mockRepository.Verify(r => r.AddAsync(It.IsAny<Product>()), Times.Once);
    }

    [Fact]
    public async Task UpdateAsync_ShouldUpdateAndReturnProduct_WhenProductExists()
    {
        var product = new Product("Notebook", 10, 2500.00m);
        var dto = new UpdateProductDto("Notebook Pro", 15, 3500.00m);
        
        _mockRepository.Setup(r => r.GetByIdAsync(1)).ReturnsAsync(product);
        _mockRepository.Setup(r => r.UpdateAsync(It.IsAny<Product>())).Returns(Task.CompletedTask);

        var result = await _service.UpdateAsync(1, dto);

        Assert.NotNull(result);
        Assert.Equal("Notebook Pro", result.Name);
        Assert.Equal(15, result.Stock);
        Assert.Equal(3500.00m, result.Price);
        _mockRepository.Verify(r => r.UpdateAsync(It.IsAny<Product>()), Times.Once);
    }

    [Fact]
    public async Task UpdateAsync_ShouldReturnNull_WhenProductDoesNotExist()
    {
        var dto = new UpdateProductDto("Notebook Pro", 15, 3500.00m);
        _mockRepository.Setup(r => r.GetByIdAsync(999)).ReturnsAsync((Product?)null);

        var result = await _service.UpdateAsync(999, dto);

        Assert.Null(result);
        _mockRepository.Verify(r => r.UpdateAsync(It.IsAny<Product>()), Times.Never);
    }

    [Fact]
    public async Task DeleteAsync_ShouldReturnProduct_WhenProductExists()
    {
        var product = new Product("Notebook", 10, 2500.00m);
        _mockRepository.Setup(r => r.GetByIdAsync(1)).ReturnsAsync(product);
        _mockRepository.Setup(r => r.DeleteAsync(1)).Returns(Task.CompletedTask);

        var result = await _service.DeleteAsync(1);

        Assert.NotNull(result);
        Assert.Equal("Notebook", result.Name);
        _mockRepository.Verify(r => r.DeleteAsync(1), Times.Once);
    }

    [Fact]
    public async Task DeleteAsync_ShouldReturnNull_WhenProductDoesNotExist()
    {
        _mockRepository.Setup(r => r.GetByIdAsync(999)).ReturnsAsync((Product?)null);

        var result = await _service.DeleteAsync(999);

        Assert.Null(result);
        _mockRepository.Verify(r => r.DeleteAsync(It.IsAny<int>()), Times.Never);
    }
}
