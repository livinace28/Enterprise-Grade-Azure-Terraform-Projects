using System.ComponentModel.DataAnnotations;

namespace ProductWeb.Models;

public class ProductFormViewModel
{
    [Required]
    [StringLength(150)]
    [Display(Name = "Product Name")]
    public string Name { get; set; } = string.Empty;

    [StringLength(1000)]
    [Display(Name = "Description")]
    public string Description { get; set; } = string.Empty;

    [Range(0.01, 999999999)]
    [DataType(DataType.Currency)]
    public decimal Price { get; set; }
}