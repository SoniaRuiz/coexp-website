using System.Threading;
using CoExp_Web.Adapters;
using Microsoft.AspNetCore.Builder;
using Microsoft.Extensions.DependencyInjection;
using Microsoft.Extensions.Hosting;

var builder = WebApplication.CreateBuilder(args);
builder.Services.AddControllersWithViews();
// HttpAdapter applies its own timeout to each request
builder.Services.AddHttpClient<HttpAdapter>(client => client.Timeout = Timeout.InfiniteTimeSpan);

var app = builder.Build();

if (app.Environment.IsProduction())
{
    app.UsePathBase("/coexp");
    app.UseHttpsRedirection();
}

// In Docker the pages call /docker/API/...
if (app.Environment.IsEnvironment("Docker"))
{
    app.UsePathBase("/docker");
}

app.UseExceptionHandler("/Run/Error");
app.UseStaticFiles();
app.UseRouting();
app.MapControllerRoute("default", "{controller=Run}/{action=Index}/{id?}");
app.Run();