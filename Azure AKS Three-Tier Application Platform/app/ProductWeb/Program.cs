
using System.IO;
using Azure.Identity;
using Microsoft.AspNetCore.DataProtection;

var builder = WebApplication.CreateBuilder(args);

var keyIdentifier = builder.Configuration["DataProtection:KeyIdentifier"];

if (string.IsNullOrWhiteSpace(keyIdentifier))
{
    throw new InvalidOperationException(
        "DataProtection:KeyIdentifier configuration is required.");
}

builder.Services.AddDataProtection()
    .SetApplicationName("ProductWeb")
    .PersistKeysToFileSystem(new DirectoryInfo("/app/keys"))
    .ProtectKeysWithAzureKeyVault(
        new Uri(keyIdentifier),
        new DefaultAzureCredential());

builder.Services.AddControllersWithViews();

var apiBaseUrl =
    builder.Configuration["ProductApi:BaseUrl"]
    ?? "http://localhost:8080/";

builder.Services.AddHttpClient("ProductApi", client =>
{
    client.BaseAddress = new Uri(apiBaseUrl);
    client.Timeout = TimeSpan.FromSeconds(30);
});

var app = builder.Build();

if (!app.Environment.IsDevelopment())
{
    app.UseExceptionHandler("/Products/Error");
}

app.UseStaticFiles();
app.UseRouting();
app.UseAuthorization();

app.MapControllerRoute(
    name: "default",
    pattern: "{controller=Products}/{action=Index}/{id?}");

app.MapGet("/health", () => Results.Ok(new
{
    status = "Healthy",
    application = "ProductWeb"
}));

app.Run();
