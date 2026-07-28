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

            // 1. Kullanýcýlarý çekiyoruz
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

            // Kontrol Paneli Ýstatistikleri
            try
            {
                using (var cmd = new MySqlCommand("SELECT COUNT(*) FROM animals", baglanti))
                    ViewBag.Toplam = Convert.ToInt32(cmd.ExecuteScalar());

                using (var cmd = new MySqlCommand("SELECT COUNT(*) FROM adoptions", baglanti))
                    ViewBag.Sahiplendirilen = Convert.ToInt32(cmd.ExecuteScalar());

                using (var cmd = new MySqlCommand("SELECT COUNT(*) FROM examinations", baglanti))
                    ViewBag.Hasta = Convert.ToInt32(cmd.ExecuteScalar());

                using (var cmd = new MySqlCommand("SELECT COUNT(*) FROM quarantines WHERE exit_date IS NULL", baglanti))
                    ViewBag.KarantinaSayisi = Convert.ToInt32(cmd.ExecuteScalar());

                using (var cmd = new MySqlCommand("SELECT COUNT(*) FROM examinations WHERE status = 'DEVAM_EDIYOR'", baglanti))
                    ViewBag.TedaviSayisi = Convert.ToInt32(cmd.ExecuteScalar());
            }
            catch
            {
                ViewBag.Toplam = 0;
                ViewBag.Sahiplendirilen = 0;
                ViewBag.Hasta = 0;
                ViewBag.KarantinaSayisi = 0;
                ViewBag.TedaviSayisi = 0;
            }

            // Aktif Saha Ýhbarlarý Listesi
            var aktifIhbarlar = new List<object>();
            try
            {
                string ihbarSorgu = "SELECT complaint_no, type, location, status FROM complaints WHERE status != 'TAMAMLANDI' ORDER BY id DESC LIMIT 5";
                using (var iKomut = new MySqlCommand(ihbarSorgu, baglanti))
                using (var iOkuyucu = iKomut.ExecuteReader())
                {
                    while (iOkuyucu.Read())
                    {
                        aktifIhbarlar.Add(new
                        {
                            ComplaintNo = iOkuyucu["complaint_no"]?.ToString() ?? "",
                            Type = iOkuyucu["type"]?.ToString() ?? "",
                            Location = iOkuyucu["location"]?.ToString() ?? "",
                            Status = iOkuyucu["status"]?.ToString() ?? "YENI"
                        });
                    }
                }
            }
            catch { }
            ViewBag.AktifIhbarlar = aktifIhbarlar;

            // 2. Kontrol paneli için ajanda görevlerini çekiyoruz (YAPILDI olmayanlar - ViewBag.Bildirimler)
            var bildirimler = new List<dynamic>();
            string ajandaSorgu = "SELECT id, baslik, detay, 'primary' as Tip FROM ajanda_notlari WHERE durum != 'YAPILDI' ORDER BY id DESC";

            using (var aKomut = new MySqlCommand(ajandaSorgu, baglanti))
            using (var aOkuyucu = aKomut.ExecuteReader())
            {
                while (aOkuyucu.Read())
                {
                    bildirimler.Add(new
                    {
                        Id = aOkuyucu["id"],
                        Baslik = aOkuyucu["baslik"]?.ToString() ?? "",
                        Detay = aOkuyucu["detay"]?.ToString() ?? "",
                        Tip = aOkuyucu["Tip"]?.ToString() ?? "primary"
                    });
                }
            }
            ViewBag.Bildirimler = bildirimler;
        }

        return View(liste);
    }

    // 1. Yeni Etkinlik / Görev Ekleme (Kiþisel Ajanda Sayfasýndan)
    [HttpPost]
    public IActionResult AjandaGorevEkle(string etkinlik_tarihi, string baslik)
    {
        if (!string.IsNullOrWhiteSpace(etkinlik_tarihi) && !string.IsNullOrWhiteSpace(baslik))
        {
            using (var baglanti = _db.GetConnection())
            {
                baglanti.Open();
                // ENUM'a uygun 'BEKLIYOR' deðeriyle kayýt atýyoruz
                string sorgu = "INSERT INTO ajanda_notlari (baslik, detay, etkinlik_tarihi, durum, created_at) VALUES (@baslik, '', @tarih, 'BEKLIYOR', NOW())";
                using (var komut = new MySqlCommand(sorgu, baglanti))
                {
                    komut.Parameters.AddWithValue("@baslik", baslik.Trim());
                    komut.Parameters.AddWithValue("@tarih", Convert.ToDateTime(etkinlik_tarihi));
                    komut.ExecuteNonQuery();
                }
            }
        }
        return RedirectToAction("KisiselAjanda");
    }

    // FullCalendar için etkinlikleri JSON formatýnda döndüren metot
    [HttpGet]
    public IActionResult AjandaEtkinlikleriGetir()
    {
        var etkinlikler = new List<object>();

        using (var baglanti = _db.GetConnection())
        {
            baglanti.Open();
            string sorgu = "SELECT id, baslik, etkinlik_tarihi, durum FROM ajanda_notlari ORDER BY etkinlik_tarihi ASC";

            using (var komut = new MySqlCommand(sorgu, baglanti))
            using (var okuyucu = komut.ExecuteReader())
            {
                while (okuyucu.Read())
                {
                    int id = Convert.ToInt32(okuyucu["id"]);
                    string baslik = okuyucu["baslik"]?.ToString() ?? "";
                    DateTime tarih = Convert.ToDateTime(okuyucu["etkinlik_tarihi"]);
                    string durum = okuyucu["durum"]?.ToString() ?? "BEKLIYOR";

                    string renk = "#0d6efd"; // Mavi (Planlanan)
                    if (durum == "YAPILDI")
                    {
                        renk = "#6c757d"; // Gri (Tamamlanan)
                        baslik = "[Tamamlandý] " + baslik;
                    }
                    else if (durum == "IPTAL")
                    {
                        renk = "#dc3545"; // Kýrmýzý (Ýptal)
                    }
                    else if (tarih.Date < DateTime.Today)
                    {
                        renk = "#ffc107"; // Sarý (Geçmiþ / Bekleyen)
                    }

                    etkinlikler.Add(new
                    {
                        id = id,
                        title = baslik,
                        start = tarih.ToString("yyyy-MM-dd"),
                        color = renk
                    });
                }
            }
        }

        return Json(etkinlikler);
    }

    // Yeni Etkinlik Kaydetme (Takvime Ekle)
    [HttpPost]
    public IActionResult EtkinlikKaydet(string baslik, string tarih)
    {
        if (!string.IsNullOrWhiteSpace(baslik) && !string.IsNullOrWhiteSpace(tarih))
        {
            using (var baglanti = _db.GetConnection())
            {
                baglanti.Open();
                string sorgu = "INSERT INTO ajanda_notlari (baslik, detay, etkinlik_tarihi, durum, created_at) VALUES (@baslik, '', @tarih, 'BEKLIYOR', NOW())";
                using (var komut = new MySqlCommand(sorgu, baglanti))
                {
                    komut.Parameters.AddWithValue("@baslik", baslik.Trim());
                    komut.Parameters.AddWithValue("@tarih", Convert.ToDateTime(tarih));
                    komut.ExecuteNonQuery();
                }
            }
        }
        return Ok();
    }

    // Etkinlik Güncelleme
    [HttpPost]
    public IActionResult EtkinlikGuncelle(int id, string baslik, string tarih)
    {
        if (id > 0 && !string.IsNullOrWhiteSpace(baslik) && !string.IsNullOrWhiteSpace(tarih))
        {
            using (var baglanti = _db.GetConnection())
            {
                baglanti.Open();
                string sorgu = "UPDATE ajanda_notlari SET baslik = @baslik, etkinlik_tarihi = @tarih WHERE id = @id";
                using (var komut = new MySqlCommand(sorgu, baglanti))
                {
                    komut.Parameters.AddWithValue("@baslik", baslik.Trim());
                    komut.Parameters.AddWithValue("@tarih", Convert.ToDateTime(tarih));
                    komut.Parameters.AddWithValue("@id", id);
                    komut.ExecuteNonQuery();
                }
            }
        }
        return Ok();
    }

    // Etkinlik Silme veya Yapýldý Olarak Ýþaretleme
    [HttpPost]
    [HttpPost]
    public IActionResult AjandaIslemGuncelle(int id, string islem)
    {
        if (id > 0 && !string.IsNullOrWhiteSpace(islem))
        {
            using (var baglanti = _db.GetConnection())
            {
                baglanti.Open();
                string sorgu = "";

                if (islem == "sil")
                {
                    sorgu = "DELETE FROM ajanda_notlari WHERE id = @id";
                }
                else if (islem == "yapildi")
                {
                    sorgu = "UPDATE ajanda_notlari SET durum = 'YAPILDI' WHERE id = @id";
                }

                if (!string.IsNullOrEmpty(sorgu))
                {
                    using (var komut = new MySqlCommand(sorgu, baglanti))
                    {
                        komut.Parameters.AddWithValue("@id", id);
                        komut.ExecuteNonQuery();
                    }
                }
            }
        }
        return Ok();
    }
    // Görevi Tamamlandý Olarak Güncelleme (Yeþil týk AJAX isteði için)
    [HttpPost]
    public IActionResult AjandaGorevTamamla(int id)
    {
        using (var baglanti = _db.GetConnection())
        {
            baglanti.Open();
            string sorgu = "UPDATE ajanda_notlari SET durum = 'YAPILDI' WHERE id = @id";
            using (var komut = new MySqlCommand(sorgu, baglanti))
            {
                komut.Parameters.AddWithValue("@id", id);
                komut.ExecuteNonQuery();
            }
        }
        return Json(new { success = true });
    }

    [HttpGet]
    public IActionResult KisiselAjanda()
    {
        return View();
    }
}