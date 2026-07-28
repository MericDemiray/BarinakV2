using Microsoft.AspNetCore.Mvc;
using Microsoft.AspNetCore.Authorization;
using IlkBarinakProjem.Data;
using MySqlConnector;
using System.Security.Claims;
using System.Collections.Generic;
using System;

namespace IlkBarinakProjem.Controllers;

[Authorize(Roles = "Admin,Yonetici")]
public class AdminController : Controller
{
    private readonly MySqlDb _db;

    public AdminController(MySqlDb db)
    {
        _db = db;
    }

    public IActionResult Index()
    {
        var liste = new List<dynamic>();

        using (var baglanti = _db.GetConnection())
        {
            baglanti.Open();
            string sorgu = "SELECT id, username, full_name, role, created_at FROM users WHERE deleted_at IS NULL ORDER BY id DESC";

            using (var komut = new MySqlCommand(sorgu, baglanti))
            using (var okuyucu = komut.ExecuteReader())
            {
                while (okuyucu.Read())
                {
                    liste.Add(new
                    {
                        Id = okuyucu["id"],
                        Username = okuyucu["username"]?.ToString() ?? "",
                        FullName = okuyucu["full_name"]?.ToString() ?? "",
                        Role = okuyucu["role"]?.ToString() ?? "",
                        CreatedAt = okuyucu["created_at"] != DBNull.Value ? Convert.ToDateTime(okuyucu["created_at"]).ToString("dd.MM.yyyy HH:mm") : "-"
                    });
                }
            }
        }

        return View(liste);
    }
}