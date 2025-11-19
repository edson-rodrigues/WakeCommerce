namespace WakeCommerce.Domain.Entities;

public class Product
{
    public int Id { get; private set; }
public string Name { get; private set; } = string.Empty;
    public int Stock { get; private set; }
    public decimal Price { get; private set; }
    public DateTime CreatedAt { get; private set; }
    public DateTime? UpdatedAt { get; private set; }

    // Construtor privado para EF Core
    private Product() { }

    public Product(string name, int stock, decimal price)
    {
        ValidateName(name);
        ValidateStock(stock);
      ValidatePrice(price);

        Name = name;
 Stock = stock;
        Price = price;
        CreatedAt = DateTime.UtcNow;
    }

    public void Update(string name, int stock, decimal price)
    {
        ValidateName(name);
        ValidateStock(stock);
        ValidatePrice(price);

        Name = name;
        Stock = stock;
      Price = price;
        UpdatedAt = DateTime.UtcNow;
    }

  private void ValidateName(string name)
    {
        if (string.IsNullOrWhiteSpace(name))
      throw new ArgumentException("O nome do produto não pode ser vazio.", nameof(name));
     
        if (name.Length > 200)
            throw new ArgumentException("O nome do produto não pode ter mais de 200 caracteres.", nameof(name));
    }

    private void ValidateStock(int stock)
    {
        if (stock < 0)
            throw new ArgumentException("O estoque não pode ser negativo.", nameof(stock));
    }

    private void ValidatePrice(decimal price)
    {
    if (price < 0)
         throw new ArgumentException("O valor do produto não pode ser negativo.", nameof(price));
    }
}
