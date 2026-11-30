using System.Net;
using System.Net.Sockets;
using Adrover.Backend.Services;
using Microsoft.Extensions.Configuration;
using Microsoft.Extensions.FileProviders;
using Microsoft.Extensions.Hosting;
using Microsoft.Extensions.Logging.Abstractions;

internal static class InquiryRegressionChecks
{
    public static async Task RunAsync()
    {
        var inquiry = new Dictionary<string, string>
        {
            ["name"] = "Test Client", ["business"] = "Test Business",
            ["email"] = "client@example.com", ["phone"] = "",
            ["goal"] = "Discuss a campaign idea", ["format"] = "Cabs", ["message"] = ""
        };
        var settings = new Dictionary<string, string?>();
        var configuration = new ConfigurationBuilder().AddInMemoryCollection(settings).Build();
        var service = new InquiryService(new UnusedHttpClientFactory(), configuration,
            new TestEnvironment(), NullLogger<InquiryService>.Instance);

        var missingAdmin = await service.SendAsync(inquiry, "test", CancellationToken.None);
        Check(missingAdmin.Count == 1 && !missingAdmin[0].Accepted && !missingAdmin[0].Simulated
            && missingAdmin[0].Error == "SMTP credentials or admin/sender email are not configured correctly.",
            "An invalid admin address must fail explicitly.");

        configuration["Smtp:AdminEmail"] = "admin@example.com";
        var missingCredentials = await service.SendAsync(inquiry, "test", CancellationToken.None);
        Check(!missingCredentials[0].Accepted && missingCredentials[0].Error != null,
            "Missing SMTP credentials must not report acceptance.");

        var listener = new TcpListener(IPAddress.Loopback, 0);
        listener.Start();
        try
        {
            configuration["Smtp:Host"] = "127.0.0.1";
            configuration["Smtp:Port"] = ((IPEndPoint)listener.LocalEndpoint).Port.ToString();
            configuration["Smtp:Username"] = "test-user";
            configuration["Smtp:Password"] = "test-password";
            configuration["Smtp:FromEmail"] = "sender@example.com";
            var accept = listener.AcceptTcpClientAsync();
            var send = service.SendAsync(inquiry, "test", CancellationToken.None);
            using (await accept.WaitAsync(TimeSpan.FromSeconds(10))) { }
            var interrupted = await send.WaitAsync(TimeSpan.FromSeconds(10));
            Check(!interrupted[0].Accepted && interrupted[0].Error is string error
                && error.Contains("acceptance is unknown", StringComparison.OrdinalIgnoreCase),
                "An interrupted SMTP connection must report an uncertain outcome.");
        }
        finally
        {
            listener.Stop();
        }

        Console.WriteLine("Inquiry regression checks passed: configuration failures and uncertain SMTP delivery.");
    }

    private static void Check(bool condition, string message)
    {
        if (!condition) throw new InvalidOperationException(message);
    }

    private sealed class UnusedHttpClientFactory : IHttpClientFactory
    {
        public HttpClient CreateClient(string name) => throw new InvalidOperationException("HTTP was not expected.");
    }

    private sealed class TestEnvironment : IHostEnvironment
    {
        public string EnvironmentName { get; set; } = Environments.Production;
        public string ApplicationName { get; set; } = "InquiryRegressionChecks";
        public string ContentRootPath { get; set; } = AppContext.BaseDirectory;
        public IFileProvider ContentRootFileProvider { get; set; } = new NullFileProvider();
    }
}
