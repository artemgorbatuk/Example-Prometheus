using Prometheus;

#region Add services to the container.
var builder = WebApplication.CreateBuilder(args);
builder.Services.AddControllers();
builder.Services.AddHealthChecks();
#endregion

#region Configure the HTTP request pipeline.
var app = builder.Build();
app.UseRouting();
app.UseHttpMetrics();
app.MapControllers();
app.MapHealthChecks("/health");
app.MapMetrics();
app.Run();
#endregion