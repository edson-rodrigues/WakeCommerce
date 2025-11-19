namespace WakeCommerce.Application.DTOs;

public record ProductDto(
    int Id,
    string Name,
    int Stock,
    decimal Price,
  DateTime CreatedAt,
    DateTime? UpdatedAt
);

public record CreateProductDto(
    string Name,
    int Stock,
    decimal Price
);

public record UpdateProductDto(
    string Name,
    int Stock,
    decimal Price
);
