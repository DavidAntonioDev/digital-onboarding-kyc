var builder = WebApplication.CreateBuilder(args);

// Railway sets PORT. Without it, the API uses port 5000.
var port = Environment.GetEnvironmentVariable("PORT");
if (!string.IsNullOrEmpty(port))
{
    builder.WebHost.UseUrls($"http://*:{port}");
}

builder.Services.AddControllers();
builder.Services.AddHealthChecks();

var app = builder.Build();

// In production, wwwroot holds the built Angular page (D12).
app.UseDefaultFiles();
app.UseStaticFiles();

app.MapControllers();
app.MapHealthChecks("/health");

app.Run();
