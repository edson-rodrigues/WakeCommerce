using WakeCommerce.Application.DTOs;
using WakeCommerce.Domain.Entities;
using WakeCommerce.Domain.Interfaces;

namespace WakeCommerce.Application.Services;

public class ProductService : IProductService
{
    private readonly IProductRepository _repository;

    public ProductService(IProductRepository repository)
    {
        _repository = repository;
    }

    public async Task<ProductDto?> GetByIdAsync(int id)
    {
      var product = await _repository.GetByIdAsync(id);
        return product == null ? null : MapToDto(product);
    }

    public async Task<IEnumerable<ProductDto>> GetAllAsync(string? orderBy = null, string? searchTerm = null)
    {
  var products = await _repository.GetAllAsync(orderBy, searchTerm);
        return products.Select(MapToDto);
    }

    public async Task<ProductDto> CreateAsync(CreateProductDto dto)
    {
   var product = new Product(dto.Name, dto.Stock, dto.Price);
        var created = await _repository.AddAsync(product);
   return MapToDto(created);
    }

    public async Task<ProductDto?> UpdateAsync(int id, UpdateProductDto dto)
    {
    var product = await _repository.GetByIdAsync(id);
        if (product == null)
            return null;

        product.Update(dto.Name, dto.Stock, dto.Price);
    await _repository.UpdateAsync(product);
  return MapToDto(product);
    }

 public async Task<ProductDto?> DeleteAsync(int id)
    {
        var product = await _repository.GetByIdAsync(id);
        if (product == null)
    return null;

        var productDto = MapToDto(product);
     await _repository.DeleteAsync(id);
        return productDto;
    }

    private static ProductDto MapToDto(Product product)
    {
        return new ProductDto(
            product.Id,
         product.Name,
            product.Stock,
            product.Price,
    product.CreatedAt,
    product.UpdatedAt
        );
    }
}
