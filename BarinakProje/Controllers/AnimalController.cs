using Microsoft.AspNetCore.Mvc;
using Microsoft.AspNetCore.Authorization;
using IlkBarinakProjem.Data;
using MySqlConnector;
using System;
using System.Collections.Generic;

namespace IlkBarinakProjem.Controllers;

[Authorize]
public class AnimalController : Controller
{
    private readonly MySqlDb _db;

    public AnimalController(MySqlDb db)
    {
        _db = db;
    }

    // 1. LİSTELEME VE ÇOKLU FİLTRELEME
    public IActionResult Index(string arama, string durumFiltresi, string saglikFiltresi, string cinsiyetFiltresi)
    {
        var liste = new List<dynamic>();

        using (var baglanti = _db.GetConnection())
        {
            baglanti.Open();

            string sorgu = @"
                SELECT 
                    a.id, a.local_code, a.name, s.name AS SpeciesName, 
                    b.name AS BreedName, a.sex, a.main_status, a.health_status 
                FROM animals a
                LEFT JOIN species s ON a.species_id = s.id
                LEFT JOIN breeds b ON a.breed_id = b.id
                WHERE a.deleted_at IS NULL ";

            // 1. Canlı Arama (İsim, Çip, Kod, Küpe)
            if (!string.IsNullOrEmpty(arama))
            {
                sorgu += " AND (a.local_code LIKE @arama OR a.microchip_no LIKE @arama OR a.name LIKE @arama OR a.ear_tag LIKE @arama) ";
            }

            // 2. Durum Filtresi (Barınakta, Tedavide vb.)
            if (!string.IsNullOrEmpty(durumFiltresi) && durumFiltresi != "Tüm Durumlar")
            {
                sorgu += " AND a.main_status = @durum ";
            }

            // 3. Klinik Sağlık Filtresi
            if (!string.IsNullOrEmpty(saglikFiltresi) && saglikFiltresi != "Tüm Sağlık Durumları")
            {
                sorgu += " AND a.health_status = @saglik ";
            }

            // 4. Cinsiyet Filtresi
            if (!string.IsNullOrEmpty(cinsiyetFiltresi) && cinsiyetFiltresi != "Tüm Cinsiyetler")
            {
                sorgu += " AND a.sex = @cinsiyet ";
            }

            sorgu += " ORDER BY a.created_at DESC";

            using (var komut = new MySqlCommand(sorgu, baglanti))
            {
                if (!string.IsNullOrEmpty(arama))
                {
                    komut.Parameters.AddWithValue("@arama", "%" + arama + "%");
                }
                if (!string.IsNullOrEmpty(durumFiltresi) && durumFiltresi != "Tüm Durumlar")
                {
                    komut.Parameters.AddWithValue("@durum", durumFiltresi);
                }
                if (!string.IsNullOrEmpty(saglikFiltresi) && saglikFiltresi != "Tüm Sağlık Durumları")
                {
                    komut.Parameters.AddWithValue("@saglik", saglikFiltresi);
                }
                if (!string.IsNullOrEmpty(cinsiyetFiltresi) && cinsiyetFiltresi != "Tüm Cinsiyetler")
                {
                    komut.Parameters.AddWithValue("@cinsiyet", cinsiyetFiltresi);
                }

                using (var okuyucu = komut.ExecuteReader())
                {
                    while (okuyucu.Read())
                    {
                        liste.Add(new
                        {
                            Id = okuyucu["id"],
                            Code = okuyucu["local_code"]?.ToString() ?? "",
                            Name = okuyucu["name"] != DBNull.Value ? okuyucu["name"].ToString() : "İsimsiz",
                            Species = okuyucu["SpeciesName"] != DBNull.Value ? okuyucu["SpeciesName"].ToString() : "-",
                            Breed = okuyucu["BreedName"] != DBNull.Value ? okuyucu["BreedName"].ToString() : "-",
                            Sex = okuyucu["sex"]?.ToString() ?? "",
                            Status = okuyucu["main_status"]?.ToString() ?? "",
                            HealthStatus = okuyucu["health_status"]?.ToString() ?? ""
                        });
                    }
                }
            }

            // Hayvan Kabul Formundaki Tür listesi için species tablosundan verileri çekiyoruz
            var speciesList = new List<dynamic>();
            using (var sCmd = new MySqlCommand("SELECT id, name FROM species ORDER BY id ASC", baglanti))
            {
                using (var sReader = sCmd.ExecuteReader())
                {
                    while (sReader.Read())
                    {
                        speciesList.Add(new { Id = sReader["id"], Name = sReader["name"].ToString() });
                    }
                }
            }
            ViewBag.SpeciesList = speciesList;
        }

        // Seçilen filtreleri arayüze (View'a) geri gönderiyoruz ki inputlar seçili kalabilsin
        ViewBag.Arama = arama;
        ViewBag.DurumFiltresi = durumFiltresi;
        ViewBag.SaglikFiltresi = saglikFiltresi;
        ViewBag.CinsiyetFiltresi = cinsiyetFiltresi;
        ViewBag.ToplamKayit = liste.Count;

        return View(liste);
    }

    [HttpPost]
    public IActionResult Ekle(long SpeciesId, long? BreedId, string NewBreed, string Name, string Sex, string MicrochipNo, string EarTag, string HealthStatus, string RiskLevel, decimal? WeightKg, string EstimatedAgeText, DateTime IntakeDate, string Notes, string MainStatus)
    {
        if (SpeciesId == 0 || string.IsNullOrWhiteSpace(Sex) || string.IsNullOrWhiteSpace(MainStatus))
        {
            TempData["Hata"] = "Lütfen Tür, Cinsiyet ve Durum gibi zorunlu alanları doldurunuz!";
            return RedirectToAction("Index");
        }

        using (var baglanti = _db.GetConnection())
        {
            baglanti.Open();

            long finalSpeciesId = SpeciesId == 0 ? 1 : SpeciesId;
            long? finalBreedId = BreedId;

            if (!string.IsNullOrWhiteSpace(NewBreed))
            {
                string kontrolSorgu = "SELECT id FROM breeds WHERE species_id = @sId AND name = @bName LIMIT 1";
                using (var kontrolKomut = new MySqlCommand(kontrolSorgu, baglanti))
                {
                    kontrolKomut.Parameters.AddWithValue("@sId", finalSpeciesId);
                    kontrolKomut.Parameters.AddWithValue("@bName", NewBreed.Trim());
                    object existingId = kontrolKomut.ExecuteScalar();

                    if (existingId != null && existingId != DBNull.Value)
                    {
                        finalBreedId = Convert.ToInt64(existingId);
                    }
                    else
                    {
                        string breedInsertSorgu = "INSERT INTO breeds (species_id, name, is_active, created_at) VALUES (@sId, @bName, 1, NOW()); SELECT LAST_INSERT_ID();";
                        using (var breedKomut = new MySqlCommand(breedInsertSorgu, baglanti))
                        {
                            breedKomut.Parameters.AddWithValue("@sId", finalSpeciesId);
                            breedKomut.Parameters.AddWithValue("@bName", NewBreed.Trim());

                            object insertedId = breedKomut.ExecuteScalar();
                            if (insertedId != null && insertedId != DBNull.Value)
                            {
                                finalBreedId = Convert.ToInt64(insertedId);
                            }
                        }
                    }
                }
            }

            string localCode = "HB-" + DateTime.Now.Year + "-" + new Random().Next(1000, 9999);

            string sorgu = @"INSERT INTO animals 
                           (local_code, species_id, breed_id, name, sex, main_status, microchip_no, ear_tag, health_status, risk_level, weight_kg, estimated_age_text, intake_date, notes, created_at) 
                           VALUES (@code, @species, @breed, @name, @sex, @status, @chip, @ear, @health, @risk, @weight, @age, @intake, @notes, @created)";

            using (var komut = new MySqlCommand(sorgu, baglanti))
            {
                komut.Parameters.AddWithValue("@code", localCode);
                komut.Parameters.AddWithValue("@species", finalSpeciesId);
                komut.Parameters.AddWithValue("@breed", finalBreedId.HasValue && finalBreedId.Value > 0 ? (object)finalBreedId.Value : DBNull.Value);
                komut.Parameters.AddWithValue("@name", string.IsNullOrWhiteSpace(Name) ? (object)DBNull.Value : Name.Trim());
                komut.Parameters.AddWithValue("@sex", string.IsNullOrWhiteSpace(Sex) ? "BILINMIYOR" : Sex);
                komut.Parameters.AddWithValue("@status", string.IsNullOrWhiteSpace(MainStatus) ? "BARINAKTA" : MainStatus);
                komut.Parameters.AddWithValue("@chip", string.IsNullOrWhiteSpace(MicrochipNo) ? (object)DBNull.Value : MicrochipNo.Trim());
                komut.Parameters.AddWithValue("@ear", string.IsNullOrWhiteSpace(EarTag) ? (object)DBNull.Value : EarTag.Trim());
                komut.Parameters.AddWithValue("@health", string.IsNullOrWhiteSpace(HealthStatus) ? "BILINMIYOR" : HealthStatus);
                komut.Parameters.AddWithValue("@risk", string.IsNullOrWhiteSpace(RiskLevel) ? "NORMAL" : RiskLevel);
                komut.Parameters.AddWithValue("@weight", WeightKg.HasValue ? (object)WeightKg.Value : DBNull.Value);
                komut.Parameters.AddWithValue("@age", string.IsNullOrWhiteSpace(EstimatedAgeText) ? (object)DBNull.Value : EstimatedAgeText.Trim());
                komut.Parameters.AddWithValue("@intake", IntakeDate == default(DateTime) ? DateTime.Now.Date : IntakeDate);
                komut.Parameters.AddWithValue("@notes", string.IsNullOrWhiteSpace(Notes) ? (object)DBNull.Value : Notes.Trim());
                komut.Parameters.AddWithValue("@created", DateTime.Now);

                komut.ExecuteNonQuery();
            }
        }

        return RedirectToAction("Index");
    }

    public IActionResult Detay(int id)
    {
        using (var baglanti = _db.GetConnection())
        {
            baglanti.Open();
            string sorgu = @"
                SELECT 
                    a.*, 
                    s.name AS SpeciesName, 
                    b.name AS BreedName
                FROM animals a
                LEFT JOIN species s ON a.species_id = s.id
                LEFT JOIN breeds b ON a.breed_id = b.id
                WHERE a.id = @id";

            using (var komut = new MySqlCommand(sorgu, baglanti))
            {
                komut.Parameters.AddWithValue("@id", id);
                using (var okuyucu = komut.ExecuteReader())
                {
                    if (okuyucu.Read())
                    {
                        var model = new
                        {
                            Id = okuyucu["id"],
                            Code = okuyucu["local_code"]?.ToString() ?? "",
                            Name = okuyucu["name"] != DBNull.Value ? okuyucu["name"].ToString() : "İsimsiz",
                            Species = okuyucu["SpeciesName"] != DBNull.Value ? okuyucu["SpeciesName"].ToString() : "Belirtilmemiş",
                            Breed = okuyucu["BreedName"] != DBNull.Value ? okuyucu["BreedName"].ToString() : "Belirtilmemiş",
                            Sex = okuyucu["sex"]?.ToString() ?? "",
                            Status = okuyucu["main_status"]?.ToString() ?? "",
                            MicrochipNo = okuyucu["microchip_no"] != DBNull.Value ? okuyucu["microchip_no"].ToString() : "Yok",
                            EarTag = okuyucu["ear_tag"] != DBNull.Value ? okuyucu["ear_tag"].ToString() : "Yok",
                            HealthStatus = okuyucu["health_status"] != DBNull.Value ? okuyucu["health_status"].ToString() : "Belirtilmemiş",
                            RiskLevel = okuyucu["risk_level"] != DBNull.Value ? okuyucu["risk_level"].ToString() : "Normal",
                            Notes = okuyucu["notes"] != DBNull.Value ? okuyucu["notes"].ToString() : "Bu hayvana ait henüz bir not girilmemiş.",
                            CreatedAt = okuyucu["created_at"] != DBNull.Value ? Convert.ToDateTime(okuyucu["created_at"]).ToString("dd.MM.yyyy") : "-"
                        };
                        return View(model);
                    }
                }
            }
        }
        return RedirectToAction("Index");
    }

    public IActionResult Duzenle(int id)
    {
        return View();
    }

    [HttpPost]
    public IActionResult DuzenleKaydet(int Id, string Name, string MainStatus)
    {
        using (var baglanti = _db.GetConnection())
        {
            baglanti.Open();
            string sorgu = "UPDATE animals SET name = @name, main_status = @status WHERE id = @id";

            using (var komut = new MySqlCommand(sorgu, baglanti))
            {
                komut.Parameters.AddWithValue("@id", Id);
                komut.Parameters.AddWithValue("@name", string.IsNullOrWhiteSpace(Name) ? (object)DBNull.Value : Name.Trim());
                komut.Parameters.AddWithValue("@status", MainStatus);
                komut.ExecuteNonQuery();
            }
        }
        return RedirectToAction("Index");
    }

    [HttpGet]
    public IActionResult AraHayvanCanli(string q)
    {
        var liste = new List<dynamic>();
        using (var baglanti = _db.GetConnection())
        {
            baglanti.Open();
            string sorgu = @"
                SELECT a.id, a.local_code, a.name, s.name AS SpeciesName, b.name AS BreedName, a.sex, a.main_status 
                FROM animals a
                LEFT JOIN species s ON a.species_id = s.id
                LEFT JOIN breeds b ON a.breed_id = b.id
                WHERE a.deleted_at IS NULL 
                AND (a.name LIKE @q OR a.local_code LIKE @q OR a.microchip_no LIKE @q OR a.ear_tag LIKE @q)
                LIMIT 50";

            using (var komut = new MySqlCommand(sorgu, baglanti))
            {
                komut.Parameters.AddWithValue("@q", "%" + q + "%");
                using (var okuyucu = komut.ExecuteReader())
                {
                    while (okuyucu.Read())
                    {
                        liste.Add(new
                        {
                            id = okuyucu["id"],
                            code = okuyucu["local_code"]?.ToString() ?? "",
                            name = okuyucu["name"] != DBNull.Value ? okuyucu["name"].ToString() : "İsimsiz",
                            species = okuyucu["SpeciesName"]?.ToString() ?? "-",
                            breed = okuyucu["BreedName"]?.ToString() ?? "-",
                            sex = okuyucu["sex"]?.ToString() ?? "",
                            status = okuyucu["main_status"]?.ToString() ?? ""
                        });
                    }
                }
            }
        }
        return Json(liste);
    }

    [HttpGet]
    public IActionResult GetIrklarByTur(long speciesId)
    {
        string turAdi = "";
        var liste = new List<dynamic>();

        using (var baglanti = _db.GetConnection())
        {
            baglanti.Open();

            // ID'ye karşılık gelen tür adını species tablosundan dinamik olarak çekiyoruz
            string speciesNameQuery = "SELECT name FROM species WHERE id = @id";
            using (var sCmd = new MySqlCommand(speciesNameQuery, baglanti))
            {
                sCmd.Parameters.AddWithValue("@id", speciesId);
                var res = sCmd.ExecuteScalar();
                if (res != null)
                {
                    turAdi = res.ToString().ToUpperInvariant();
                }
            }

            if (!string.IsNullOrEmpty(turAdi))
            {
                string sorgu = "SELECT irk_adi FROM irklar WHERE tur = @tur ORDER BY irk_adi ASC";
                using (var komut = new MySqlCommand(sorgu, baglanti))
                {
                    komut.Parameters.AddWithValue("@tur", turAdi);
                    using (var okuyucu = komut.ExecuteReader())
                    {
                        while (okuyucu.Read())
                        {
                            liste.Add(new
                            {
                                id = okuyucu["irk_adi"]?.ToString() ?? "",
                                text = okuyucu["irk_adi"]?.ToString() ?? ""
                            });
                        }
                    }
                }
            }
        }
        return Json(liste);
    }

    [HttpGet]
    public IActionResult GetSaglikGecmisi(int id)
    {
        var muayeneler = new List<dynamic>();
        var asilar = new List<dynamic>();
        var operasyonlar = new List<dynamic>();

        using (var baglanti = _db.GetConnection())
        {
            baglanti.Open();

            string sorguMuayene = "SELECT examination_date, diagnosis, notes, next_control_date FROM health_examinations WHERE animal_id = @id ORDER BY examination_date DESC";
            using (var komut = new MySqlCommand(sorguMuayene, baglanti))
            {
                komut.Parameters.AddWithValue("@id", id);
                using (var okuyucu = komut.ExecuteReader())
                {
                    while (okuyucu.Read())
                    {
                        muayeneler.Add(new
                        {
                            Tarih = okuyucu["examination_date"] != DBNull.Value ? Convert.ToDateTime(okuyucu["examination_date"]).ToString("dd.MM.yyyy HH:mm") : "-",
                            Teshis = okuyucu["diagnosis"]?.ToString() ?? "-",
                            Notlar = okuyucu["notes"]?.ToString() ?? "-",
                            SonrakiKontrol = okuyucu["next_control_date"] != DBNull.Value ? Convert.ToDateTime(okuyucu["next_control_date"]).ToString("dd.MM.yyyy") : "-"
                        });
                    }
                }
            }

            string sorguAsi = @"
                SELECT vaccine_name, applied_date AS tarih, next_due_date, notes FROM vaccinations WHERE animal_id = @id
                UNION
                SELECT vaccine_name, application_date AS tarih, next_due_date, notes FROM vaccines WHERE animal_id = @id
                ORDER BY tarih DESC";

            using (var komut = new MySqlCommand(sorguAsi, baglanti))
            {
                komut.Parameters.AddWithValue("@id", id);
                using (var okuyucu = komut.ExecuteReader())
                {
                    while (okuyucu.Read())
                    {
                        asilar.Add(new
                        {
                            AsiAdi = okuyucu["vaccine_name"]?.ToString() ?? "-",
                            UygulamaTarihi = okuyucu["tarih"] != DBNull.Value ? Convert.ToDateTime(okuyucu["tarih"]).ToString("dd.MM.yyyy") : "-",
                            GelecekAsiTarihi = okuyucu["next_due_date"] != DBNull.Value ? Convert.ToDateTime(okuyucu["next_due_date"]).ToString("dd.MM.yyyy") : "-",
                            Notlar = okuyucu["notes"]?.ToString() ?? "-"
                        });
                    }
                }
            }

            string sorguOperasyon = "SELECT operation_date, status, operation_notes FROM sterilizations WHERE animal_id = @id ORDER BY operation_date DESC";
            using (var komut = new MySqlCommand(sorguOperasyon, baglanti))
            {
                komut.Parameters.AddWithValue("@id", id);
                using (var okuyucu = komut.ExecuteReader())
                {
                    while (okuyucu.Read())
                    {
                        operasyonlar.Add(new
                        {
                            Tarih = okuyucu["operation_date"] != DBNull.Value ? Convert.ToDateTime(okuyucu["operation_date"]).ToString("dd.MM.yyyy") : "-",
                            Durum = okuyucu["status"]?.ToString() ?? "-",
                            Notlar = okuyucu["operation_notes"]?.ToString() ?? "-"
                        });
                    }
                }
            }
        }

        return Json(new { muayeneler = muayeneler, asilar = asilar, operasyonlar = operasyonlar });
    }
}