using Microsoft.AspNetCore.Mvc;
using Microsoft.AspNetCore.Authorization;
using IlkBarinakProjem.Data;
using MySqlConnector;
using System;

namespace IlkBarinakProjem.Controllers;

[Authorize(Roles = "Yonetici")] // Sadece yöneticiler erişebilir
public class SettingsController : Controller
{
    private readonly MySqlDb _db;

    public SettingsController(MySqlDb db)
    {
        _db = db;
    }

    public IActionResult Index()
    {
        // Ayarları veritabanından dinamik çekiyoruz
        using (var baglanti = _db.GetConnection())
        {
            baglanti.Open();
            string sorgu = "SELECT * FROM app_settings LIMIT 1";
            using (var komut = new MySqlCommand(sorgu, baglanti))
            using (var okuyucu = komut.ExecuteReader())
            {
                if (okuyucu.Read())
                {
                    ViewBag.ShelterName = okuyucu["shelter_name"]?.ToString();
                    ViewBag.Phone = okuyucu["phone"]?.ToString();
                    ViewBag.Email = okuyucu["email"]?.ToString();
                    ViewBag.Address = okuyucu["address"]?.ToString();
                    ViewBag.Capacity = okuyucu["capacity"];
                    ViewBag.StockLimit = okuyucu["stock_limit"];
                    ViewBag.Theme = okuyucu["theme"]?.ToString();
                }
            }
        }
        return View();
    }

    [HttpPost]
    public IActionResult Kaydet(string ShelterName, string Phone, string Email, string Address, int Capacity, int StockLimit, string Theme)
    {
        using (var baglanti = _db.GetConnection())
        {
            baglanti.Open();
            string sorgu = @"UPDATE app_settings SET 
                             shelter_name = @name, phone = @phone, email = @email, 
                             address = @addr, capacity = @cap, stock_limit = @stock, theme = @theme";

            using (var komut = new MySqlCommand(sorgu, baglanti))
            {
                komut.Parameters.AddWithValue("@name", ShelterName);
                komut.Parameters.AddWithValue("@phone", Phone);
                komut.Parameters.AddWithValue("@email", Email);
                komut.Parameters.AddWithValue("@addr", Address);
                komut.Parameters.AddWithValue("@cap", Capacity);
                komut.Parameters.AddWithValue("@stock", StockLimit);
                komut.Parameters.AddWithValue("@theme", Theme);
                komut.ExecuteNonQuery();
            }
        }

        TempData["SuccessMessage"] = "Sistem ayarları başarıyla güncellendi!";
        return RedirectToAction("Index");
    }
}