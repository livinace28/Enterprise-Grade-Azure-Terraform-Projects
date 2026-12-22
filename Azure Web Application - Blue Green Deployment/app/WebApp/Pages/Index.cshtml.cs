
using Microsoft.AspNetCore.Mvc;
using Microsoft.AspNetCore.Mvc.RazorPages;
using WebApp.Services;

namespace WebApp.Pages;

public class IndexModel : PageModel
{
    private readonly BlobStorageService _blobStorageService;
    private readonly IWebHostEnvironment _environment;
    private readonly ILogger<IndexModel> _logger;

    public IndexModel(
        BlobStorageService blobStorageService,
        IWebHostEnvironment environment,
        ILogger<IndexModel> logger)
    {
        _blobStorageService = blobStorageService;
        _environment = environment;
        _logger = logger;
    }

    [BindProperty]
    public IFormFile? UploadedFile { get; set; }

    public List<string> Files { get; private set; } = [];

    public string EnvironmentName => _environment.EnvironmentName;

    public string? Message { get; private set; }

    public string? ErrorMessage { get; private set; }

    public async Task OnGetAsync(CancellationToken cancellationToken)
    {
        await LoadFilesAsync(cancellationToken);
    }

    public async Task<IActionResult> OnPostUploadAsync(
        CancellationToken cancellationToken)
    {
        if (UploadedFile == null || UploadedFile.Length == 0)
        {
            ErrorMessage = "Please select a file to upload.";
            await LoadFilesAsync(cancellationToken);
            return Page();
        }

        // Keep the original filename safe.
        var fileName = Path.GetFileName(UploadedFile.FileName);

        try
        {
            await using var stream = UploadedFile.OpenReadStream();

            await _blobStorageService.UploadFileAsync(
                stream,
                fileName,
                cancellationToken);

            Message = $"File '{fileName}' uploaded successfully.";

            await LoadFilesAsync(cancellationToken);
            return Page();
        }
        catch (Exception ex)
        {
            _logger.LogError(ex, "File upload failed.");

            ErrorMessage = "File upload failed. Please check the application logs.";
            await LoadFilesAsync(cancellationToken);
            return Page();
        }
    }

    private async Task LoadFilesAsync(CancellationToken cancellationToken)
    {
        try
        {
            Files = await _blobStorageService.ListFilesAsync(cancellationToken);
        }
        catch (Exception ex)
        {
            _logger.LogError(ex, "Unable to retrieve Blob Storage files.");

            ErrorMessage ??= "Unable to retrieve files from Blob Storage.";
        }
    }
}
