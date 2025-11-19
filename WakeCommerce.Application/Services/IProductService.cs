using WakeCommerce.Application.DTOs;

namespace WakeCommerce.Application.Services;

public interface IProductService
{
    Task<ProductDto?> GetByIdAsync(int id);
    Task<IEnumerable<ProductDto>> GetAllAsync(string? orderBy = null, string? searchTerm = null);
    Task<ProductDto> CreateAsync(CreateProductDto dto);
    Task<ProductDto?> UpdateAsync(int id, UpdateProductDto dto);
    Task<ProductDto?> DeleteAsync(int id);
}
