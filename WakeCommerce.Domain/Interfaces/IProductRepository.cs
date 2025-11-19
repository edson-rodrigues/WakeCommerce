using WakeCommerce.Domain.Entities;

namespace WakeCommerce.Domain.Interfaces;

public interface IProductRepository
{
  Task<Product?> GetByIdAsync(int id);
    Task<IEnumerable<Product>> GetAllAsync(string? orderBy = null, string? searchTerm = null);
    Task<Product> AddAsync(Product product);
    Task UpdateAsync(Product product);
    Task DeleteAsync(int id);
    Task<bool> ExistsAsync(int id);
}
