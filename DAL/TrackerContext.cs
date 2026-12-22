using DomainModel;
using Microsoft.AspNetCore.Identity;
using Microsoft.AspNetCore.Identity.EntityFrameworkCore;
using Microsoft.EntityFrameworkCore;

namespace DAL;

public class TrackerContext : IdentityDbContext<User, IdentityRole, string>
{
    public TrackerContext(DbContextOptions<TrackerContext> options) : base(options)
    {
    }

    public DbSet<Hero> Heroes { get; set; }
    public DbSet<Map> Maps { get; set; }
    public DbSet<Season> Seasons { get; set; }
    public DbSet<SeasonGroup> SeasonGroups { get; set; }
    public DbSet<GameMode> GameModes { get; set; }
    public DbSet<SquadMember> SquadMembers { get; set; }
    public DbSet<Game> Games { get; set; }
    public DbSet<RefreshToken> RefreshTokens { get; set; }

    protected override void OnModelCreating(ModelBuilder modelBuilder)
    {
        base.OnModelCreating(modelBuilder);

        modelBuilder.Entity<GameMode>()
            .HasIndex(mode => mode.Slug)
            .IsUnique();

        modelBuilder.Entity<Hero>()
            .HasIndex(hero => hero.Slug)
            .IsUnique();

        modelBuilder.Entity<Map>()
            .HasIndex(map => map.Slug)
            .IsUnique();

        modelBuilder.Entity<Season>()
            .HasIndex(season => new { season.SeasonGroupId, season.GameModeId })
            .IsUnique();

        modelBuilder.Entity<Season>()
            .HasOne(season => season.SeasonGroup)
            .WithMany(group => group.Seasons)
            .HasForeignKey(season => season.SeasonGroupId);

        modelBuilder.Entity<Season>()
            .HasOne(season => season.GameMode)
            .WithMany(mode => mode.Seasons)
            .HasForeignKey(season => season.GameModeId);

        modelBuilder.Entity<Season>()
            .HasMany(season => season.HeroPool)
            .WithMany(hero => hero.Seasons)
            .UsingEntity("SeasonHeroes");

        modelBuilder.Entity<Season>()
            .HasMany(season => season.MapPool)
            .WithMany(map => map.Seasons)
            .UsingEntity("SeasonMaps");

        modelBuilder.Entity<Game>()
            .HasMany(game => game.Heroes)
            .WithMany(hero => hero.Games)
            .UsingEntity("GameHeroes");

        modelBuilder.Entity<Game>()
            .HasMany(game => game.SquadMembers)
            .WithMany(member => member.Games)
            .UsingEntity("GameSquadMembers");

        modelBuilder.Entity<Game>()
            .HasOne(game => game.Map)
            .WithMany(map => map.Games)
            .HasForeignKey(game => game.MapId)
            .OnDelete(DeleteBehavior.Restrict);

        modelBuilder.Entity<Game>()
            .HasOne(game => game.Season)
            .WithMany(season => season.Games)
            .HasForeignKey(game => game.SeasonId);

        modelBuilder.Entity<Game>()
            .HasOne(game => game.User)
            .WithMany(user => user.Games)
            .HasForeignKey(game => game.UserId);

        modelBuilder.Entity<Game>()
            .OwnsOne(game => game.Rank, rank =>
            {
                rank.Property(value => value.Tier).HasColumnName("RankTier");
                rank.Property(value => value.Division).HasColumnName("RankDivision");
                rank.Property(value => value.Progress).HasColumnName("RankProgress");
            });

        modelBuilder.Entity<RefreshToken>()
            .HasIndex(refreshToken => refreshToken.TokenHash)
            .IsUnique();

        modelBuilder.Entity<RefreshToken>()
            .HasOne<User>()
            .WithMany()
            .HasForeignKey(refreshToken => refreshToken.UserId)
            .OnDelete(DeleteBehavior.Cascade);
    }
}