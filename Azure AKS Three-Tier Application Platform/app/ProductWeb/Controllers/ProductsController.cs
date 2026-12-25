using System.Net;
using System.Net.Http.Json;
using Microsoft.AspNetCore.Mvc;
using ProductWeb.Models;

namespace ProductWeb.Controllers;

public class ProductsController : Controller
{
    private readonly HttpClient _apiClient;

    public ProductsController(IHttpClientFactory httpClientFactory)
    {
        _apiClient = httpClientFactory.CreateClient("ProductApi");
    }

    public async Task<IActionResult> Index()
    {
        try
        {
            var products =
                await _apiClient.GetFromJsonAsync<List<ProductViewModel>>(
                    "api/products");

            return View(products ?? new List<ProductViewModel>());
        }
        catch (Exception ex) when (
            ex is HttpRequestException ||
            ex is TaskCanceledException)
        {
            return ApiError(
                "Unable to connect to the Product API. Please try again.");
        }
    }

    public async Task<IActionResult> Details(int id)
    {
        try
        {
            using var response =
                await _apiClient.GetAsync($"api/products/{id}");

            if (response.StatusCode == HttpStatusCode.NotFound)
                return NotFound();

            if (!response.IsSuccessStatusCode)
                return ApiError("Unable to retrieve product details.");

            var product =
                await response.Content.ReadFromJsonAsync<ProductViewModel>();

            return product == null ? NotFound() : View(product);
        }
        catch (Exception ex) when (
            ex is HttpRequestException ||
            ex is TaskCanceledException)
        {
            return ApiError("Unable to connect to the Product API.");
        }
    }

    [HttpGet]
    public IActionResult Create()
    {
        return View();
    }

    [HttpPost]
    [ValidateAntiForgeryToken]
    public async Task<IActionResult> Create(ProductFormViewModel model)
    {
        if (!ModelState.IsValid)
            return View(model);

        try
        {
            using var response =
                await _apiClient.PostAsJsonAsync("api/products", model);

            if (!response.IsSuccessStatusCode)
                return ApiError("Product creation failed.");

            TempData["SuccessMessage"] = "Product created successfully.";

            return RedirectToAction(nameof(Index));
        }
        catch (Exception ex) when (
            ex is HttpRequestException ||
            ex is TaskCanceledException)
        {
            return ApiError("Unable to connect to the Product API.");
        }
    }

    [HttpGet]
    public async Task<IActionResult> Edit(int id)
    {
        try
        {
            using var response =
                await _apiClient.GetAsync($"api/products/{id}");

            if (response.StatusCode == HttpStatusCode.NotFound)
                return NotFound();

            if (!response.IsSuccessStatusCode)
                return ApiError("Unable to retrieve product.");

            var product =
                await response.Content.ReadFromJsonAsync<ProductViewModel>();

            if (product == null)
                return NotFound();

            var model = new ProductFormViewModel
            {
                Name = product.Name,
                Description = product.Description,
                Price = product.Price
            };

            ViewBag.ProductId = id;

            return View(model);
        }
        catch (Exception ex) when (
            ex is HttpRequestException ||
            ex is TaskCanceledException)
        {
            return ApiError("Unable to connect to the Product API.");
        }
    }

    [HttpPost]
    [ValidateAntiForgeryToken]
    public async Task<IActionResult> Edit(
        int id,
        ProductFormViewModel model)
    {
        ViewBag.ProductId = id;

        if (!ModelState.IsValid)
            return View(model);

        try
        {
            using var response =
                await _apiClient.PutAsJsonAsync(
                    $"api/products/{id}", model);

            if (response.StatusCode == HttpStatusCode.NotFound)
                return NotFound();

            if (!response.IsSuccessStatusCode)
                return ApiError("Product update failed.");

            TempData["SuccessMessage"] = "Product updated successfully.";

            return RedirectToAction(nameof(Details), new { id });
        }
        catch (Exception ex) when (
            ex is HttpRequestException ||
            ex is TaskCanceledException)
        {
            return ApiError("Unable to connect to the Product API.");
        }
    }

    [HttpGet]
    public async Task<IActionResult> Delete(int id)
    {
        try
        {
            using var response =
                await _apiClient.GetAsync($"api/products/{id}");

            if (response.StatusCode == HttpStatusCode.NotFound)
                return NotFound();

            if (!response.IsSuccessStatusCode)
                return ApiError("Unable to retrieve product.");

            var product =
                await response.Content.ReadFromJsonAsync<ProductViewModel>();

            return product == null ? NotFound() : View(product);
        }
        catch (Exception ex) when (
            ex is HttpRequestException ||
            ex is TaskCanceledException)
        {
            return ApiError("Unable to connect to the Product API.");
        }
    }

    [HttpPost]
    [ValidateAntiForgeryToken]
    public async Task<IActionResult> DeleteConfirmed(int id)
    {
        try
        {
            using var response =
                await _apiClient.DeleteAsync($"api/products/{id}");

            if (response.StatusCode == HttpStatusCode.NotFound)
                return NotFound();

            if (!response.IsSuccessStatusCode)
                return ApiError("Product deletion failed.");

            TempData["SuccessMessage"] = "Product deleted successfully.";

            return RedirectToAction(nameof(Index));
        }
        catch (Exception ex) when (
            ex is HttpRequestException ||
            ex is TaskCanceledException)
        {
            return ApiError("Unable to connect to the Product API.");
        }
    }

    public IActionResult Error()
    {
        return ApiError("An unexpected application error occurred.");
    }

    private IActionResult ApiError(string message)
    {
        return View("ApiError", message);
    }
}