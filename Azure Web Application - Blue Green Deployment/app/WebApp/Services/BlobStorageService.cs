
using Azure.Identity;
using Azure.Storage.Blobs;

namespace WebApp.Services;

public class BlobStorageService
{
    private readonly BlobContainerClient _containerClient;

    public BlobStorageService(
        IConfiguration configuration,
        IWebHostEnvironment environment)
    {
        var accountName = configuration["Storage:AccountName"]
            ?? throw new InvalidOperationException("Storage account name is missing.");

        var containerName = configuration["Storage:ContainerName"]
            ?? throw new InvalidOperationException("Storage container name is missing.");

        // Use Azure CLI credentials locally.
        // Use System-Assigned Managed Identity in Azure.
        var credential = environment.IsDevelopment()
            ? (Azure.Core.TokenCredential)new AzureCliCredential()
            : new ManagedIdentityCredential(ManagedIdentityId.SystemAssigned);

        var blobServiceClient = new BlobServiceClient(
            new Uri($"https://{accountName}.blob.core.windows.net"),
            credential);

        _containerClient = blobServiceClient.GetBlobContainerClient(containerName);
    }

    public async Task UploadFileAsync(
        Stream fileStream,
        string fileName,
        CancellationToken cancellationToken = default)
    {
        var blobClient = _containerClient.GetBlobClient(fileName);

        await blobClient.UploadAsync(
            fileStream,
            overwrite: true,
            cancellationToken);
    }

    public async Task<List<string>> ListFilesAsync(
        CancellationToken cancellationToken = default)
    {
        var files = new List<string>();

        await foreach (var blob in _containerClient.GetBlobsAsync(
            cancellationToken: cancellationToken))
        {
            files.Add(blob.Name);
        }

        return files;
    }
}
