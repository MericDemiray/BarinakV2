using Microsoft.AspNetCore.Mvc;
using IlkBarinakProjem.Data;
using MySqlConnector;
using Microsoft.AspNetCore.Authorization;
using System;
using System.Collections.Generic;

namespace IlkBarinakProjem.Controllers;

[Authorize]
public class CategoryController : Controller
{
    private readonly MySqlDb _db;

    public CategoryController(MySqlDb db)
    {
        _db = db;
    }

    public IActionResult Index(string arama)
    {
        var turlerListesi = new List<dynamic>();

        using (var baglanti = _db.GetConnection())
        {
            baglanti.Open();

            // 1. Sistemdeki TÜM türleri çekiyoruz (Boş olanlar da dahil kartları görünecek)
            string speciesQuery = "SELECT id, name FROM species ORDER BY id ASC";
            var speciesList = new List<Tuple<int, string>>();

            using (var sCmd = new MySqlCommand(speciesQuery, baglanti))
            {
                using (var sReader = sCmd.ExecuteReader())
                {
                    while (sReader.Read())
                    {
                        speciesList.Add(new Tuple<int, string>(Convert.ToInt32(sReader["id"]), sReader["name"].ToString()));
                    }
                }
            }

            // 2. Her tür için kart oluşturuyoruz
            foreach (var species in speciesList)
            {
                int speciesId = species.Item1;
                string speciesName = species.Item2;
                string turUpper = speciesName.ToUpperInvariant();

                var irklar = new List<dynamic>();

                string finalSorgu = @"
                SELECT 
                    i.id AS BreedId,
                    i.irk_adi AS BreedName,
                    (
                      SELECT COUNT(*) FROM animals a 
                      LEFT JOIN breeds b ON a.breed_id = b.id 
                      WHERE (b.name = i.irk_adi OR a.breed_id = i.id) 
                      AND a.species_id = @sId AND a.deleted_at IS NULL
                    ) AS AnimalCount
                FROM irklar i
                WHERE i.tur = @tur
                HAVING AnimalCount > 0";

                if (!string.IsNullOrWhiteSpace(arama))
                {
                    finalSorgu += " AND i.irk_adi LIKE @arama ";
                }

                finalSorgu += " ORDER BY i.irk_adi ASC";

                using (var iCmd = new MySqlCommand(finalSorgu, baglanti))
                {
                    iCmd.Parameters.AddWithValue("@tur", turUpper);
                    iCmd.Parameters.AddWithValue("@sId", speciesId);
                    if (!string.IsNullOrWhiteSpace(arama))
                    {
                        iCmd.Parameters.AddWithValue("@arama", "%" + arama.Trim() + "%");
                    }

                    using (var iReader = iCmd.ExecuteReader())
                    {
                        while (iReader.Read())
                        {
                            irklar.Add(new
                            {
                                BreedId = iReader["BreedId"],
                                BreedName = iReader["BreedName"].ToString(),
                                Count = Convert.ToInt32(iReader["AnimalCount"])
                            });
                        }
                    }
                }

                // Türlerin tamamını listeye ekliyoruz ki ekranda tüm türlerin kartları (Köpek, Kedi, Kuş, Tavşan vb.) görünsün
                turlerListesi.Add(new
                {
                    SpeciesId = speciesId,
                    SpeciesName = speciesName,
                    Irklar = irklar
                });
            }
        }

        ViewBag.Arama = arama;
        return View(turlerListesi);
    }
    [HttpPost]
    public IActionResult TurEkle(string speciesName)
    {
        if (!string.IsNullOrWhiteSpace(speciesName))
        {
            using (var baglanti = _db.GetConnection())
            {
                baglanti.Open();
                string sorgu = "INSERT INTO species (name) VALUES (@name)";
                using (var komut = new MySqlCommand(sorgu, baglanti))
                {
                    komut.Parameters.AddWithValue("@name", speciesName.Trim());
                    komut.ExecuteNonQuery();
                }
            }
        }
        return RedirectToAction("Index");
    }
    [HttpPost]
    public IActionResult IrkEkle(int speciesId, string breedName)
    {
        if (speciesId > 0 && !string.IsNullOrWhiteSpace(breedName))
        {
            using (var baglanti = _db.GetConnection())
            {
                baglanti.Open();

                // Tür ID'sine göre metinsel tür adını buluyoruz
                string turAdiStr = "DİĞER";
                string speciesNameQuery = "SELECT name FROM species WHERE id = @id";
                using (var sCmd = new MySqlCommand(speciesNameQuery, baglanti))
                {
                    sCmd.Parameters.AddWithValue("@id", speciesId);
                    var res = sCmd.ExecuteScalar();
                    if (res != null)
                    {
                        turAdiStr = res.ToString().ToUpperInvariant();
                    }
                }

                // irklar tablosuna ilgili türe ait yeni ırkı ekliyoruz
                string irklarQuery = "INSERT IGNORE INTO irklar (tur, irk_adi, boyut_kategorisi, koken_ulke) VALUES (@tur, @irkAdi, 'ORTA', 'Bilinmiyor')";
                using (var irkKomut = new MySqlCommand(irklarQuery, baglanti))
                {
                    irkKomut.Parameters.AddWithValue("@tur", turAdiStr);
                    irkKomut.Parameters.AddWithValue("@irkAdi", breedName.Trim());
                    irkKomut.ExecuteNonQuery();
                }
            }
        }
        return RedirectToAction("Index");
    }
}