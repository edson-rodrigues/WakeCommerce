using Microsoft.EntityFrameworkCore;
using WakeCommerce.Domain.Entities;

namespace WakeCommerce.Infrastructure.Data;

public class ApplicationDbContext : DbContext
{
    public ApplicationDbContext(DbContextOptions<ApplicationDbContext> options)
        : base(options)
    {
    }

    public DbSet<Product> Products => Set<Product>();

    protected override void OnModelCreating(ModelBuilder modelBuilder)
  {
        base.OnModelCreating(modelBuilder);

        modelBuilder.Entity<Product>(entity =>
        {
 entity.HasKey(e => e.Id);
            
    entity.Property(e => e.Name)
                .IsRequired()
         .HasMaxLength(200);

     entity.Property(e => e.Stock)
           .IsRequired();

            entity.Property(e => e.Price)
         .IsRequired()
           .HasColumnType("decimal(18,2)");

            entity.Property(e => e.CreatedAt)
         .IsRequired();

entity.Property(e => e.UpdatedAt);
        });

  // Seed inicial com 5 produtos
        modelBuilder.Entity<Product>().HasData(
   CreateSeedProduct(1, "Notebook Dell Inspiron", 15, 3500.00m, new DateTime(2024, 1, 1, 0, 0, 0, DateTimeKind.Utc)),
    CreateSeedProduct(2, "Mouse Logitech MX Master", 50, 450.00m, new DateTime(2024, 1, 1, 0, 0, 0, DateTimeKind.Utc)),
            CreateSeedProduct(3, "Teclado Mecânico Keychron K2", 30, 650.00m, new DateTime(2024, 1, 1, 0, 0, 0, DateTimeKind.Utc)),
         CreateSeedProduct(4, "Monitor LG UltraWide 29\"", 10, 1800.00m, new DateTime(2024, 1, 1, 0, 0, 0, DateTimeKind.Utc)),
         CreateSeedProduct(5, "Webcam Logitech C920", 25, 550.00m, new DateTime(2024, 1, 1, 0, 0, 0, DateTimeKind.Utc))
        );
    }

    private static object CreateSeedProduct(int id, string name, int stock, decimal price, DateTime createdAt)
    {
        return new
        {
            Id = id,
         Name = name,
     Stock = stock,
            Price = price,
     CreatedAt = createdAt,
    UpdatedAt = (DateTime?)null
      };
    }
}
