using Microsoft.AspNetCore.Mvc;
using Microsoft.AspNetCore.Authorization;
using IlkBarinakProjem.Data;
using MySqlConnector;
using System;
using System.Collections.Generic;
using System.Security.Claims;

namespace IlkBarinakProjem.Controllers;

[Authorize]
public class AdoptionController : Controller
{
    private readonly MySqlDb _db;

    public AdoptionController(MySqlDb db)
    {
        _db = db;
    }

    public IActionResult Index(string search)
    {
        var list = new List<dynamic>();

        using (var baglanti = _db.GetConnection())
        {
            baglanti.Open();
            string sorgu = @"
                SELECT ad.id, ad.adopter_name, ad.adopter_phone, ad.adoption_date, ad.status, 
                       a.name AS AnimalName, a.local_code AS AnimalCode
                FROM adoptions ad
                JOIN animals a ON ad.animal_id = a.id
                WHERE ad.deleted_at IS NULL";

            if (!string.IsNullOrEmpty(search))
            {
                sorgu += " AND (ad.adopter_name LIKE @s OR ad.adopter_phone LIKE @s OR a.name LIKE @s)";
            }
            sorgu += " ORDER BY ad.adoption_date DESC";

            using (var komut = new MySqlCommand(sorgu, baglanti))
            {
                if (!string.IsNullOrEmpty(search))
                {
                    komut.Parameters.AddWithValue("@s", "%" + search + "%");
                }

                using (var okuyucu = komut.ExecuteReader())
                {
                    while (okuyucu.Read())
                    {
                        list.Add(new
                        {
                            Id = okuyucu["id"],
                            AdopterName = okuyucu["adopter_name"]?.ToString() ?? "",
                            AdopterPhone = okuyucu["adopter_phone"]?.ToString() ?? "",
                            AnimalName = okuyucu["AnimalName"]?.ToString() ?? "İsimsiz",
                            AnimalCode = okuyucu["AnimalCode"]?.ToString() ?? "",
                            AdoptionDate = okuyucu["adoption_date"] != DBNull.Value ? Convert.ToDateTime(okuyucu["adoption_date"]).ToString("dd.MM.yyyy") : "-",
                            Status = okuyucu["status"]?.ToString() ?? ""
                        });
                    }
                }
            }
        }

        ViewBag.Search = search;
        return View(list);
    }
}