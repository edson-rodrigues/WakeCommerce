using WakeCommerce.Domain.Entities;
using Xunit;

namespace WakeCommerce.Tests.Unit.Domain;

public class ProductTests
{
    [Fact]
    public void Product_Constructor_ShouldCreateValidProduct()
    {
        var product = new Product("Notebook", 10, 2500.00m);

        Assert.Equal("Notebook", product.Name);
        Assert.Equal(10, product.Stock);
        Assert.Equal(2500.00m, product.Price);
        Assert.True(product.CreatedAt <= DateTime.UtcNow);
        Assert.Null(product.UpdatedAt);
    }

    [Fact]
    public void Product_Constructor_ShouldThrowException_WhenNameIsEmpty()
    {
        Assert.Throws<ArgumentException>(() => new Product("", 10, 2500.00m));
    }

    [Fact]
    public void Product_Constructor_ShouldThrowException_WhenPriceIsNegative()
    {
        var exception = Assert.Throws<ArgumentException>(() => new Product("Notebook", 10, -100.00m));
        Assert.Contains("negativo", exception.Message);
    }

    [Fact]
    public void Product_Constructor_ShouldThrowException_WhenStockIsNegative()
    {
        var exception = Assert.Throws<ArgumentException>(() => new Product("Notebook", -5, 2500.00m));
        Assert.Contains("negativo", exception.Message);
    }

    [Fact]
    public void Product_Update_ShouldUpdateProductFields()
    {
        var product = new Product("Notebook", 10, 2500.00m);
        var originalCreatedAt = product.CreatedAt;

        product.Update("Notebook Pro", 15, 3500.00m);

        Assert.Equal("Notebook Pro", product.Name);
        Assert.Equal(15, product.Stock);
        Assert.Equal(3500.00m, product.Price);
        Assert.Equal(originalCreatedAt, product.CreatedAt);
        Assert.NotNull(product.UpdatedAt);
    }

    [Fact]
    public void Product_Update_ShouldThrowException_WhenPriceIsNegative()
    {
        var product = new Product("Notebook", 10, 2500.00m);

        Assert.Throws<ArgumentException>(() => product.Update("Notebook", 10, -100.00m));
    }

    [Theory]
    [InlineData(0)]
    [InlineData(100)]
    [InlineData(1000)]
    public void Product_Constructor_ShouldAcceptValidStock(int stock)
    {
        var product = new Product("Notebook", stock, 2500.00m);

        Assert.Equal(stock, product.Stock);
    }

    [Theory]
    [InlineData(0)]
    [InlineData(0.01)]
    [InlineData(100.50)]
    [InlineData(9999.99)]
    public void Product_Constructor_ShouldAcceptValidPrice(decimal price)
    {
        var product = new Product("Notebook", 10, price);

        Assert.Equal(price, product.Price);
    }
}
