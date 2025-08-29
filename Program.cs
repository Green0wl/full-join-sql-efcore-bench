using Microsoft.EntityFrameworkCore;
using Microsoft.Extensions.Logging;
using Microsoft.Extensions.Logging.Debug;

namespace c;

[Keyless]
public class T0
{
#pragma warning disable IDE1006, CA1707
    public long t0_id { get; set; }
    public required string n0 { get; set; }
}

[Keyless]
public class T1
{
    public long t1_id { get; set; }
    public required string n1 { get; set; }
}

public class AppContext(DbContextOptions<AppContext> options)
  : DbContext(options)
{
#pragma warning disable CS8618
    public DbSet<T0> t0 { get; set; }
    public DbSet<T1> t1 { get; set; }
#pragma warning restore CS8618
#pragma warning restore IDE1006, CA1707

    protected override void OnConfiguring(DbContextOptionsBuilder optionsBuilder)
    {
        _ = optionsBuilder
            .UseNpgsql("Host=127.0.0.1:5432;Database=sandbox;Username=admin;Password=root;")
            .LogTo(Console.WriteLine, LogLevel.Debug);
    }
}

public class Program
{
    public static readonly LoggerFactory LoggerFactory = new([new DebugLoggerProvider()]);

    private static void Main()
    {
        Task.WaitAll(Run());
    }

    public static async Task Run()
    {
        DbContextOptions<AppContext> options = new DbContextOptionsBuilder<AppContext>().Options;

        using AppContext ctx = new(options);

        var q1 = (
            from l in ctx.t0
            from r in ctx.t1
              .Where(r => r.n1 == l.n0)
              .DefaultIfEmpty()
            select new { l, r }
        ).AsQueryable();

        var q2 = (
            from r in ctx.t1
            from l in ctx.t0
              .Where(l => l.n0 == r.n1)
              .DefaultIfEmpty()
            where l.n0 == null
            select new { l, r }
        ).AsQueryable();

        var result = await q1
            .Concat(q2)
            .Select(x => new
            {
                ln0 = x.l == null ? null : x.l.n0,
                rn0 = x.r == null ? null : x.r.n1
            })
            .ToListAsync();
    }
}
