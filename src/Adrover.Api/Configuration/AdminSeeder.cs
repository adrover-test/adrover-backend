using Adrover.Data.Context;
using Adrover.Domain.Entities;
using Adrover.Infrastructure.Services;
using Microsoft.EntityFrameworkCore;

namespace Adrover.Api.Configuration;

public static class AdminSeeder
{
    private const string Email = "Admin@adrover.in";

    public static async Task SeedAsync(AdRoverDbContext db, IPasswordService passwords, string? password, string? phone)
    {
        if (string.IsNullOrWhiteSpace(password))
            throw new InvalidOperationException("Set AdminSeed:Password or ADROVER_SEED_ADMIN_PASSWORD before running the admin seed.");

        var user = await db.Users.SingleOrDefaultAsync(u => u.Email.ToLower() == Email.ToLower());
        var now = DateTime.UtcNow;
        phone = phone?.Trim();
        if (string.IsNullOrWhiteSpace(phone))
            phone = null;
        if ((user == null && phone == null) || phone?.Length > 20)
            throw new InvalidOperationException("Set AdminSeed:Phone or ADROVER_SEED_ADMIN_PHONE to a unique phone number of at most 20 characters when creating the admin.");
        if (phone != null && await db.Users.AnyAsync(u => u.Phone == phone && (user == null || u.Id != user.Id)))
            throw new InvalidOperationException("The seed admin phone number is already used by another user.");

        if (user == null)
        {
            user = new User
            {
                Id = Guid.NewGuid(),
                Phone = phone!,
                CreatedAt = now
            };
            db.Users.Add(user);
        }
        else
        {
            var tokens = await db.RefreshTokens.Where(t => t.UserId == user.Id && t.RevokedAt == null).ToListAsync();
            foreach (var token in tokens)
                token.RevokedAt = now;
            user.UpdatedAt = now;
        }

        user.Email = Email;
        user.FullName = "Admin";
        if (phone != null)
            user.Phone = phone;
        user.Role = UserRole.SuperAdmin;
        user.IsActive = true;
        user.PasswordHash = passwords.HashPassword(password);
        await db.SaveChangesAsync();
    }
}
