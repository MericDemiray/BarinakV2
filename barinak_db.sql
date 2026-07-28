-- phpMyAdmin SQL Dump
-- version 5.2.3
-- https://www.phpmyadmin.net/
--
-- Anamakine: localhost:8889
-- Üretim Zamanı: 24 Tem 2026, 06:41:45
-- Sunucu sürümü: 8.0.44
-- PHP Sürümü: 8.3.30

SET SQL_MODE = "NO_AUTO_VALUE_ON_ZERO";
START TRANSACTION;
SET time_zone = "+00:00";


/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!40101 SET NAMES utf8mb4 */;

--
-- Veritabanı: `barinak_db`
--

-- --------------------------------------------------------

--
-- Tablo için tablo yapısı `adopters`
--

CREATE TABLE `adopters` (
  `id` bigint UNSIGNED NOT NULL,
  `full_name` varchar(191) COLLATE utf8mb3_turkish_ci NOT NULL,
  `national_id` varchar(20) COLLATE utf8mb3_turkish_ci DEFAULT NULL,
  `phone` varchar(50) COLLATE utf8mb3_turkish_ci NOT NULL,
  `email` varchar(191) COLLATE utf8mb3_turkish_ci DEFAULT NULL,
  `address` text COLLATE utf8mb3_turkish_ci,
  `district` varchar(100) COLLATE utf8mb3_turkish_ci DEFAULT NULL,
  `city` varchar(100) COLLATE utf8mb3_turkish_ci DEFAULT NULL,
  `notes` text COLLATE utf8mb3_turkish_ci,
  `kvkk_consent` tinyint UNSIGNED NOT NULL DEFAULT '0',
  `created_at` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at` datetime DEFAULT NULL,
  `deleted_at` datetime DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_turkish_ci;

--
-- Tablo döküm verisi `adopters`
--

INSERT INTO `adopters` (`id`, `full_name`, `national_id`, `phone`, `email`, `address`, `district`, `city`, `notes`, `kvkk_consent`, `created_at`, `updated_at`, `deleted_at`) VALUES
(1, 'Ramazan Uyanık', NULL, '05433739924', 'ruyanik17@gmail.com', 'Cevat Paşa Mahallesi Bahriye Üçok Caddesi no 18/4 Merkez Çanakkale', 'Merkez', 'Merkez', 'ddd', 1, '2026-07-08 09:56:31', NULL, NULL),
(4, 'Ayşe Dur', NULL, '05553332244', NULL, 'Çanakkale/Merkez', NULL, NULL, NULL, 0, '2026-07-17 09:11:36', NULL, NULL),
(5, 'Fatih Bal', NULL, '0541 843 11 15', NULL, 'Çanakkale/Merkez', NULL, NULL, NULL, 0, '2026-07-22 08:36:09', NULL, NULL),
(6, 'Emine Yılmaz ', NULL, '0541 843 11 14', NULL, 'Çanakkale/Merkez', NULL, NULL, NULL, 0, '2026-07-22 08:42:31', NULL, NULL),
(7, 'Emine Yıldırım', NULL, '05435655341', NULL, 'Çanakkale/Merkez', NULL, NULL, NULL, 0, '2026-07-22 09:26:43', NULL, NULL);

--
-- Tetikleyiciler `adopters`
--
DELIMITER $$
CREATE TRIGGER `trg_adopters_updated_at_bu` BEFORE UPDATE ON `adopters` FOR EACH ROW BEGIN
    IF NEW.`updated_at` <=> OLD.`updated_at` THEN
        SET NEW.`updated_at` = NOW();
    END IF;
END
$$
DELIMITER ;

-- --------------------------------------------------------

--
-- Tablo için tablo yapısı `adoption_applications`
--

CREATE TABLE `adoption_applications` (
  `id` bigint UNSIGNED NOT NULL,
  `animal_id` bigint UNSIGNED NOT NULL,
  `adopter_id` bigint UNSIGNED NOT NULL,
  `application_date` date DEFAULT NULL,
  `status` enum('BEKLIYOR','INCELEMEDE','ONAYLANDI','REDDEDILDI','TESLIM_EDILDI','IPTAL') COLLATE utf8mb3_turkish_ci NOT NULL DEFAULT 'BEKLIYOR',
  `vet_approval_user_id` bigint UNSIGNED DEFAULT NULL,
  `vet_approval_at` datetime DEFAULT NULL,
  `manager_approval_user_id` bigint UNSIGNED DEFAULT NULL,
  `manager_approval_at` datetime DEFAULT NULL,
  `rejection_reason` text COLLATE utf8mb3_turkish_ci,
  `notes` text COLLATE utf8mb3_turkish_ci,
  `created_at` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at` datetime DEFAULT NULL,
  `deleted_at` datetime DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_turkish_ci;

--
-- Tablo döküm verisi `adoption_applications`
--

INSERT INTO `adoption_applications` (`id`, `animal_id`, `adopter_id`, `application_date`, `status`, `vet_approval_user_id`, `vet_approval_at`, `manager_approval_user_id`, `manager_approval_at`, `rejection_reason`, `notes`, `created_at`, `updated_at`, `deleted_at`) VALUES
(3, 1, 4, '2026-07-17', 'ONAYLANDI', NULL, NULL, NULL, NULL, NULL, NULL, '2026-07-17 09:11:36', NULL, NULL),
(4, 1, 5, '2026-07-22', 'ONAYLANDI', NULL, NULL, NULL, NULL, NULL, NULL, '2026-07-22 08:36:09', NULL, NULL),
(5, 1, 6, '2026-07-22', 'ONAYLANDI', NULL, NULL, NULL, NULL, NULL, NULL, '2026-07-22 08:42:31', NULL, NULL),
(6, 11, 7, '2026-07-22', 'ONAYLANDI', NULL, NULL, NULL, NULL, NULL, NULL, '2026-07-22 09:26:43', NULL, NULL);

--
-- Tetikleyiciler `adoption_applications`
--
DELIMITER $$
CREATE TRIGGER `trg_adoption_applications_defaults_bi` BEFORE INSERT ON `adoption_applications` FOR EACH ROW BEGIN
    IF NEW.`application_date` IS NULL THEN
        SET NEW.`application_date` = CURDATE();
    END IF;
END
$$
DELIMITER ;
DELIMITER $$
CREATE TRIGGER `trg_adoption_applications_updated_at_bu` BEFORE UPDATE ON `adoption_applications` FOR EACH ROW BEGIN
    IF NEW.`updated_at` <=> OLD.`updated_at` THEN
        SET NEW.`updated_at` = NOW();
    END IF;
END
$$
DELIMITER ;

-- --------------------------------------------------------

--
-- Tablo için tablo yapısı `adoption_deliveries`
--

CREATE TABLE `adoption_deliveries` (
  `id` bigint UNSIGNED NOT NULL,
  `adoption_application_id` bigint UNSIGNED NOT NULL,
  `delivery_date` date DEFAULT NULL,
  `delivered_by_user_id` bigint UNSIGNED DEFAULT NULL,
  `contract_file_path` varchar(1024) COLLATE utf8mb3_turkish_ci DEFAULT NULL,
  `passport_no` varchar(191) COLLATE utf8mb3_turkish_ci DEFAULT NULL,
  `notes` text COLLATE utf8mb3_turkish_ci,
  `created_at` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at` datetime DEFAULT NULL,
  `deleted_at` datetime DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_turkish_ci;

--
-- Tetikleyiciler `adoption_deliveries`
--
DELIMITER $$
CREATE TRIGGER `trg_adoption_deliveries_defaults_bi` BEFORE INSERT ON `adoption_deliveries` FOR EACH ROW BEGIN
    IF NEW.`delivery_date` IS NULL THEN
        SET NEW.`delivery_date` = CURDATE();
    END IF;
END
$$
DELIMITER ;
DELIMITER $$
CREATE TRIGGER `trg_adoption_delivery_after_insert` AFTER INSERT ON `adoption_deliveries` FOR EACH ROW BEGIN
    UPDATE `adoption_applications`
    SET `status` = 'TESLIM_EDILDI',
        `updated_at` = NOW()
    WHERE `id` = NEW.`adoption_application_id`;

    UPDATE `animals`
    SET `main_status` = 'SAHIPLENDIRILDI',
        `adoption_status` = 'SAHIPLENDIRILDI',
        `current_kennel_id` = NULL,
        `updated_at` = NOW()
    WHERE `id` = (
        SELECT `animal_id`
        FROM `adoption_applications`
        WHERE `id` = NEW.`adoption_application_id`
    );

    UPDATE `kennel_assignments`
    SET `removed_at` = NOW()
    WHERE `animal_id` = (
        SELECT `animal_id`
        FROM `adoption_applications`
        WHERE `id` = NEW.`adoption_application_id`
    )
      AND `removed_at` IS NULL;
END
$$
DELIMITER ;

-- --------------------------------------------------------

--
-- Tablo için tablo yapısı `adoption_followups`
--

CREATE TABLE `adoption_followups` (
  `id` bigint UNSIGNED NOT NULL,
  `adoption_application_id` bigint UNSIGNED NOT NULL,
  `planned_date` date NOT NULL,
  `actual_date` date DEFAULT NULL,
  `followup_type` enum('TELEFON','ZIYARET','BELGE','DIGER') COLLATE utf8mb3_turkish_ci NOT NULL DEFAULT 'TELEFON',
  `result` enum('PLANLANDI','UYGUN','SORUNLU','ULASILAMADI','HAYVAN_GERI_ALINDI','TAKIP_DEVAM') COLLATE utf8mb3_turkish_ci NOT NULL DEFAULT 'PLANLANDI',
  `notes` text COLLATE utf8mb3_turkish_ci,
  `created_by_user_id` bigint UNSIGNED DEFAULT NULL,
  `created_at` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at` datetime DEFAULT NULL,
  `deleted_at` datetime DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_turkish_ci;

-- --------------------------------------------------------

--
-- Tablo için tablo yapısı `ajanda_notlari`
--

CREATE TABLE `ajanda_notlari` (
  `id` bigint UNSIGNED NOT NULL,
  `baslik` varchar(191) CHARACTER SET utf8mb3 COLLATE utf8mb3_turkish_ci NOT NULL,
  `detay` text CHARACTER SET utf8mb3 COLLATE utf8mb3_turkish_ci,
  `etkinlik_tarihi` date NOT NULL,
  `durum` enum('BEKLIYOR','YAPILDI','IPTAL') CHARACTER SET utf8mb3 COLLATE utf8mb3_turkish_ci NOT NULL DEFAULT 'BEKLIYOR',
  `created_at` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_turkish_ci;

--
-- Tablo döküm verisi `ajanda_notlari`
--

INSERT INTO `ajanda_notlari` (`id`, `baslik`, `detay`, `etkinlik_tarihi`, `durum`, `created_at`) VALUES
(1, 'Test Etkinliği', 'Kontrol paneli test notudur.', '2026-07-22', 'BEKLIYOR', '2026-07-22 06:52:19'),
(2, 'deneme', 'Takvimden eklendi', '2026-07-22', 'YAPILDI', '2026-07-22 07:00:00'),
(4, 'SUNUM KONTROL', 'Takvimden eklendi', '2026-07-23', 'BEKLIYOR', '2026-07-23 09:10:49');

-- --------------------------------------------------------

--
-- Tablo için tablo yapısı `animals`
--

CREATE TABLE `animals` (
  `id` bigint UNSIGNED NOT NULL,
  `local_code` varchar(191) COLLATE utf8mb3_turkish_ci NOT NULL,
  `ministry_animal_id` varchar(191) COLLATE utf8mb3_turkish_ci DEFAULT NULL,
  `microchip_no` varchar(191) COLLATE utf8mb3_turkish_ci DEFAULT NULL,
  `ear_tag` varchar(191) COLLATE utf8mb3_turkish_ci DEFAULT NULL,
  `species_id` bigint UNSIGNED NOT NULL,
  `breed_id` bigint UNSIGNED DEFAULT NULL,
  `name` varchar(191) COLLATE utf8mb3_turkish_ci DEFAULT NULL,
  `sex` enum('ERKEK','DISI','BILINMIYOR') COLLATE utf8mb3_turkish_ci NOT NULL DEFAULT 'BILINMIYOR',
  `birth_date` date DEFAULT NULL,
  `estimated_age_text` varchar(255) COLLATE utf8mb3_turkish_ci DEFAULT NULL,
  `color` varchar(255) COLLATE utf8mb3_turkish_ci DEFAULT NULL,
  `weight_kg` decimal(10,2) DEFAULT NULL,
  `distinctive_marks` text COLLATE utf8mb3_turkish_ci,
  `main_status` varchar(50) COLLATE utf8mb3_turkish_ci DEFAULT NULL,
  `health_status` enum('BILINMIYOR','SAGLIKLI','HAFIF_YARALI','AGIR_YARALI','TEDAVI_ALTINDA','KRONIK_HASTA','BULASICI_SUPHE','KARANTINA_GEREKLI','SAHIPLENDIRMEYE_UYGUN_DEGIL','SAHIPLENDIRMEYE_UYGUN') COLLATE utf8mb3_turkish_ci NOT NULL DEFAULT 'BILINMIYOR',
  `sterilization_status` enum('BILINMIYOR','KISIRLASTIRILMADI','PLANLANDI','YAPILDI','UYGUN_DEGIL','ERTELENDI') COLLATE utf8mb3_turkish_ci NOT NULL DEFAULT 'BILINMIYOR',
  `adoption_status` enum('UYGUN_DEGIL','DEGERLENDIRMEDE','UYGUN','BASVURU_VAR','SAHIPLENDIRILDI','GERI_ALINDI') COLLATE utf8mb3_turkish_ci NOT NULL DEFAULT 'UYGUN_DEGIL',
  `risk_level` enum('NORMAL','DIKKAT','OZEL_TAKIP','TEHLIKELI') COLLATE utf8mb3_turkish_ci NOT NULL DEFAULT 'NORMAL',
  `current_kennel_id` bigint UNSIGNED DEFAULT NULL,
  `intake_date` date DEFAULT NULL,
  `ministry_sync_status` enum('GONDERILMEYECEK','GONDERIM_BEKLIYOR','GONDERILIYOR','GONDERILDI','HATA_ALDI','CAKISMA_VAR','MANUEL_KONTROL_GEREKLI') COLLATE utf8mb3_turkish_ci NOT NULL DEFAULT 'GONDERIM_BEKLIYOR',
  `notes` text COLLATE utf8mb3_turkish_ci,
  `created_at` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at` datetime DEFAULT NULL,
  `deleted_at` datetime DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_turkish_ci;

--
-- Tablo döküm verisi `animals`
--

INSERT INTO `animals` (`id`, `local_code`, `ministry_animal_id`, `microchip_no`, `ear_tag`, `species_id`, `breed_id`, `name`, `sex`, `birth_date`, `estimated_age_text`, `color`, `weight_kg`, `distinctive_marks`, `main_status`, `health_status`, `sterilization_status`, `adoption_status`, `risk_level`, `current_kennel_id`, `intake_date`, `ministry_sync_status`, `notes`, `created_at`, `updated_at`, `deleted_at`) VALUES
(1, 'HB-2026-000001', '1', '007', NULL, 1, 9, NULL, 'ERKEK', NULL, 'd', 'd', 12.00, '1', 'SAHIPLENDIRILDI', 'BILINMIYOR', 'KISIRLASTIRILMADI', 'SAHIPLENDIRILDI', 'DIKKAT', 6, '2026-07-08', 'GONDERIM_BEKLIYOR', 'dd', '2026-07-08 11:25:19', '2026-07-22 11:42:31', NULL),
(2, 'HB-2026-000002', '11', NULL, NULL, 1, 2, 'İsimsiz', 'ERKEK', '2025-01-01', '1', 'beyaz', 12.00, NULL, 'VEFAT', 'HAFIF_YARALI', 'KISIRLASTIRILMADI', 'UYGUN_DEGIL', 'OZEL_TAKIP', 6, '2026-07-08', 'GONDERILMEYECEK', 'd', '2026-07-08 11:29:43', '2026-07-16 14:49:51', NULL),
(3, 'HB-20260712-142433', NULL, NULL, NULL, 1, NULL, 'Bıdık', 'BILINMIYOR', NULL, NULL, NULL, NULL, NULL, 'BARINAKTA', 'BILINMIYOR', 'BILINMIYOR', 'UYGUN_DEGIL', 'NORMAL', 1, '2026-07-12', 'GONDERIM_BEKLIYOR', NULL, '2026-07-12 11:24:33', '2026-07-17 14:55:09', NULL),
(4, 'HB-2026-1448', NULL, '123456789122334', 'TR-456789', 1, NULL, 'Pasta', 'DISI', NULL, NULL, NULL, NULL, NULL, 'KARANTINADA', 'SAGLIKLI', 'BILINMIYOR', 'UYGUN_DEGIL', 'NORMAL', 2, '2026-07-17', 'GONDERIM_BEKLIYOR', NULL, '2026-07-17 09:40:39', '2026-07-22 10:37:42', NULL),
(5, 'HB-2026-6564', NULL, '234567890121324', 'TR-456787', 1, 1, 'poli', 'DISI', NULL, '1 yaş', NULL, 13.00, NULL, 'VEFAT', 'SAGLIKLI', 'BILINMIYOR', 'UYGUN_DEGIL', 'NORMAL', 8, '2026-07-17', 'GONDERIM_BEKLIYOR', NULL, '2026-07-17 09:48:40', '2026-07-21 15:39:43', NULL),
(6, 'HB-2026-7301', NULL, '123456789122336', 'TR-456785', 1, 1, 'Karabaş', 'ERKEK', NULL, '3 yaş', NULL, 11.00, NULL, 'VEFAT', 'SAGLIKLI', 'BILINMIYOR', 'UYGUN_DEGIL', 'NORMAL', NULL, '2026-07-20', 'GONDERIM_BEKLIYOR', NULL, '2026-07-20 07:16:28', '2026-07-21 15:40:17', NULL),
(7, 'HB-2026-4507', NULL, '123456789122338', 'TR-456786', 1, NULL, 'Pati', 'ERKEK', NULL, NULL, NULL, NULL, NULL, 'BARINAKTA', 'SAGLIKLI', 'BILINMIYOR', 'UYGUN_DEGIL', 'NORMAL', 5, '2026-07-21', 'GONDERIM_BEKLIYOR', NULL, '2026-07-21 07:28:22', '2026-07-22 10:37:59', NULL),
(8, 'HB-2026-9376', NULL, '234567890121326', 'TR-456782', 1, NULL, 'kimyon', 'ERKEK', NULL, NULL, NULL, NULL, NULL, 'BARINAKTA', 'HAFIF_YARALI', 'BILINMIYOR', 'UYGUN_DEGIL', 'NORMAL', 10, '2026-07-13', 'GONDERIM_BEKLIYOR', NULL, '2026-07-21 07:40:20', '2026-07-22 12:30:05', NULL),
(11, 'HB-2026-5277', NULL, '123456789122339', 'TR-678912', 1, 1, 'ponpon', 'ERKEK', NULL, '6 ay', NULL, 10.00, NULL, 'SAHIPLENDIRILDI', 'BILINMIYOR', 'BILINMIYOR', 'SAHIPLENDIRILDI', 'NORMAL', NULL, '2026-07-22', 'GONDERIM_BEKLIYOR', NULL, '2026-07-22 08:13:47', '2026-07-22 12:26:43', NULL),
(12, 'HB-2026-2583', NULL, '123456789122333', 'TR-456780', 1, NULL, 'minnak', 'DISI', NULL, NULL, NULL, NULL, NULL, 'KARANTINADA', 'BILINMIYOR', 'BILINMIYOR', 'UYGUN_DEGIL', 'NORMAL', 6, '2026-07-22', 'GONDERIM_BEKLIYOR', NULL, '2026-07-22 08:17:08', '2026-07-22 11:17:55', NULL),
(15, 'HB-2026-8946', NULL, '234567890121325', 'TR-456788', 1, 17, 'kara', 'ERKEK', NULL, '1 yaş', NULL, 10.00, NULL, 'BARINAKTA', 'SAGLIKLI', 'BILINMIYOR', 'UYGUN_DEGIL', 'NORMAL', NULL, '2026-07-23', 'GONDERIM_BEKLIYOR', NULL, '2026-07-23 09:00:39', NULL, NULL),
(16, 'HB-2026-3073', NULL, '234567890124527', 'TR-456788', 1, 18, 'mini', 'DISI', NULL, '7 aylık', NULL, 4.00, NULL, 'KARANTINADA', 'SAGLIKLI', 'BILINMIYOR', 'UYGUN_DEGIL', 'NORMAL', 6, '2026-07-23', 'GONDERIM_BEKLIYOR', NULL, '2026-07-23 09:08:50', '2026-07-23 12:09:25', NULL),
(17, 'HB-2026-8029', NULL, NULL, NULL, 1, NULL, NULL, 'ERKEK', NULL, NULL, NULL, NULL, NULL, 'BARINAKTA', 'BILINMIYOR', 'BILINMIYOR', 'UYGUN_DEGIL', 'NORMAL', NULL, '2026-07-23', 'GONDERIM_BEKLIYOR', NULL, '2026-07-23 10:39:43', NULL, NULL),
(18, 'HB-2026-4206', NULL, '123456789122344', 'TR-456799', 1, 19, 'kurt kız', 'DISI', NULL, '2 yaşında', NULL, 16.00, NULL, 'BARINAKTA', 'SAGLIKLI', 'BILINMIYOR', 'UYGUN_DEGIL', 'NORMAL', 3, '2026-07-23', 'GONDERIM_BEKLIYOR', NULL, '2026-07-23 10:43:48', '2026-07-23 15:56:58', NULL),
(19, 'HB-2026-6212', NULL, '123456789122332', 'TR-456789', 1, 20, 'Bıdık2', 'ERKEK', NULL, NULL, NULL, NULL, NULL, 'BARINAKTA', 'BILINMIYOR', 'BILINMIYOR', 'UYGUN_DEGIL', 'NORMAL', NULL, '2026-07-23', 'GONDERIM_BEKLIYOR', NULL, '2026-07-23 12:59:30', NULL, NULL);

--
-- Tetikleyiciler `animals`
--
DELIMITER $$
CREATE TRIGGER `trg_animals_defaults_bi` BEFORE INSERT ON `animals` FOR EACH ROW BEGIN
    IF NEW.`intake_date` IS NULL THEN
        SET NEW.`intake_date` = CURDATE();
    END IF;
END
$$
DELIMITER ;
DELIMITER $$
CREATE TRIGGER `trg_animals_kennel_assignment_cleanup` AFTER UPDATE ON `animals` FOR EACH ROW BEGIN
    DECLARE v_keep_assignment_id BIGINT UNSIGNED DEFAULT NULL;

    IF NOT (NEW.`current_kennel_id` <=> OLD.`current_kennel_id`) THEN
        IF NEW.`current_kennel_id` IS NULL THEN
            UPDATE `kennel_assignments`
            SET `removed_at` = NOW()
            WHERE `animal_id` = NEW.`id`
              AND `removed_at` IS NULL;
        ELSE
            SELECT MAX(`id`)
              INTO v_keep_assignment_id
            FROM `kennel_assignments`
            WHERE `animal_id` = NEW.`id`
              AND `kennel_id` = NEW.`current_kennel_id`
              AND `removed_at` IS NULL;

            UPDATE `kennel_assignments`
            SET `removed_at` = NOW()
            WHERE `animal_id` = NEW.`id`
              AND `removed_at` IS NULL
              AND (v_keep_assignment_id IS NULL OR `id` <> v_keep_assignment_id);
        END IF;
    END IF;
END
$$
DELIMITER ;
DELIMITER $$
CREATE TRIGGER `trg_animals_updated_at_bu` BEFORE UPDATE ON `animals` FOR EACH ROW BEGIN
    IF NEW.`updated_at` <=> OLD.`updated_at` THEN
        SET NEW.`updated_at` = NOW();
    END IF;
END
$$
DELIMITER ;

-- --------------------------------------------------------

--
-- Tablo için tablo yapısı `animal_documents`
--

CREATE TABLE `animal_documents` (
  `id` bigint UNSIGNED NOT NULL,
  `animal_id` bigint UNSIGNED NOT NULL,
  `document_type` varchar(100) COLLATE utf8mb3_turkish_ci NOT NULL,
  `file_path` varchar(1024) COLLATE utf8mb3_turkish_ci NOT NULL,
  `description` text COLLATE utf8mb3_turkish_ci,
  `uploaded_by_user_id` bigint UNSIGNED DEFAULT NULL,
  `uploaded_at` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `deleted_at` datetime DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_turkish_ci;

-- --------------------------------------------------------

--
-- Tablo için tablo yapısı `animal_intakes`
--

CREATE TABLE `animal_intakes` (
  `id` bigint UNSIGNED NOT NULL,
  `animal_id` bigint UNSIGNED NOT NULL,
  `intake_type` enum('SOKAKTAN_ALINDI','VATANDAS_TESLIM','SAHA_EKIBI_GETIRDI','KURUM_TRANSFER','KOLLUK_TESLIM','SAHIPLI_TERK','DOGUM','DIGER') COLLATE utf8mb3_turkish_ci NOT NULL,
  `intake_datetime` datetime DEFAULT NULL,
  `brought_by_type` varchar(100) COLLATE utf8mb3_turkish_ci DEFAULT NULL,
  `brought_by_name` varchar(191) COLLATE utf8mb3_turkish_ci DEFAULT NULL,
  `brought_by_phone` varchar(50) COLLATE utf8mb3_turkish_ci DEFAULT NULL,
  `source_location_text` text COLLATE utf8mb3_turkish_ci,
  `latitude` decimal(10,7) DEFAULT NULL,
  `longitude` decimal(10,7) DEFAULT NULL,
  `complaint_id` bigint UNSIGNED DEFAULT NULL,
  `notes` text COLLATE utf8mb3_turkish_ci,
  `created_by_user_id` bigint UNSIGNED DEFAULT NULL,
  `created_at` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_turkish_ci;

--
-- Tetikleyiciler `animal_intakes`
--
DELIMITER $$
CREATE TRIGGER `trg_animal_intakes_defaults_bi` BEFORE INSERT ON `animal_intakes` FOR EACH ROW BEGIN
    IF NEW.`intake_datetime` IS NULL THEN
        SET NEW.`intake_datetime` = NOW();
    END IF;
END
$$
DELIMITER ;

-- --------------------------------------------------------

--
-- Tablo için tablo yapısı `animal_photos`
--

CREATE TABLE `animal_photos` (
  `id` bigint UNSIGNED NOT NULL,
  `animal_id` bigint UNSIGNED NOT NULL,
  `file_path` varchar(1024) COLLATE utf8mb3_turkish_ci NOT NULL,
  `is_primary` tinyint UNSIGNED NOT NULL DEFAULT '0',
  `caption` varchar(500) COLLATE utf8mb3_turkish_ci DEFAULT NULL,
  `uploaded_by_user_id` bigint UNSIGNED DEFAULT NULL,
  `uploaded_at` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `deleted_at` datetime DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_turkish_ci;

-- --------------------------------------------------------

--
-- Tablo için tablo yapısı `app_settings`
--

CREATE TABLE `app_settings` (
  `id` bigint UNSIGNED NOT NULL,
  `setting_key` varchar(191) COLLATE utf8mb3_turkish_ci NOT NULL,
  `setting_value` text COLLATE utf8mb3_turkish_ci,
  `description` text COLLATE utf8mb3_turkish_ci,
  `created_at` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at` datetime DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_turkish_ci;

--
-- Tablo döküm verisi `app_settings`
--

INSERT INTO `app_settings` (`id`, `setting_key`, `setting_value`, `description`, `created_at`, `updated_at`) VALUES
(1, 'APP_NAME', 'Ottimo Barınak Yönetim Sistemi', 'Uygulama adı', '2026-07-07 04:41:45', NULL),
(2, 'APP_VERSION', '1.0.0', 'Veritabanı sürümü', '2026-07-07 04:41:45', NULL),
(3, 'LOCAL_CODE_PREFIX', 'HB', 'Hayvan yerel kod ön eki', '2026-07-07 04:41:45', NULL),
(4, 'MINISTRY_API_ENABLED', 'false', 'Bakanlık API entegrasyonu aktif mi', '2026-07-07 04:41:45', NULL),
(5, 'MINISTRY_API_MODE', 'disabled', 'disabled/mock/live', '2026-07-07 04:41:45', NULL),
(6, 'UPLOAD_ROOT', 'wwwroot/uploads', 'Dosya yükleme ana klasörü', '2026-07-07 04:41:45', NULL),
(7, 'DEFAULT_CITY', '', 'Varsayılan şehir', '2026-07-07 04:41:45', NULL),
(8, 'DEFAULT_DISTRICT', '', 'Varsayılan ilçe', '2026-07-07 04:41:45', NULL);

-- --------------------------------------------------------

--
-- Tablo için tablo yapısı `asi_tanimlari`
--

CREATE TABLE `asi_tanimlari` (
  `id` bigint UNSIGNED NOT NULL,
  `hayvan_turu` varchar(100) COLLATE utf8mb3_turkish_ci NOT NULL,
  `asi_kategorisi` varchar(100) COLLATE utf8mb3_turkish_ci NOT NULL,
  `asi_adi` varchar(191) COLLATE utf8mb3_turkish_ci NOT NULL,
  `halk_adi` varchar(191) COLLATE utf8mb3_turkish_ci DEFAULT NULL,
  `korudugu_hastaliklar` text COLLATE utf8mb3_turkish_ci,
  `tekrar_periyodu` varchar(255) COLLATE utf8mb3_turkish_ci DEFAULT NULL,
  `aciklama` text COLLATE utf8mb3_turkish_ci
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_turkish_ci;

--
-- Tablo döküm verisi `asi_tanimlari`
--

INSERT INTO `asi_tanimlari` (`id`, `hayvan_turu`, `asi_kategorisi`, `asi_adi`, `halk_adi`, `korudugu_hastaliklar`, `tekrar_periyodu`, `aciklama`) VALUES
(1, 'KÖPEK', 'CORE', 'Rabies (Kuduz)', 'Kuduz Aşısı', 'Rabies Virus', 'Yılda 1 Kez (Yasal Zorunluluk)', 'Bakanlık tarafından yapılması ve PETVET sistemine işlenmesi kanunen zorunlu olan en kritik aşıdır. Zoonozdur (insana geçer).'),
(2, 'KÖPEK', 'CORE', 'Canine Distemper (D)', 'Gençlik Aşısı', 'Canine Distemper Virus (CDV)', 'Yavrulukta 2-3 Doz, Sonra 3 Yılda 1', 'Sinir ve solunum sistemini vuran, ölüm oranı çok yüksek virüse karşı hayati önem taşır.'),
(3, 'KÖPEK', 'CORE', 'Canine Parvovirus (P)', 'Kanlı İshal Aşısı', 'Canine Parvovirus-2 (CPV-2)', 'Yavrulukta 2-3 Doz, Sonra 3 Yılda 1', 'Özellikle yavru köpeklerde çok hızlı yayılan ve ölümcül olan kanlı ishal hastalığından korur. Barınakların korkulu rüyasıdır.'),
(4, 'KÖPEK', 'CORE', 'Canine Adenovirus (H/A)', 'Bulaşıcı Karaciğer Hastalığı Aşısı', 'Canine Adenovirus Type 1 & 2 (CAV-1, CAV-2)', 'Yavrulukta 2-3 Doz, Sonra 3 Yılda 1', 'Karaciğer yetmezliği (Hepatit) ve bulaşıcı solunum yolu enfeksiyonlarına karşı koruma sağlar.'),
(5, 'KÖPEK', 'NON-CORE', 'Leptospirosis (L4 / L2)', 'Leptospira Aşısı', 'Leptospira interrogans (4 ana serovar)', 'Yılda 1 Kez', 'Durgun sulardan ve fare idrarından bulaşan, insanlara da geçebilen (zoonoz) ölümcül böbrek/karaciğer hastalığı aşısıdır.'),
(6, 'KÖPEK', 'NON-CORE', 'Bordetella bronchiseptica (Bb)', 'Kennel Cough / Barınak Öksürüğü Aşısı', 'Bordetella bronchiseptica bakterisi', 'Yılda 1 veya 6 Ayda 1', 'Köpeklerin toplu yaşadığı barınak ve pansiyonlarda çok hızlı yayılan solunum yolu salgınlarını önlemek için şiddetle tavsiye edilir.'),
(7, 'KÖPEK', 'NON-CORE', 'Canine Parainfluenza (Pi)', 'Köpek Gribi Aşısı', 'Canine Parainfluenza Virus (CPiV)', 'Yılda 1 Kez', 'Yine toplu yaşam alanlarında kuru, şiddetli öksürük salgınlarına neden olan grip virüsünden korur (Genelde Bordetella ile kombinedir).'),
(8, 'KÖPEK', 'NON-CORE', 'Borrelia burgdorferi (Lyme)', 'Kene / Lyme Aşısı', 'Borrelia burgdorferi bakterisi', 'Yılda 1 Kez', 'Keneler yoluyla bulaşan ve eklemlerde ciddi hasar bırakan Lyme hastalığına karşı kırsal bölgelerdeki barınaklar için koruyucudur.'),
(9, 'KÖPEK', 'NON-CORE', 'Canine Coronavirus (CCV)', 'Köpek Koronası Aşısı', 'Canine Coronavirus', 'Yavrulukta 2 Doz', 'Genç köpeklerde hafif ishallere yol açar. WSAVA tarafından rutin yapılması önerilmese de Türkiye kliniklerinde sıkça uygulanır.'),
(10, 'KEDİ', 'CORE', 'Rabies (Kuduz)', 'Kuduz Aşısı', 'Rabies Virus', 'Yılda 1 Kez (Yasal Zorunluluk)', 'Yasal olarak kediler için de yapılması zorunludur. Dışarı erişimi olan tüm kedilere uygulanmalıdır.'),
(11, 'KEDİ', 'CORE', 'Feline Panleukopenia (FPV)', 'Kedi Gençlik / Kanlı İshal Aşısı', 'Feline Parvovirus', 'Yavrulukta 2-3 Doz, Sonra 3 Yılda 1', 'Kedi popülasyonunu anında kırıp geçirebilecek güçte, aşırı bulaşıcı ve ölümcül kan hücresi yıkım hastalığından korur.'),
(12, 'KEDİ', 'CORE', 'Feline Herpesvirus-1 (FHV-1)', 'Kedi Nezlesi / Herpes Aşısı', 'Feline Herpesvirus-1', 'Yavrulukta 2-3 Doz, Sonra Yılda 1', 'Gözlerde körlüğe, ağır solunum yolu enfeksiyonlarına ve kalıcı hırıltılara yol açan virüse karşı koruyucudur.'),
(13, 'KEDİ', 'CORE', 'Feline Calicivirus (FCV)', 'Kedi Flu / Ağız Yarası Aşısı', 'Feline Calicivirus', 'Yavrulukta 2-3 Doz, Sonra Yılda 1', 'Ağız içinde çok ağrılı yaralar (ülser) yapan, eklem ağrılarına yol açan solunum yolu virüsünden korur.'),
(14, 'KEDİ', 'NON-CORE', 'Feline Leukemia Virus (FeLV)', 'Kedi Lösemi (Kanser) Aşısı', 'Feline Leukemia Virus', 'Yavrulukta 2 Doz, Sonra Yılda 1', 'Kediler arasında tükürük ve temasla yayılan, bağışıklığı çökertip kansere yol açan virüsten korur. Özellikle sokak kedileri için kritiktir.'),
(15, 'KEDİ', 'NON-CORE', 'Chlamydia felis', 'Kedi Klamidya Aşısı', 'Chlamydia felis bakterisi', 'Yılda 1 Kez', 'Gözlerde şiddetli akıntı, şişlik (konjonktivit) ve solunum sıkıntılarına yol açan bakteriyel enfeksiyonu önler.'),
(16, 'TAVŞAN', 'CORE', 'Myxomatosis', 'Miksoma Aşısı', 'Myxoma Virus', 'Yılda 1 Kez', 'Sivrisineklerle yayılan, tavşanların göz ve kulak çevresinde şişliklerle ölümüne yol açan hastalığa karşı tek silahtır.'),
(17, 'TAVŞAN', 'CORE', 'Rabbit Haemorrhagic Disease (RHD-1 & 2)', 'Tavşan Vebası Aşısı', 'Rabbit Lagovirus', 'Yılda 1 Kez', 'Tavşanlarda ani iç kanamalara ve ölüme yol açan son derece ölümcül virüse karşı koruma sağlar.'),
(18, 'KUŞ', 'CORE', 'Newcastle Disease (ND)', 'Yalancı Veba Aşısı', 'Newcastle Disease Virus', 'Yılda 1 Kez (Kombine damla/enjeksiyon)', 'Kuşlarda ve kümes hayvanlarında felçlere ve ani kitle ölümlerine yol açan en tehlikeli viral hastalıktır.'),
(19, 'KUŞ', 'CORE', 'Avian Pox', 'Kuş Çiçek Aşısı', 'Poxviridae', 'Yılda 1 Kez', 'Kuşların gaga, göz çevresi ve ayaklarında siğil benzeri yaralarla kendini gösteren virüsten korur.'),
(20, 'ÇİFTLİK', 'CORE', 'Tetanus Toxoid', 'Tetanoz Aşısı', 'Clostridium tetani toksini', 'Yılda 1 Kez', 'Özellikle at, eşek, keçi ve koyun gibi tırnaklı hayvanların yaralanma sonrası tetanoz olup felç geçirmesini önler.'),
(21, 'ÇYFTLİK', 'CORE', 'Foot and Mouth Disease (FMD)', 'Şap Aşısı', 'FMD Virus (Aftovirüs)', '6 Ayda 1 Kez (Devlet Kontrolünde)', 'Bakanlık tarafından büyükbaş ve küçükbaş hayvanlar için yılda iki kez zorunlu olarak yapılan, tırnak ve ağız yarası salgın aşısıdır.'),
(22, 'KÖPEK', 'CORE', 'Rabies (Kuduz)', 'Kuduz Aşısı', 'Rabies Virus', 'Yılda 1 Kez (Yasal Zorunluluk)', 'Bakanlık tarafından yapılması ve PETVET sistemine işlenmesi kanunen zorunlu olan en kritik aşıdır. Zoonozdur (insana geçer).'),
(23, 'KÖPEK', 'CORE', 'Canine Distemper (D)', 'Gençlik Aşısı', 'Canine Distemper Virus (CDV)', 'Yavrulukta 2-3 Doz, Sonra 3 Yılda 1', 'Sinir ve solunum sistemini vuran, ölüm oranı çok yüksek virüse karşı hayati önem taşır.'),
(24, 'KÖPEK', 'CORE', 'Canine Parvovirus (P)', 'Kanlı İshal Aşısı', 'Canine Parvovirus-2 (CPV-2)', 'Yavrulukta 2-3 Doz, Sonra 3 Yılda 1', 'Özellikle yavru köpeklerde çok hızlı yayılan ve ölümcül olan kanlı ishal hastalığından korur. Barınakların korkulu rüyasıdır.'),
(25, 'KÖPEK', 'CORE', 'Canine Adenovirus (H/A)', 'Bulaşıcı Karaciğer Hastalığı Aşısı', 'Canine Adenovirus Type 1 & 2 (CAV-1, CAV-2)', 'Yavrulukta 2-3 Doz, Sonra 3 Yılda 1', 'Karaciğer yetmezliği (Hepatit) ve bulaşıcı solunum yolu enfeksiyonlarına karşı koruma sağlar.'),
(26, 'KÖPEK', 'NON-CORE', 'Leptospirosis (L4 / L2)', 'Leptospira Aşısı', 'Leptospira interrogans (4 ana serovar)', 'Yılda 1 Kez', 'Durgun sulardan ve fare idrarından bulaşan, insanlara da geçebilen (zoonoz) ölümcül böbrek/karaciğer hastalığı aşısıdır.'),
(27, 'KÖPEK', 'NON-CORE', 'Bordetella bronchiseptica (Bb)', 'Kennel Cough / Barınak Öksürüğü Aşısı', 'Bordetella bronchiseptica bakterisi', 'Yılda 1 veya 6 Ayda 1', 'Köpeklerin toplu yaşadığı barınak ve pansiyonlarda çok hızlı yayılan solunum yolu salgınlarını önlemek için şiddetle tavsiye edilir.'),
(28, 'KÖPEK', 'NON-CORE', 'Canine Parainfluenza (Pi)', 'Köpek Gribi Aşısı', 'Canine Parainfluenza Virus (CPiV)', 'Yılda 1 Kez', 'Yine toplu yaşam alanlarında kuru, şiddetli öksürük salgınlarına neden olan grip virüsünden korur (Genelde Bordetella ile kombinedir).'),
(29, 'KÖPEK', 'NON-CORE', 'Borrelia burgdorferi (Lyme)', 'Kene / Lyme Aşısı', 'Borrelia burgdorferi bakterisi', 'Yılda 1 Kez', 'Keneler yoluyla bulaşan ve eklemlerde ciddi hasar bırakan Lyme hastalığına karşı kırsal bölgelerdeki barınaklar için koruyucudur.'),
(30, 'KÖPEK', 'NON-CORE', 'Canine Coronavirus (CCV)', 'Köpek Koronası Aşısı', 'Canine Coronavirus', 'Yavrulukta 2 Doz', 'Genç köpeklerde hafif ishallere yol açar. WSAVA tarafından rutin yapılması önerilmese de Türkiye kliniklerinde sıkça uygulanır.'),
(31, 'KEDİ', 'CORE', 'Rabies (Kuduz)', 'Kuduz Aşısı', 'Rabies Virus', 'Yılda 1 Kez (Yasal Zorunluluk)', 'Yasal olarak kediler için de yapılması zorunludur. Dışarı erişimi olan tüm kedilere uygulanmalıdır.'),
(32, 'KEDİ', 'CORE', 'Feline Panleukopenia (FPV)', 'Kedi Gençlik / Kanlı İshal Aşısı', 'Feline Parvovirus', 'Yavrulukta 2-3 Doz, Sonra 3 Yılda 1', 'Kedi popülasyonunu anında kırıp geçirebilecek güçte, aşırı bulaşıcı ve ölümcül kan hücresi yıkım hastalığından korur.'),
(33, 'KEDİ', 'CORE', 'Feline Herpesvirus-1 (FHV-1)', 'Kedi Nezlesi / Herpes Aşısı', 'Feline Herpesvirus-1', 'Yavrulukta 2-3 Doz, Sonra Yılda 1', 'Gözlerde körlüğe, ağır solunum yolu enfeksiyonlarına ve kalıcı hırıltılara yol açan virüse karşı koruyucudur.'),
(34, 'KEDİ', 'CORE', 'Feline Calicivirus (FCV)', 'Kedi Flu / Ağız Yarası Aşısı', 'Feline Calicivirus', 'Yavrulukta 2-3 Doz, Sonra Yılda 1', 'Ağız içinde çok ağrılı yaralar (ülser) yapan, eklem ağrılarına yol açan solunum yolu virüsünden korur.'),
(35, 'KEDİ', 'NON-CORE', 'Feline Leukemia Virus (FeLV)', 'Kedi Lösemi (Kanser) Aşısı', 'Feline Leukemia Virus', 'Yavrulukta 2 Doz, Sonra Yılda 1', 'Kediler arasında tükürük ve temasla yayılan, bağışıklığı çökertip kansere yol açan virüsten korur. Özellikle sokak kedileri için kritiktir.'),
(36, 'KEDİ', 'NON-CORE', 'Chlamydia felis', 'Kedi Klamidya Aşısı', 'Chlamydia felis bakterisi', 'Yılda 1 Kez', 'Gözlerde şiddetli akıntı, şişlik (konjonktivit) ve solunum sıkıntılarına yol açan bakteriyel enfeksiyonu önler.'),
(37, 'TAVŞAN', 'CORE', 'Myxomatosis', 'Miksoma Aşısı', 'Myxoma Virus', 'Yılda 1 Kez', 'Sivrisineklerle yayılan, tavşanların göz ve kulak çevresinde şişliklerle ölümüne yol açan hastalığa karşı tek silahtır.'),
(38, 'TAVŞAN', 'CORE', 'Rabbit Haemorrhagic Disease (RHD-1 & 2)', 'Tavşan Vebası Aşısı', 'Rabbit Lagovirus', 'Yılda 1 Kez', 'Tavşanlarda ani iç kanamalara ve ölüme yol açan son derece ölümcül virüse karşı koruma sağlar.'),
(39, 'KUŞ', 'CORE', 'Newcastle Disease (ND)', 'Yalancı Veba Aşısı', 'Newcastle Disease Virus', 'Yılda 1 Kez (Kombine damla/enjeksiyon)', 'Kuşlarda ve kümes hayvanlarında felçlere ve ani kitle ölümlerine yol açan en tehlikeli viral hastalıktır.'),
(40, 'KUŞ', 'CORE', 'Avian Pox', 'Kuş Çiçek Aşısı', 'Poxviridae', 'Yılda 1 Kez', 'Kuşların gaga, göz çevresi ve ayaklarında siğil benzeri yaralarla kendini gösteren virüsten korur.'),
(41, 'ÇİFTLİK', 'CORE', 'Tetanus Toxoid', 'Tetanoz Aşısı', 'Clostridium tetani toksini', 'Yılda 1 Kez', 'Özellikle at, eşek, keçi ve koyun gibi tırnaklı hayvanların yaralanma sonrası tetanoz olup felç geçirmesini önler.'),
(42, 'ÇYFTLİK', 'CORE', 'Foot and Mouth Disease (FMD)', 'Şap Aşısı', 'FMD Virus (Aftovirüs)', '6 Ayda 1 Kez (Devlet Kontrolünde)', 'Bakanlık tarafından büyükbaş ve küçükbaş hayvanlar için yılda iki kez zorunlu olarak yapılan, tırnak ve ağız yarası salgın aşısıdır.');

-- --------------------------------------------------------

--
-- Tablo için tablo yapısı `audit_logs`
--

CREATE TABLE `audit_logs` (
  `id` bigint UNSIGNED NOT NULL,
  `user_id` bigint UNSIGNED DEFAULT NULL,
  `action` varchar(100) COLLATE utf8mb3_turkish_ci NOT NULL,
  `entity_name` varchar(191) COLLATE utf8mb3_turkish_ci NOT NULL,
  `entity_id` bigint UNSIGNED DEFAULT NULL,
  `old_value` longtext COLLATE utf8mb3_turkish_ci,
  `new_value` longtext COLLATE utf8mb3_turkish_ci,
  `ip_address` varchar(45) COLLATE utf8mb3_turkish_ci DEFAULT NULL,
  `created_at` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_turkish_ci;

-- --------------------------------------------------------

--
-- Tablo için tablo yapısı `breeds`
--

CREATE TABLE `breeds` (
  `id` bigint UNSIGNED NOT NULL,
  `species_id` bigint UNSIGNED NOT NULL,
  `name` varchar(191) COLLATE utf8mb3_turkish_ci NOT NULL,
  `is_active` tinyint UNSIGNED NOT NULL DEFAULT '1',
  `created_at` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at` datetime DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_turkish_ci;

--
-- Tablo döküm verisi `breeds`
--

INSERT INTO `breeds` (`id`, `species_id`, `name`, `is_active`, `created_at`, `updated_at`) VALUES
(1, 5, 'Bilinmiyor', 1, '2026-07-07 04:41:45', NULL),
(2, 2, 'Bilinmiyor', 1, '2026-07-07 04:41:45', NULL),
(3, 3, 'Bilinmiyor', 1, '2026-07-07 04:41:45', NULL),
(4, 1, 'Bilinmiyor', 1, '2026-07-07 04:41:45', NULL),
(5, 4, 'Bilinmiyor', 1, '2026-07-07 04:41:45', NULL),
(6, 2, 'Melez', 1, '2026-07-07 04:41:45', NULL),
(7, 1, 'Melez', 1, '2026-07-07 04:41:45', NULL),
(8, 1, 'Kangal', 1, '2026-07-07 04:41:45', NULL),
(9, 1, 'Golden Retriever', 1, '2026-07-07 04:41:45', NULL),
(10, 2, 'Tekir', 1, '2026-07-07 04:41:45', NULL),
(11, 2, 'Van Kedisi', 1, '2026-07-07 04:41:45', NULL),
(12, 2, 'Siyam', 1, '2026-07-13 11:33:38', NULL),
(13, 1, 'Sivas Kangalı', 1, '2026-07-21 12:36:31', NULL),
(14, 1, 'sokak köpeği', 1, '2026-07-22 08:23:35', NULL),
(15, 1, 'sivas kırması', 1, '2026-07-23 08:53:38', NULL),
(17, 1, 'süslü kız', 1, '2026-07-23 09:00:39', NULL),
(18, 1, 'mini köpüş', 1, '2026-07-23 09:08:49', NULL),
(19, 1, 'Chow Chow (Çin Aslanı)', 1, '2026-07-23 10:43:48', NULL),
(20, 1, 'Chihuahua (Şivava)', 1, '2026-07-23 12:59:30', NULL);

-- --------------------------------------------------------

--
-- Tablo için tablo yapısı `complaints`
--

CREATE TABLE `complaints` (
  `id` bigint UNSIGNED NOT NULL,
  `complaint_no` varchar(191) COLLATE utf8mb3_turkish_ci NOT NULL,
  `complainant_name` varchar(191) COLLATE utf8mb3_turkish_ci DEFAULT NULL,
  `complainant_phone` varchar(50) COLLATE utf8mb3_turkish_ci DEFAULT NULL,
  `complaint_type` enum('YARALI_HAYVAN','SALDIRGAN_HAYVAN','GUCTEN_DUSMUS_HAYVAN','TRAFIK_KAZASI','YENI_DOGAN_YAVRU','SAHIPSIZ_KOPEK_GRUBU','SAHIPSIZ_KEDI','TERK_EDILMIS_SAHIPLI_HAYVAN','DIGER') COLLATE utf8mb3_turkish_ci NOT NULL,
  `description` text COLLATE utf8mb3_turkish_ci,
  `location_text` text COLLATE utf8mb3_turkish_ci,
  `latitude` decimal(10,7) DEFAULT NULL,
  `longitude` decimal(10,7) DEFAULT NULL,
  `status` enum('YENI','EKIBE_ATANDI','SAHADA','TAMAMLANDI','IPTAL') COLLATE utf8mb3_turkish_ci NOT NULL DEFAULT 'YENI',
  `assigned_team_user_id` bigint UNSIGNED DEFAULT NULL,
  `created_at` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at` datetime DEFAULT NULL,
  `deleted_at` datetime DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_turkish_ci;

--
-- Tablo döküm verisi `complaints`
--

INSERT INTO `complaints` (`id`, `complaint_no`, `complainant_name`, `complainant_phone`, `complaint_type`, `description`, `location_text`, `latitude`, `longitude`, `status`, `assigned_team_user_id`, `created_at`, `updated_at`, `deleted_at`) VALUES
(1, 'IHB-2026-000001', 'Ramazan Uyanık', '543339924', 'YARALI_HAYVAN', 'hayvan yaralı', 'Adatepe Köyü', 1.0000000, 1.0000000, 'TAMAMLANDI', 1, '2026-07-08 11:36:06', '2026-07-20 14:23:54', NULL),
(2, 'IHB-2026-000002', 'Ali Veli', '05554443322', 'YARALI_HAYVAN', 'sokakta bulundu köy meydanındadır. tedavi gerekmekte', 'Çanakkale Saraycık köyü', NULL, NULL, 'EKIBE_ATANDI', NULL, '2026-07-20 11:02:29', '2026-07-23 11:27:39', NULL),
(3, 'IHB-2026-000003', 'Ahmet Yılmaz', '5443332211', 'SAHIPSIZ_KOPEK_GRUBU', NULL, 'Çanakkale ÇOMÜ Kampüs', NULL, NULL, 'TAMAMLANDI', NULL, '2026-07-20 11:43:15', '2026-07-21 10:10:56', NULL),
(4, 'IHB-2026-000004', 'Ayşe Dur', '05554443326', 'YARALI_HAYVAN', NULL, 'avm önü', NULL, NULL, 'TAMAMLANDI', NULL, '2026-07-22 08:10:52', '2026-07-22 11:24:06', NULL),
(5, 'IHB-2026-000005', 'Fatma Dursun', '05425564812', 'SALDIRGAN_HAYVAN', NULL, 'Esenler Mahallesi Çanakkale', NULL, NULL, 'SAHADA', NULL, '2026-07-22 08:16:10', '2026-07-23 11:28:11', NULL);

-- --------------------------------------------------------

--
-- Tablo için tablo yapısı `complaint_photos`
--

CREATE TABLE `complaint_photos` (
  `id` bigint UNSIGNED NOT NULL,
  `complaint_id` bigint UNSIGNED NOT NULL,
  `file_path` varchar(1024) COLLATE utf8mb3_turkish_ci NOT NULL,
  `caption` varchar(500) COLLATE utf8mb3_turkish_ci DEFAULT NULL,
  `uploaded_by_user_id` bigint UNSIGNED DEFAULT NULL,
  `uploaded_at` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `deleted_at` datetime DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_turkish_ci;

-- --------------------------------------------------------

--
-- Tablo için tablo yapısı `donations`
--

CREATE TABLE `donations` (
  `id` bigint UNSIGNED NOT NULL,
  `donor_name` varchar(191) COLLATE utf8mb3_turkish_ci NOT NULL,
  `donor_phone` varchar(50) COLLATE utf8mb3_turkish_ci DEFAULT NULL,
  `donation_type` enum('PARA','MAMA','ILAC','MALZEME','DIGER') COLLATE utf8mb3_turkish_ci NOT NULL,
  `amount` decimal(14,2) DEFAULT NULL,
  `description` text COLLATE utf8mb3_turkish_ci,
  `donation_date` date DEFAULT NULL,
  `received_by_user_id` bigint UNSIGNED DEFAULT NULL,
  `created_at` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at` datetime DEFAULT NULL,
  `deleted_at` datetime DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_turkish_ci;

--
-- Tetikleyiciler `donations`
--
DELIMITER $$
CREATE TRIGGER `trg_donations_defaults_bi` BEFORE INSERT ON `donations` FOR EACH ROW BEGIN
    IF NEW.`donation_date` IS NULL THEN
        SET NEW.`donation_date` = CURDATE();
    END IF;
END
$$
DELIMITER ;

-- --------------------------------------------------------

--
-- Tablo için tablo yapısı `external_id_mappings`
--

CREATE TABLE `external_id_mappings` (
  `id` bigint UNSIGNED NOT NULL,
  `external_system_id` bigint UNSIGNED NOT NULL,
  `local_entity_name` varchar(100) COLLATE utf8mb3_turkish_ci NOT NULL,
  `local_entity_id` bigint UNSIGNED NOT NULL,
  `external_id` varchar(100) COLLATE utf8mb3_turkish_ci NOT NULL,
  `last_synced_at` datetime DEFAULT NULL,
  `created_at` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at` datetime DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_turkish_ci;

-- --------------------------------------------------------

--
-- Tablo için tablo yapısı `external_systems`
--

CREATE TABLE `external_systems` (
  `id` bigint UNSIGNED NOT NULL,
  `system_code` varchar(191) COLLATE utf8mb3_turkish_ci NOT NULL,
  `name` varchar(191) COLLATE utf8mb3_turkish_ci NOT NULL,
  `base_url` varchar(1024) COLLATE utf8mb3_turkish_ci DEFAULT NULL,
  `is_active` tinyint UNSIGNED NOT NULL DEFAULT '0',
  `notes` text COLLATE utf8mb3_turkish_ci,
  `created_at` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at` datetime DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_turkish_ci;

--
-- Tablo döküm verisi `external_systems`
--

INSERT INTO `external_systems` (`id`, `system_code`, `name`, `base_url`, `is_active`, `notes`, `created_at`, `updated_at`) VALUES
(1, 'HAYBIS', 'Bakanlık Hayvan Bilgi Sistemi', NULL, 0, 'Gerçek API bilgisi geldiğinde aktif edilecek.', '2026-07-07 04:41:45', NULL),
(2, 'MOCK_MINISTRY', 'Test Bakanlık API Simülasyonu', NULL, 0, 'Geliştirme ve test için mock entegrasyon.', '2026-07-07 04:41:45', NULL);

-- --------------------------------------------------------

--
-- Tablo için tablo yapısı `field_operations`
--

CREATE TABLE `field_operations` (
  `id` bigint UNSIGNED NOT NULL,
  `complaint_id` bigint UNSIGNED DEFAULT NULL,
  `operation_date` datetime DEFAULT NULL,
  `team_user_id` bigint UNSIGNED DEFAULT NULL,
  `result` enum('HAYVAN_ALINDI','BULUNAMADI','YERINDE_MUDAHALE','SAHIBI_TESPIT','BASKA_KURUMA_YONLENDIRILDI','IPTAL') COLLATE utf8mb3_turkish_ci NOT NULL,
  `animal_id` bigint UNSIGNED DEFAULT NULL,
  `notes` text COLLATE utf8mb3_turkish_ci,
  `photo_path` varchar(1024) COLLATE utf8mb3_turkish_ci DEFAULT NULL,
  `created_at` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at` datetime DEFAULT NULL,
  `deleted_at` datetime DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_turkish_ci;

--
-- Tablo döküm verisi `field_operations`
--

INSERT INTO `field_operations` (`id`, `complaint_id`, `operation_date`, `team_user_id`, `result`, `animal_id`, `notes`, `photo_path`, `created_at`, `updated_at`, `deleted_at`) VALUES
(1, 2, '2026-07-20 14:04:19', NULL, 'BULUNAMADI', NULL, NULL, NULL, '2026-07-20 11:04:19', NULL, NULL),
(2, 2, '2026-07-20 14:05:42', NULL, 'BULUNAMADI', NULL, NULL, NULL, '2026-07-20 11:05:42', NULL, NULL),
(3, 2, '2026-07-20 14:06:34', NULL, 'HAYVAN_ALINDI', NULL, NULL, NULL, '2026-07-20 11:06:34', NULL, NULL),
(4, 1, '2026-07-20 14:16:03', NULL, 'HAYVAN_ALINDI', NULL, NULL, NULL, '2026-07-20 11:16:03', NULL, NULL),
(5, 2, '2026-07-20 14:16:27', NULL, 'BULUNAMADI', NULL, NULL, NULL, '2026-07-20 11:16:27', NULL, NULL),
(6, 2, '2026-07-20 14:16:52', NULL, 'HAYVAN_ALINDI', NULL, NULL, NULL, '2026-07-20 11:16:52', NULL, NULL),
(7, 2, '2026-07-20 14:20:18', NULL, 'HAYVAN_ALINDI', NULL, NULL, NULL, '2026-07-20 11:20:18', NULL, NULL),
(8, 2, '2026-07-20 14:20:25', NULL, 'BULUNAMADI', NULL, NULL, NULL, '2026-07-20 11:20:25', NULL, NULL),
(9, 1, '2026-07-20 14:20:47', NULL, 'BASKA_KURUMA_YONLENDIRILDI', NULL, NULL, NULL, '2026-07-20 11:20:47', NULL, NULL),
(10, 2, '2026-07-20 14:23:33', NULL, 'BULUNAMADI', NULL, NULL, NULL, '2026-07-20 11:23:33', NULL, NULL),
(11, 3, '2026-07-21 10:10:56', NULL, 'HAYVAN_ALINDI', NULL, NULL, NULL, '2026-07-21 07:10:56', NULL, NULL),
(12, 5, '2026-07-23 11:21:26', NULL, 'HAYVAN_ALINDI', NULL, NULL, NULL, '2026-07-23 08:21:26', NULL, NULL),
(13, 2, '2026-07-23 11:23:12', NULL, 'HAYVAN_ALINDI', NULL, NULL, NULL, '2026-07-23 08:23:12', NULL, NULL),
(14, 2, '2026-07-23 11:27:39', NULL, 'YERINDE_MUDAHALE', NULL, NULL, NULL, '2026-07-23 08:27:39', NULL, NULL),
(15, 5, '2026-07-23 11:28:11', NULL, 'BULUNAMADI', NULL, NULL, NULL, '2026-07-23 08:28:11', NULL, NULL);

--
-- Tetikleyiciler `field_operations`
--
DELIMITER $$
CREATE TRIGGER `trg_field_operations_defaults_bi` BEFORE INSERT ON `field_operations` FOR EACH ROW BEGIN
    IF NEW.`operation_date` IS NULL THEN
        SET NEW.`operation_date` = NOW();
    END IF;
END
$$
DELIMITER ;

-- --------------------------------------------------------

--
-- Tablo için tablo yapısı `hastalik_tanimlari`
--

CREATE TABLE `hastalik_tanimlari` (
  `id` bigint UNSIGNED NOT NULL,
  `hayvan_turu` varchar(100) COLLATE utf8mb3_turkish_ci NOT NULL,
  `kategori` varchar(100) COLLATE utf8mb3_turkish_ci NOT NULL,
  `hastalik_adi` varchar(191) COLLATE utf8mb3_turkish_ci NOT NULL,
  `halk_adi` varchar(191) COLLATE utf8mb3_turkish_ci DEFAULT NULL,
  `bulasici_mi` tinyint UNSIGNED DEFAULT '0',
  `zoonoz_mu` tinyint UNSIGNED DEFAULT '0',
  `aciklama` text COLLATE utf8mb3_turkish_ci
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_turkish_ci;

--
-- Tablo döküm verisi `hastalik_tanimlari`
--

INSERT INTO `hastalik_tanimlari` (`id`, `hayvan_turu`, `kategori`, `hastalik_adi`, `halk_adi`, `bulasici_mi`, `zoonoz_mu`, `aciklama`) VALUES
(1, 'KÖPEK', 'VİRAL', 'Canine Distemper', 'Köpek Gençlik Hastalığı', 1, 0, 'Solunum, sindirim ve sinir sistemini etkileyen, ölüm oranı çok yüksek viral hastalık. Acil karantina gerekir.'),
(2, 'KÖPEK', 'VİRAL', 'Canine Parvovirus', 'Kanlı İshal', 1, 0, 'Özellikle yavrularda şiddetli kusma ve kanlı ishal ile seyreden, son derece bulaşıcı ve ölümcül virüs. Çok sıkı dezenfeksiyon ve tecrit gerektirir.'),
(3, 'KÖPEK', 'VİRAL', 'Rabies', 'Kuduz', 1, 1, 'Merkezi sinir sistemini vuran, tedavisi olmayan, zoonoz viral salgın. Isırma vakalarında yasal karantina (10 gün) zorunludur.'),
(4, 'KÖPEK', 'VİRAL', 'Canine Infectious Hepatitis (CAV-1)', 'Bulaşıcı Karaciğer Hastalığı', 1, 0, 'Karaciğer, böbrekler ve damar yataklarında hasar bırakan, dışkı ve idrarla çok hızlı yayılan akut viral enfeksiyon.'),
(5, 'KÖPEK', 'VİRAL', 'Canine Coronavirus (CCV)', 'Köpek Koronası', 1, 0, 'Hafif ve orta şiddette ishallere yol açan, parvovirüs ile birleştiğinde ölümcül olabilen sindirim sistemi virüsü.'),
(6, 'KÖPEK', 'BAKTERİYEL', 'Leptospirosis', 'Leptospira / Sarılık', 1, 1, 'Durgun sular ve fare idrarıyla bulaşan, karaciğer ve böbrek yetmezliği yapan zoonoz bakteriyel hastalık.'),
(7, 'KÖPEK', 'BAKTERİYEL', 'Bordetella bronchiseptica', 'Kennel Cough / Barınak Öksürüğü', 1, 0, 'Toplu yaşam alanlarında hava yoluyla çok hızlı yayılan, kuru ve şiddetli öksürük salgınına yol açan üst solunum yolu enfeksiyonu.'),
(8, 'KÖPEK', 'BAKTERİYEL', 'Lyme Disease (Borreliosis)', 'Lyme Hastalığı', 0, 1, 'Keneler yoluyla bulaşan, eklemlerde şişlik, topallık ve böbrek hasarı yapan zoonoz bakteriyel hastalık.'),
(9, 'KÖPEK', 'BAKTERİYEL', 'Ehrlichiosis', 'Kene Ateşi / Erlihya', 0, 0, 'Kahverengi köpek kenesiyle bulaşan, alyuvar yıkımı, ateş ve burun kanamasıyla seyreden sistemik enfeksiyon.'),
(10, 'KÖPEK', 'PARAZİTER', 'Sarcoptic Mange', 'Sarkoptik Uyuz / Uyuz', 1, 1, 'Sarcoptes scabiei akarlarının neden olduğu, aşırı kaşıntı, tüy dökülmesi ve deride kabuklanma yapan, insana geçici bulaşan akar hastalığı.'),
(11, 'KÖPEK', 'PARAZİTER', 'Demodectic Mange', 'Demodeks Uyuzu', 0, 0, 'Bağışıklık sistemi zayıfladığında derideki doğal akarların aşırı çoğalmasıyla oluşan, bulaşıcı olmayan lokal veya genel tüy dökülmesi.'),
(12, 'KÖPEK', 'PARAZİTER', 'Dirofilaria immitis', 'Kalp Kurdu', 0, 0, 'Sivrisinekler aracılığıyla bulaşan, kalbe yerleşerek solunum ve dolaşım yetmezliğine yol açan ciddi paraziter enfeksiyon.'),
(13, 'KÖPEK', 'MANTAR', 'Microsporum canis (Dermatophytosis)', 'Ringworm / Mantar', 1, 1, 'Deride dairesel döküntü ve kırık tüylerle kendini gösteren, temasla insana ve diğer hayvanlara çok kolay bulaşan mantar enfeksiyonu.'),
(14, 'KEDİ', 'VİRAL', 'Feline Panleukopenia (FPV)', 'Kedi Gençlik Hastalığı / Kanlı İshal', 1, 0, 'Kedi popülasyonlarında aniden yayılan, akyuvar sayısını sıfırlayan, ölüm oranı %90\'a ulaşabilen aşırı bulaşıcı virüs. Sıkı tecrit şarttır.'),
(15, 'KEDİ', 'VİRAL', 'Feline Leukemia Virus (FeLV)', 'Kedi Lösemisi / Kanser', 1, 0, 'Tükürük ve yakın temasla bulaşan, bağışıklık sistemini çökerterek kansere ve kansızlığa yol açan kronik virüs.'),
(16, 'KEDİ', 'VİRAL', 'Feline Immunodeficiency Virus (FIV)', 'Kedi AIDS\'i', 1, 0, 'Genelde derin ısırma yaralarıyla bulaşan, bağışıklık sistemini kalıcı olarak baskılayan, tedavisi olmayan viral enfeksiyon.'),
(17, 'KEDİ', 'VİRAL', 'Feline Infectious Peritonitis (FIP)', 'FIP Hastalığı', 1, 0, 'Mutasyona uğramış koronavirüsün neden olduğu; ıslak (karında sıvı birikmesi) veya kuru formda seyreden, bağışıklık kaynaklı ağır tablo.'),
(18, 'KEDİ', 'VİRAL', 'Feline Herpesvirus-1 (FHV-1)', 'Kedi Nezlesi / Herpes', 1, 0, 'Gözlerde şiddetli akıntı, kornea ülseri, körlük ve hırıltılı solunuma yol açan, kedilerde ömür boyu kalan kronik virüs.'),
(19, 'KEDİ', 'VİRAL', 'Feline Calicivirus (FCV)', 'Kalisivirüs / Ağız Yarası', 1, 0, 'Ağız içinde, dilde ve diş etlerinde çok ağrılı yaralara (ülser), yüksek ateşe ve eklem ağrılarına yol açan bulaşıcı solunum yolu virüsü.'),
(20, 'KEDİ', 'BAKTERİYEL', 'Chlamydia felis', 'Kedi Klamidyası', 1, 1, 'Gözlerde tek veya çift taraflı şiddetli şişlik, kızarıklık ve akıntıyla seyreden, nadiren insana geçebilen bakteriyel enfeksiyon.'),
(21, 'KEDİ', 'PARAZİTER', 'Toxoplasmosis', 'Toksoplazma', 1, 1, 'Kedilerin dışkısıyla yayılan, özellikle hamile kadınlarda düşüğe yol açabilen yiyecek hijyeni kaynaklı zoonoz parazit.'),
(22, 'KEDİ', 'PARAZİTER', 'Otodectes cynotis', 'Kulak Uyuzu', 1, 0, 'Kulak kanalında siyah, kahve telvesi benzeri pisliğe ve şiddetli kulak kaşıntısına yol açan, kediler arasında çok hızlı yayılan dış parazit.'),
(23, 'KEDİ', 'KLİNİK', 'Feline Lower Urinary Tract Disease (FLUTD)', 'Kedi İdrar Yolu Tıkanıklığı', 0, 0, 'Özellikle erkek kedilerde kristal birikmesi sonucu idrar yapamama, kum dökme ve idrar kesesi yırtılması riski oluşturan acil klinik durum.'),
(24, 'KUŞ', 'VİRAL', 'Newcastle Disease (ND)', 'Yalancı Veba', 1, 1, 'Kuşlarda boyun dönmesi, felç, yeşil ishal ve toplu ölümlere yol açan yasal bildirimi zorunlu çok tehlikeli virüs. İnsanda hafif konjonktivit yapabilir.'),
(25, 'KUŞ', 'VİRAL', 'Psittacine Beak and Feather Disease (PBFD)', 'Kuş Tüy ve Gaga Hastalığı', 1, 0, 'Papağangillerde tüy dökülmesi, gaga kırılmaları ve bağışıklık çöküşüyle seyreden, tedavisi olmayan bulaşıcı virüs.'),
(26, 'KUŞ', 'BAKTERİYEL', 'Chlamydia psittaci', 'Papağan Humması / Psitakoz', 1, 1, 'Kuşlarda ishal ve solunum sıkıntısı yapan, insanlara solunum yoluyla geçip ağır zatürreye yol açabilen çok kritik zoonoz bakteri.'),
(27, 'TAVŞAN', 'VİRAL', 'Myxomatosis', 'Miksoma Hastalığı', 1, 0, 'Sivrisineklerle yayılan; göz, kulak ve genital bölgede tümör benzeri şişliklerle tavşanları hızla öldüren viral salgın.'),
(28, 'TAVŞAN', 'VİRAL', 'Rabbit Haemorrhagic Disease (RHD)', 'Tavşan Vebası', 1, 0, 'Tavşanlarda ani iç kanamalara, burundan kan gelmesine ve dakikalar içinde ölüme neden olan aşırı bulaşıcı viral afet.'),
(29, 'TAVŞAN', 'BAKTERİYEL', 'Pasteurellosis (Snuffles)', 'Tavşan Nezlesi', 1, 0, 'Tavşanlarda burun ve göz akıntısı, hapşırma ve akciğer apseleriyle seyreden, stres anında ölümcülleşen bakteriyel enfeksiyon.'),
(30, 'ÇİFTLİK', 'VİRAL', 'Foot and Mouth Disease (FMD)', 'Şap Hastalığı', 1, 0, 'Çift tırnaklı hayvanların ağız, dil ve tırnak aralarında yaralara yol açan, et ve süt verimini bitiren yasal takipli aşırı bulaşıcı salgın.'),
(31, 'ÇİFTLİK', 'BAKTERİYEL', 'Anthrax', 'Şarbon / Kara Çıban', 1, 1, 'Topraktaki sporlar yoluyla bulaşan, hayvanların doğal deliklerinden siyah kan gelerek ani ölmesine yol açan, insana geçen çok tehlikeli zoonoz salgın.'),
(32, 'ÇİFTLİK', 'BAKTERİYEL', 'Clostridium tetani', 'Tetanoz', 0, 1, 'Açık yaralara paslı çivi veya toprak bulaşmasıyla giren, kas kasılmaları, çene kilitlenmesi ve solunum felciyle öldüren toksik bakteri.'),
(33, 'ÇİFTLİK', 'BAKTERİYEL', 'Mycobacterium bovis', 'Sığır Tüberkülozu / İnce Hastalık', 1, 1, 'Akciğerlerde kronik lezyonlar yapan, süt ve solunum yoluyla insanlara da geçip tüberküloz yapan tehlikeli zoonoz bakteri.'),
(34, 'ÇİFTLİK', 'BAKTERİYEL', 'Brucellosis', 'Brucella / Yavru Atma', 1, 1, 'Süt, peynir ve atık yavru zarlarıyla insanlara geçip dalgalı ateşe yol açan, hayvanlarda ise kısırlık ve yavru atmaya neden olan zoonoz enfeksiyon.');

-- --------------------------------------------------------

--
-- Tablo için tablo yapısı `health_examinations`
--

CREATE TABLE `health_examinations` (
  `id` bigint UNSIGNED NOT NULL,
  `animal_id` bigint UNSIGNED NOT NULL,
  `examination_date` datetime DEFAULT NULL,
  `veterinarian_user_id` bigint UNSIGNED DEFAULT NULL,
  `weight_kg` decimal(10,2) DEFAULT NULL,
  `temperature` decimal(10,2) DEFAULT NULL,
  `general_condition` text COLLATE utf8mb3_turkish_ci,
  `diagnosis` text COLLATE utf8mb3_turkish_ci,
  `notes` text COLLATE utf8mb3_turkish_ci,
  `next_control_date` date DEFAULT NULL,
  `created_at` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at` datetime DEFAULT NULL,
  `deleted_at` datetime DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_turkish_ci;

--
-- Tablo döküm verisi `health_examinations`
--

INSERT INTO `health_examinations` (`id`, `animal_id`, `examination_date`, `veterinarian_user_id`, `weight_kg`, `temperature`, `general_condition`, `diagnosis`, `notes`, `next_control_date`, `created_at`, `updated_at`, `deleted_at`) VALUES
(1, 3, '2026-07-14 11:20:00', 1, NULL, NULL, 'aasdxsx', 'czxczxc', NULL, '2026-07-15', '2026-07-14 08:21:01', '2026-07-14 11:30:10', NULL),
(2, 6, '2026-07-20 10:16:00', 1, 11.00, 37.00, 'barınağa ilk geliş muayenesi yapılmıştır. sağlıklıdır. tedbir amaçlı 3 gün gözlemlenecektir.', 'sağlıklı', NULL, '2026-07-22', '2026-07-20 07:18:02', NULL, NULL);

--
-- Tetikleyiciler `health_examinations`
--
DELIMITER $$
CREATE TRIGGER `trg_health_examinations_defaults_bi` BEFORE INSERT ON `health_examinations` FOR EACH ROW BEGIN
    IF NEW.`examination_date` IS NULL THEN
        SET NEW.`examination_date` = NOW();
    END IF;
END
$$
DELIMITER ;
DELIMITER $$
CREATE TRIGGER `trg_health_examinations_updated_at_bu` BEFORE UPDATE ON `health_examinations` FOR EACH ROW BEGIN
    IF NEW.`updated_at` <=> OLD.`updated_at` THEN
        SET NEW.`updated_at` = NOW();
    END IF;
END
$$
DELIMITER ;

-- --------------------------------------------------------

--
-- Tablo için tablo yapısı `integration_conflicts`
--

CREATE TABLE `integration_conflicts` (
  `id` bigint UNSIGNED NOT NULL,
  `entity_name` varchar(191) COLLATE utf8mb3_turkish_ci NOT NULL,
  `entity_id` bigint UNSIGNED NOT NULL,
  `external_id` varchar(100) COLLATE utf8mb3_turkish_ci DEFAULT NULL,
  `conflict_type` varchar(100) COLLATE utf8mb3_turkish_ci NOT NULL,
  `local_value_json` longtext COLLATE utf8mb3_turkish_ci,
  `external_value_json` longtext COLLATE utf8mb3_turkish_ci,
  `status` enum('ACIK','COZULDU','YOK_SAYILDI') COLLATE utf8mb3_turkish_ci NOT NULL DEFAULT 'ACIK',
  `resolved_by_user_id` bigint UNSIGNED DEFAULT NULL,
  `resolved_at` datetime DEFAULT NULL,
  `created_at` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_turkish_ci;

-- --------------------------------------------------------

--
-- Tablo için tablo yapısı `inventory_items`
--

CREATE TABLE `inventory_items` (
  `id` bigint UNSIGNED NOT NULL,
  `name` varchar(191) COLLATE utf8mb3_turkish_ci NOT NULL,
  `item_type` enum('MAMA','ILAC','SARF','EKIPMAN','DIGER') COLLATE utf8mb3_turkish_ci NOT NULL,
  `unit` varchar(100) COLLATE utf8mb3_turkish_ci NOT NULL DEFAULT 'ADET',
  `minimum_stock` decimal(14,3) NOT NULL DEFAULT '0.000',
  `current_stock` decimal(14,3) NOT NULL DEFAULT '0.000',
  `is_active` tinyint UNSIGNED NOT NULL DEFAULT '1',
  `created_at` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at` datetime DEFAULT NULL,
  `deleted_at` datetime DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_turkish_ci;

--
-- Tablo döküm verisi `inventory_items`
--

INSERT INTO `inventory_items` (`id`, `name`, `item_type`, `unit`, `minimum_stock`, `current_stock`, `is_active`, `created_at`, `updated_at`, `deleted_at`) VALUES
(1, 'Köpek Maması', 'MAMA', 'KG', 50.000, 0.000, 1, '2026-07-07 04:41:45', NULL, NULL),
(2, 'Kedi Maması', 'MAMA', 'KG', 30.000, 0.000, 1, '2026-07-07 04:41:45', NULL, NULL),
(3, 'Kuduz Aşısı', 'ILAC', 'ADET', 10.000, 0.000, 1, '2026-07-07 04:41:45', NULL, NULL),
(4, 'Eldiven', 'SARF', 'KUTU', 5.000, 4.000, 1, '2026-07-07 04:41:45', NULL, NULL),
(5, 'Dezenfektan', 'SARF', 'LITRE', 10.000, 0.000, 1, '2026-07-07 04:41:45', NULL, NULL);

-- --------------------------------------------------------

--
-- Tablo için tablo yapısı `inventory_movements`
--

CREATE TABLE `inventory_movements` (
  `id` bigint UNSIGNED NOT NULL,
  `item_id` bigint UNSIGNED NOT NULL,
  `movement_type` enum('GIRIS','CIKIS','DUZELTME') COLLATE utf8mb3_turkish_ci NOT NULL,
  `quantity` decimal(14,3) NOT NULL,
  `movement_date` datetime DEFAULT NULL,
  `reason` text COLLATE utf8mb3_turkish_ci,
  `related_animal_id` bigint UNSIGNED DEFAULT NULL,
  `created_by_user_id` bigint UNSIGNED DEFAULT NULL,
  `notes` text COLLATE utf8mb3_turkish_ci,
  `created_at` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_turkish_ci;

--
-- Tetikleyiciler `inventory_movements`
--
DELIMITER $$
CREATE TRIGGER `trg_inventory_movements_after_insert` AFTER INSERT ON `inventory_movements` FOR EACH ROW BEGIN
    UPDATE `inventory_items`
    SET `current_stock` =
        CASE
            WHEN NEW.`movement_type` = 'GIRIS' THEN `current_stock` + NEW.`quantity`
            WHEN NEW.`movement_type` = 'CIKIS' THEN
                CASE
                    WHEN `current_stock` - NEW.`quantity` < 0 THEN 0
                    ELSE `current_stock` - NEW.`quantity`
                END
            WHEN NEW.`movement_type` = 'DUZELTME' THEN NEW.`quantity`
            ELSE `current_stock`
        END,
        `updated_at` = NOW()
    WHERE `id` = NEW.`item_id`;
END
$$
DELIMITER ;
DELIMITER $$
CREATE TRIGGER `trg_inventory_movements_defaults_bi` BEFORE INSERT ON `inventory_movements` FOR EACH ROW BEGIN
    IF NEW.`movement_date` IS NULL THEN
        SET NEW.`movement_date` = NOW();
    END IF;
END
$$
DELIMITER ;

-- --------------------------------------------------------

--
-- Tablo için tablo yapısı `irklar`
--

CREATE TABLE `irklar` (
  `id` bigint UNSIGNED NOT NULL,
  `tur` varchar(100) COLLATE utf8mb3_turkish_ci NOT NULL,
  `irk_adi` varchar(191) COLLATE utf8mb3_turkish_ci NOT NULL,
  `boyut_kategorisi` varchar(100) COLLATE utf8mb3_turkish_ci DEFAULT NULL,
  `koken_ulke` varchar(100) COLLATE utf8mb3_turkish_ci DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_turkish_ci;

--
-- Tablo döküm verisi `irklar`
--

INSERT INTO `irklar` (`id`, `tur`, `irk_adi`, `boyut_kategorisi`, `koken_ulke`) VALUES
(1, 'KÖPEK', 'Sivas Kangalı', 'DEV', 'Türkiye'),
(2, 'KÖPEK', 'Akbaş', 'BÜYÜK', 'Türkiye'),
(3, 'KÖPEK', 'Aksaray Malaklısı', 'DEV', 'Türkiye'),
(4, 'KÖPEK', 'Tarsus Çatalburun', 'ORTA', 'Türkiye'),
(5, 'KÖPEK', 'Zerdava', 'ORTA', 'Türkiye'),
(6, 'KÖPEK', 'Kars Çoban Köpeği', 'BÜYÜK', 'Türkiye'),
(7, 'KÖPEK', 'Anadolu Çoban Köpeği', 'BÜYÜK', 'Türkiye'),
(8, 'KÖPEK', 'Karadeniz Çoban Köpeği', 'BÜYÜK', 'Türkiye'),
(9, 'KÖPEK', 'Anadolu Sultan Tazısı', 'BÜYÜK', 'Türkiye'),
(10, 'KÖPEK', 'Melez (Kırma)', 'ORTA', 'Bilinmiyor'),
(11, 'KÖPEK', 'Golden Retriever', 'BÜYÜK', 'İskoçya'),
(12, 'KÖPEK', 'Labrador Retriever', 'BÜYÜK', 'Kanada'),
(13, 'KÖPEK', 'Alman Çoban Köpeği (German Shepherd)', 'BÜYÜK', 'Almanya'),
(14, 'KÖPEK', 'French Bulldog (Fransız Bulldog)', 'KÜÇÜK', 'Fransa'),
(15, 'KÖPEK', 'Pug', 'KÜÇÜK', 'Çin'),
(16, 'KÖPEK', 'Sibirya Kurdu (Siberian Husky)', 'BÜYÜK', 'Sibirya'),
(17, 'KÖPEK', 'Beagle', 'ORTA', 'İngiltere'),
(18, 'KÖPEK', 'Rottweiler', 'BÜYÜK', 'Almanya'),
(19, 'KÖPEK', 'Doberman Pinscher', 'BÜYÜK', 'Almanya'),
(20, 'KÖPEK', 'Boxer', 'BÜYÜK', 'Almanya'),
(21, 'KÖPEK', 'Chihuahua (Şivava)', 'KÜÇÜK', 'Meksika'),
(22, 'KÖPEK', 'Kaniş (Poodle)', 'ORTA', 'Fransa/Almanya'),
(23, 'KÖPEK', 'Toy Poodle', 'KÜÇÜK', 'Fransa'),
(24, 'KÖPEK', 'Yorkshire Terrier', 'KÜÇÜK', 'İngiltere'),
(25, 'KÖPEK', 'Border Collie', 'ORTA', 'İskoçya/İngiltere'),
(26, 'KÖPEK', 'Cavalier King Charles Spaniel', 'KÜÇÜK', 'İngiltere'),
(27, 'KÖPEK', 'Shih Tzu', 'KÜÇÜK', 'Tibet'),
(28, 'KÖPEK', 'Cane Corso', 'BÜYÜK', 'İtalya'),
(29, 'KÖPEK', 'Great Dane (Danua)', 'DEV', 'Almanya'),
(30, 'KÖPEK', 'Pomeranian Boo', 'KÜÇÜK', 'Polonya/Almanya'),
(31, 'KÖPEK', 'Cocker Spaniel', 'ORTA', 'İngiltere'),
(32, 'KÖPEK', 'Jack Russell Terrier', 'KÜÇÜK', 'İngiltere'),
(33, 'KÖPEK', 'Dalmaçyalı (Dalmatian)', 'BÜYÜK', 'Hırvatistan'),
(34, 'KÖPEK', 'Boston Terrier', 'KÜÇÜK', 'ABD'),
(35, 'KÖPEK', 'Saint Bernard', 'DEV', 'İsviçre'),
(36, 'KÖPEK', 'Sibirya Samoyedi', 'BÜYÜK', 'Sibirya'),
(37, 'KÖPEK', 'Alaskan Malamute', 'BÜYÜK', 'Alaska'),
(38, 'KÖPEK', 'Bernese Mountain Dog', 'BÜYÜK', 'İsviçre'),
(39, 'KÖPEK', 'Akita Inu', 'BÜYÜK', 'Japonya'),
(40, 'KÖPEK', 'Shiba Inu', 'ORTA', 'Japonya'),
(41, 'KÖPEK', 'Basset Hound', 'ORTA', 'Fransa'),
(42, 'KÖPEK', 'Chow Chow (Çin Aslanı)', 'BÜYÜK', 'Çin'),
(43, 'KÖPEK', 'Maltese (Malta Teriyeri)', 'KÜÇÜK', 'Akdeniz'),
(44, 'KÖPEK', 'Staffordshire Bull Terrier', 'ORTA', 'İngiltere'),
(45, 'KÖPEK', 'American Pitbull Terrier', 'ORTA', 'ABD'),
(46, 'KÖPEK', 'American Staffordshire Terrier', 'ORTA', 'ABD'),
(47, 'KÖPEK', 'Bullmastiff', 'BÜYÜK', 'İngiltere'),
(48, 'KÖPEK', 'Airedale Terrier', 'BÜYÜK', 'İngiltere'),
(49, 'KÖPEK', 'Pekinli (Pekingese)', 'KÜÇÜK', 'Çin'),
(50, 'KÖPEK', 'English Bulldog (İngiliz Bulldog)', 'ORTA', 'İngiltere'),
(51, 'KÖPEK', 'Dogo Argentino', 'BÜYÜK', 'Arjantin'),
(52, 'KÖPEK', 'Weimaraner', 'BÜYÜK', 'Almanya'),
(53, 'KÖPEK', 'Vizsla (Macar Puanteri)', 'BÜYÜK', 'Macaristan'),
(54, 'KÖPEK', 'Greyhound (İngiliz Tazısı)', 'BÜYÜK', 'İngiltere'),
(55, 'KÖPEK', 'Whippet', 'ORTA', 'İngiltere'),
(56, 'KÖPEK', 'Afghan Hound (Afgan Tazısı)', 'BÜYÜK', 'Afganistan'),
(57, 'KÖPEK', 'Border Terrier', 'KÜÇÜK', 'İskoçya/İngiltere'),
(58, 'KÖPEK', 'Lhasa Apso', 'KÜÇÜK', 'Tibet'),
(59, 'KÖPEK', 'Havanese', 'KÜÇÜK', 'Küba'),
(60, 'KÖPEK', 'Bichon Frise', 'KÜÇÜK', 'Fransa'),
(61, 'KÖPEK', 'Papillon', 'KÜÇÜK', 'Fransa/Belçika'),
(62, 'KÖPEK', 'Tibetan Mastiff (Tibet Mastifi)', 'DEV', 'Tibet'),
(63, 'KÖPEK', 'Irish Setter (İrlanda Seteri)', 'BÜYÜK', 'İrlanda'),
(64, 'KÖPEK', 'Bloodhound', 'BÜYÜK', 'Belçika/Fransa'),
(65, 'KÖPEK', 'Newfoundland', 'DEV', 'Kanada'),
(66, 'KÖPEK', 'Belçika Malinois (Malinois)', 'BÜYÜK', 'Belçika'),
(67, 'KÖPEK', 'Shetland Sheepdog', 'ORTA', 'İskoçya'),
(68, 'KÖPEK', 'Welsh Corgi Pembroke', 'KÜÇÜK', 'Galler'),
(69, 'KÖPEK', 'Mastiff', 'DEV', 'İngiltere'),
(70, 'KÖPEK', 'Shar Pei', 'ORTA', 'Çin'),
(71, 'KÖPEK', 'Basenji', 'ORTA', 'Kongo'),
(72, 'KÖPEK', 'Tibetan Terrier', 'ORTA', 'Tibet'),
(73, 'KEDİ', 'Tekir (Yerli Kedi)', 'ORTA', 'Türkiye'),
(74, 'KEDİ', 'Sarman (Yerli Kedi)', 'ORTA', 'Türkiye'),
(75, 'KEDİ', 'Smokin (Tuxedo)', 'ORTA', 'Bilinmiyor'),
(76, 'KEDİ', 'Van Kedisi', 'ORTA', 'Türkiye'),
(77, 'KEDİ', 'Ankara Kedisi (Turkish Angora)', 'ORTA', 'Türkiye'),
(78, 'KEDİ', 'British Shorthair', 'ORTA', 'İngiltere'),
(79, 'KEDİ', 'Scottish Fold', 'ORTA', 'İskoçya'),
(80, 'KEDİ', 'Persian (İran Kedisi)', 'ORTA', 'İran'),
(81, 'KEDİ', 'Siyam (Siamese)', 'ORTA', 'Tayland'),
(82, 'KEDİ', 'Maine Coon', 'BÜYÜK', 'ABD'),
(83, 'KEDİ', 'Sphynx (Sfenks)', 'ORTA', 'Kanada'),
(84, 'KEDİ', 'Ragdoll', 'BÜYÜK', 'ABD'),
(85, 'KEDİ', 'Russian Blue (Rus Mavisi)', 'ORTA', 'Rusya'),
(86, 'KEDİ', 'Bengal Kedisi', 'ORTA', 'ABD'),
(87, 'KEDİ', 'Abyssinian (Habeş Kedisi)', 'ORTA', 'Etiyopya'),
(88, 'KEDİ', 'Exotic Shorthair', 'ORTA', 'ABD'),
(89, 'KEDİ', 'Bombay Kedisi', 'ORTA', 'ABD'),
(90, 'KEDİ', 'British Longhair', 'ORTA', 'İngiltere'),
(91, 'KEDİ', 'Scottish Straight', 'ORTA', 'İskoçya'),
(92, 'KEDİ', 'Chinchilla', 'ORTA', 'İngiltere'),
(93, 'KEDİ', 'Norveç Orman Kedisi', 'BÜYÜK', 'Norveç'),
(94, 'KEDİ', 'Munchkin', 'KÜÇÜK', 'ABD'),
(95, 'KEDİ', 'Birman Kedisi', 'ORTA', 'Myanmar'),
(96, 'KEDİ', 'American Shorthair', 'ORTA', 'ABD'),
(97, 'KEDİ', 'Devon Rex', 'KÜÇÜK', 'İngiltere'),
(98, 'KEDİ', 'Cornish Rex', 'KÜÇÜK', 'İngiltere'),
(99, 'KEDİ', 'Chartreux', 'ORTA', 'Fransa'),
(100, 'KEDİ', 'Sibirya Kedisi (Siberian)', 'BÜYÜK', 'Rusya'),
(101, 'KEDİ', 'Balinese', 'ORTA', 'ABD'),
(102, 'KEDİ', 'Burmese', 'ORTA', 'Myanmar'),
(103, 'KEDİ', 'Somali Kedisi', 'ORTA', 'Etiyopya'),
(104, 'KEDİ', 'Snowshoe (Karayak)', 'ORTA', 'ABD'),
(105, 'KEDİ', 'Japanese Bobtail', 'ORTA', 'Japonya'),
(106, 'KEDİ', 'Singapur Kedisi (Singapura)', 'KÜÇÜK', 'Singapur'),
(107, 'KEDİ', 'Korat', 'ORTA', 'Tayland'),
(108, 'KEDİ', 'Tonkinese', 'ORTA', 'Kanada'),
(109, 'KEDİ', 'Selkirk Rex', 'ORTA', 'ABD'),
(110, 'KEDİ', 'LaPerm', 'ORTA', 'ABD'),
(111, 'KEDİ', 'Savannah', 'BÜYÜK', 'ABD'),
(112, 'KEDİ', 'Manx (Kuyruksuz Kedi)', 'ORTA', 'Man Adası'),
(113, 'KEDİ', 'Egyptian Mau', 'ORTA', 'Mısır'),
(114, 'KEDİ', 'Turkish Vankedisi (Yurtdışı Tescilli)', 'ORTA', 'Türkiye'),
(115, 'KUŞ', 'Muhabbet Kuşu', 'KÜÇÜK', 'Avustralya'),
(116, 'KUŞ', 'Kanarya', 'KÜÇÜK', 'Kanarya Adaları'),
(117, 'KUŞ', 'Sultan Papağanı (Cockatiel)', 'ORTA', 'Avustralya'),
(118, 'KUŞ', 'Jako (Afrika Gri Papağanı)', 'BÜYÜK', 'Afrika'),
(119, 'KUŞ', 'Sevda Papağanı (Lovebird)', 'KÜÇÜK', 'Afrika'),
(120, 'KUŞ', 'Posta Güvercini', 'ORTA', 'Dünya Geneli'),
(121, 'KUŞ', 'Taklacı Güvercin', 'ORTA', 'Türkiye/Orta Asya'),
(122, 'KUŞ', 'Kumru', 'ORTA', 'Dünya Geneli'),
(123, 'KUŞ', 'Saka Kuşu', 'KÜÇÜK', 'Avrupa/Asya'),
(124, 'KUŞ', 'Hint Bülbülü (Zebra İspinozu)', 'KÜÇÜK', 'Avustralya'),
(125, 'KUŞ', 'Cennet Papağanı', 'KÜÇÜK', 'Afrika'),
(126, 'KUŞ', 'Kakadu Papağanı', 'BÜYÜK', 'Avustralya'),
(127, 'KUŞ', 'Ara Papağanı (Macaw)', 'BÜYÜK', 'Güney Amerika'),
(128, 'KUŞ', 'Florya Kuşu', 'KÜÇÜK', 'Avrupa/Asya'),
(129, 'KUŞ', 'Muhabbet Kuşu (İngiliz/Show)', 'KÜÇÜK', 'İngiltere'),
(130, 'TAVŞAN', 'Yeni Zelanda Tavşanı', 'BÜYÜK', 'ABD'),
(131, 'TAVŞAN', 'Ankara Tavşanı (Angora)', 'BÜYÜK', 'Türkiye'),
(132, 'TAVŞAN', 'California Tavşanı', 'BÜYÜK', 'ABD'),
(133, 'TAVŞAN', 'Hollanda Lop Tavşanı', 'KÜÇÜK', 'Hollanda'),
(134, 'TAVŞAN', 'Belçika Devi', 'DEV', 'Belçika'),
(135, 'TAVŞAN', 'Rex Tavşanı', 'ORTA', 'Fransa'),
(136, 'TAVŞAN', 'Hollanda Cüce Tavşanı (Netherland Dwarf)', 'KÜÇÜK', 'Hollanda'),
(137, 'TAVŞAN', 'Aslanbaş Tavşan (Lionhead)', 'KÜÇÜK', 'Belçika'),
(138, 'TAVŞAN', 'Pamuk Kuyruklu Yerli Tavşan', 'ORTA', 'Türkiye'),
(139, 'TAVŞAN', 'Melez Tavşan', 'ORTA', 'Bilinmiyor'),
(140, 'ÇİFTLİK', 'Anadolu Yerli Eşeği', 'BÜYÜK', 'Türkiye'),
(141, 'ÇİFTLİK', 'Yerli At (Melez)', 'DEV', 'Türkiye'),
(142, 'ÇİFTLİK', 'Arap Atı', 'DEV', 'Arap Yarımadası'),
(143, 'ÇİFTLİK', 'İngiliz Atı', 'DEV', 'İngiltere'),
(144, 'ÇİFTLİK', 'Ankara Keçisi (Tiftik Keçisi)', 'BÜYÜK', 'Türkiye'),
(145, 'ÇYFTLİK', 'Kıl Keçisi (Yerli)', 'BÜYÜK', 'Türkiye'),
(146, 'ÇİFTLİK', 'Saanen Keçisi', 'BÜYÜK', 'İsviçre'),
(147, 'ÇİFTLİK', 'Merinos Koyunu', 'BÜYÜK', 'İspanya/Türkiye'),
(148, 'ÇİFTLİK', 'Karaman Koyunu', 'BÜYÜK', 'Türkiye'),
(149, 'ÇİFTLİK', 'Holstein Sığırı (Siyah-Beyaz)', 'DEV', 'Hollanda'),
(150, 'ÇİFTLİK', 'Simental Sığırı', 'DEV', 'İsviçre'),
(151, 'ÇİFTLİK', 'Yerli Kara Sığırı', 'BÜYÜK', 'Türkiye'),
(152, 'ÇİFTLİK', 'Yerli Kaz (Kars Kazı)', 'ORTA', 'Türkiye'),
(153, 'ÇİFTLİK', 'Pekin Ördeği', 'ORTA', 'Çin'),
(154, 'ÇİFTLİK', 'Lohman Brown (Yumurta Tavuğu)', 'ORTA', 'Almanya'),
(155, 'ÇİFTLİK', 'Ataks (Yerli Yumurta Tavuğu)', 'ORTA', 'Türkiye');

-- --------------------------------------------------------

--
-- Tablo için tablo yapısı `kennels`
--

CREATE TABLE `kennels` (
  `id` bigint UNSIGNED NOT NULL,
  `shelter_id` bigint UNSIGNED NOT NULL,
  `section_id` bigint UNSIGNED NOT NULL,
  `code` varchar(191) COLLATE utf8mb3_turkish_ci NOT NULL,
  `name` varchar(191) COLLATE utf8mb3_turkish_ci DEFAULT NULL,
  `capacity` int NOT NULL DEFAULT '1',
  `current_status` enum('AKTIF','BAKIMDA','KAPALI','DEZENFEKSIYONDA') COLLATE utf8mb3_turkish_ci NOT NULL DEFAULT 'AKTIF',
  `last_cleaned_at` datetime DEFAULT NULL,
  `last_disinfected_at` datetime DEFAULT NULL,
  `notes` text COLLATE utf8mb3_turkish_ci,
  `created_at` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at` datetime DEFAULT NULL,
  `deleted_at` datetime DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_turkish_ci;

--
-- Tablo döküm verisi `kennels`
--

INSERT INTO `kennels` (`id`, `shelter_id`, `section_id`, `code`, `name`, `capacity`, `current_status`, `last_cleaned_at`, `last_disinfected_at`, `notes`, `created_at`, `updated_at`, `deleted_at`) VALUES
(1, 1, 1, 'K-01', 'Köpek Kafesi 1', 5, 'AKTIF', NULL, NULL, NULL, '2026-07-07 04:41:45', NULL, NULL),
(2, 1, 1, 'K-02', 'Köpek Kafesi 2', 5, 'AKTIF', NULL, NULL, NULL, '2026-07-07 04:41:45', NULL, NULL),
(3, 1, 1, 'K-03', 'Köpek Kafesi 3', 5, 'AKTIF', NULL, NULL, NULL, '2026-07-07 04:41:45', NULL, NULL),
(4, 1, 2, 'C-01', 'Kedi Alanı 1', 8, 'AKTIF', NULL, NULL, NULL, '2026-07-07 04:41:45', NULL, NULL),
(5, 1, 2, 'C-02', 'Kedi Alanı 2', 8, 'AKTIF', NULL, NULL, NULL, '2026-07-07 04:41:45', NULL, NULL),
(6, 1, 3, 'Q-01', 'Karantina 1', 1, 'AKTIF', NULL, NULL, NULL, '2026-07-07 04:41:45', NULL, NULL),
(7, 1, 3, 'Q-02', 'Karantina 2', 1, 'AKTIF', NULL, NULL, NULL, '2026-07-07 04:41:45', NULL, NULL),
(8, 1, 4, 'T-01', 'Tedavi 1', 2, 'AKTIF', NULL, NULL, NULL, '2026-07-07 04:41:45', NULL, NULL),
(9, 1, 4, 'T-02', 'Tedavi 2', 2, 'AKTIF', NULL, NULL, NULL, '2026-07-07 04:41:45', NULL, NULL),
(10, 1, 5, 'S-01', 'Sahiplendirme 1', 4, 'AKTIF', NULL, NULL, NULL, '2026-07-07 04:41:45', NULL, NULL);

--
-- Tetikleyiciler `kennels`
--
DELIMITER $$
CREATE TRIGGER `trg_kennels_updated_at_bu` BEFORE UPDATE ON `kennels` FOR EACH ROW BEGIN
    IF NEW.`updated_at` <=> OLD.`updated_at` THEN
        SET NEW.`updated_at` = NOW();
    END IF;
END
$$
DELIMITER ;

-- --------------------------------------------------------

--
-- Tablo için tablo yapısı `kennel_assignments`
--

CREATE TABLE `kennel_assignments` (
  `id` bigint UNSIGNED NOT NULL,
  `animal_id` bigint UNSIGNED NOT NULL,
  `kennel_id` bigint UNSIGNED NOT NULL,
  `assigned_at` datetime DEFAULT NULL,
  `removed_at` datetime DEFAULT NULL,
  `reason` text COLLATE utf8mb3_turkish_ci,
  `assigned_by_user_id` bigint UNSIGNED DEFAULT NULL,
  `created_at` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_turkish_ci;

--
-- Tetikleyiciler `kennel_assignments`
--
DELIMITER $$
CREATE TRIGGER `trg_kennel_assignment_after_insert` AFTER INSERT ON `kennel_assignments` FOR EACH ROW BEGIN
    UPDATE `animals`
    SET `current_kennel_id` = NEW.`kennel_id`,
        `updated_at` = NOW()
    WHERE `id` = NEW.`animal_id`;
END
$$
DELIMITER ;
DELIMITER $$
CREATE TRIGGER `trg_kennel_assignments_defaults_bi` BEFORE INSERT ON `kennel_assignments` FOR EACH ROW BEGIN
    IF NEW.`assigned_at` IS NULL THEN
        SET NEW.`assigned_at` = NOW();
    END IF;
END
$$
DELIMITER ;

-- --------------------------------------------------------

--
-- Tablo için tablo yapısı `medical_treatments`
--

CREATE TABLE `medical_treatments` (
  `id` bigint UNSIGNED NOT NULL,
  `animal_id` bigint UNSIGNED NOT NULL,
  `diagnosis` text COLLATE utf8mb3_turkish_ci,
  `treatment_plan` text COLLATE utf8mb3_turkish_ci NOT NULL,
  `start_date` date NOT NULL,
  `end_date` date DEFAULT NULL,
  `status` enum('DEVAM_EDIYOR','TAMAMLANDI','IPTAL','ERTELENDI') COLLATE utf8mb3_turkish_ci NOT NULL DEFAULT 'DEVAM_EDIYOR',
  `veterinarian_user_id` bigint UNSIGNED DEFAULT NULL,
  `notes` text COLLATE utf8mb3_turkish_ci,
  `created_at` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at` datetime DEFAULT NULL,
  `deleted_at` datetime DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_turkish_ci;

-- --------------------------------------------------------

--
-- Tablo için tablo yapısı `ministry_sync_logs`
--

CREATE TABLE `ministry_sync_logs` (
  `id` bigint UNSIGNED NOT NULL,
  `queue_id` bigint UNSIGNED DEFAULT NULL,
  `request_json` longtext COLLATE utf8mb3_turkish_ci,
  `response_json` longtext COLLATE utf8mb3_turkish_ci,
  `http_status_code` int DEFAULT NULL,
  `is_success` tinyint UNSIGNED NOT NULL DEFAULT '0',
  `error_message` text COLLATE utf8mb3_turkish_ci,
  `created_at` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_turkish_ci;

-- --------------------------------------------------------

--
-- Tablo için tablo yapısı `ministry_sync_queue`
--

CREATE TABLE `ministry_sync_queue` (
  `id` bigint UNSIGNED NOT NULL,
  `entity_name` varchar(191) COLLATE utf8mb3_turkish_ci NOT NULL,
  `entity_id` bigint UNSIGNED NOT NULL,
  `operation_type` enum('CREATE','UPDATE','DELETE','STATUS_CHANGE') COLLATE utf8mb3_turkish_ci NOT NULL,
  `payload_json` longtext COLLATE utf8mb3_turkish_ci,
  `status` enum('PENDING','PROCESSING','SUCCESS','FAILED','CANCELLED') COLLATE utf8mb3_turkish_ci NOT NULL DEFAULT 'PENDING',
  `retry_count` int NOT NULL DEFAULT '0',
  `last_error` text COLLATE utf8mb3_turkish_ci,
  `created_at` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `processed_at` datetime DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_turkish_ci;

-- --------------------------------------------------------

--
-- Tablo için tablo yapısı `parasite_treatments`
--

CREATE TABLE `parasite_treatments` (
  `id` bigint UNSIGNED NOT NULL,
  `animal_id` bigint UNSIGNED NOT NULL,
  `treatment_type` enum('IC_PARAZIT','DIS_PARAZIT','DIGER') COLLATE utf8mb3_turkish_ci NOT NULL,
  `medicine_name` varchar(191) COLLATE utf8mb3_turkish_ci DEFAULT NULL,
  `applied_date` date NOT NULL,
  `next_due_date` date DEFAULT NULL,
  `applied_by_user_id` bigint UNSIGNED DEFAULT NULL,
  `notes` text COLLATE utf8mb3_turkish_ci,
  `created_at` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at` datetime DEFAULT NULL,
  `deleted_at` datetime DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_turkish_ci;

-- --------------------------------------------------------

--
-- Tablo için tablo yapısı `quarantine_records`
--

CREATE TABLE `quarantine_records` (
  `id` bigint UNSIGNED NOT NULL,
  `animal_id` bigint UNSIGNED NOT NULL,
  `start_date` date NOT NULL,
  `expected_end_date` date DEFAULT NULL,
  `actual_end_date` date DEFAULT NULL,
  `reason` text COLLATE utf8mb3_turkish_ci NOT NULL,
  `status` enum('DEVAM_EDIYOR','TAMAMLANDI','IPTAL') COLLATE utf8mb3_turkish_ci NOT NULL DEFAULT 'DEVAM_EDIYOR',
  `notes` text COLLATE utf8mb3_turkish_ci,
  `veterinarian_user_id` bigint UNSIGNED DEFAULT NULL,
  `created_at` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at` datetime DEFAULT NULL,
  `deleted_at` datetime DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_turkish_ci;

-- --------------------------------------------------------

--
-- Tablo için tablo yapısı `roles`
--

CREATE TABLE `roles` (
  `id` bigint UNSIGNED NOT NULL,
  `name` varchar(191) COLLATE utf8mb3_turkish_ci NOT NULL,
  `description` text COLLATE utf8mb3_turkish_ci,
  `created_at` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at` datetime DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_turkish_ci;

--
-- Tablo döküm verisi `roles`
--

INSERT INTO `roles` (`id`, `name`, `description`, `created_at`, `updated_at`) VALUES
(1, 'Admin', 'Tüm sistem ayarları ve kritik işlemler', '2026-07-07 04:41:45', NULL),
(2, 'Barınak Sorumlusu', 'Barınak operasyon ve hayvan yönetimi', '2026-07-07 04:41:45', NULL),
(3, 'Veteriner Hekim', 'Sağlık, muayene, aşı, tedavi ve kısırlaştırma işlemleri', '2026-07-07 04:41:45', NULL),
(4, 'Saha Ekibi', 'İhbar ve saha operasyon işlemleri', '2026-07-07 04:41:45', NULL),
(5, 'Sahiplendirme Sorumlusu', 'Sahiplendirme başvuru, teslim ve takip işlemleri', '2026-07-07 04:41:45', NULL),
(6, 'Gönüllü', 'Sınırlı görüntüleme ve gönüllü görevleri', '2026-07-07 04:41:45', NULL);

-- --------------------------------------------------------

--
-- Tablo için tablo yapısı `schema_migrations`
--

CREATE TABLE `schema_migrations` (
  `id` bigint UNSIGNED NOT NULL,
  `version` varchar(191) COLLATE utf8mb3_turkish_ci NOT NULL,
  `name` varchar(191) COLLATE utf8mb3_turkish_ci NOT NULL,
  `applied_at` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_turkish_ci;

--
-- Tablo döküm verisi `schema_migrations`
--

INSERT INTO `schema_migrations` (`id`, `version`, `name`, `applied_at`) VALUES
(1, '1.0.0', 'initial_complete_shelter_database', '2026-07-07 04:41:45');

-- --------------------------------------------------------

--
-- Tablo için tablo yapısı `shelters`
--

CREATE TABLE `shelters` (
  `id` bigint UNSIGNED NOT NULL,
  `name` varchar(191) COLLATE utf8mb3_turkish_ci NOT NULL,
  `municipality_name` varchar(191) COLLATE utf8mb3_turkish_ci DEFAULT NULL,
  `address` text COLLATE utf8mb3_turkish_ci,
  `phone` varchar(50) COLLATE utf8mb3_turkish_ci DEFAULT NULL,
  `email` varchar(191) COLLATE utf8mb3_turkish_ci DEFAULT NULL,
  `responsible_person` varchar(191) COLLATE utf8mb3_turkish_ci DEFAULT NULL,
  `capacity_total` int NOT NULL DEFAULT '0',
  `is_active` tinyint UNSIGNED NOT NULL DEFAULT '1',
  `created_at` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at` datetime DEFAULT NULL,
  `deleted_at` datetime DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_turkish_ci;

--
-- Tablo döküm verisi `shelters`
--

INSERT INTO `shelters` (`id`, `name`, `municipality_name`, `address`, `phone`, `email`, `responsible_person`, `capacity_total`, `is_active`, `created_at`, `updated_at`, `deleted_at`) VALUES
(1, 'Merkez Hayvan Bakımevi', 'Belediye', '', '', '', '', 100, 1, '2026-07-07 04:41:45', NULL, NULL);

--
-- Tetikleyiciler `shelters`
--
DELIMITER $$
CREATE TRIGGER `trg_shelters_updated_at_bu` BEFORE UPDATE ON `shelters` FOR EACH ROW BEGIN
    IF NEW.`updated_at` <=> OLD.`updated_at` THEN
        SET NEW.`updated_at` = NOW();
    END IF;
END
$$
DELIMITER ;

-- --------------------------------------------------------

--
-- Tablo için tablo yapısı `shelter_sections`
--

CREATE TABLE `shelter_sections` (
  `id` bigint UNSIGNED NOT NULL,
  `shelter_id` bigint UNSIGNED NOT NULL,
  `name` varchar(191) COLLATE utf8mb3_turkish_ci NOT NULL,
  `section_type` varchar(100) COLLATE utf8mb3_turkish_ci NOT NULL DEFAULT 'GENEL',
  `capacity` int NOT NULL DEFAULT '0',
  `description` text COLLATE utf8mb3_turkish_ci,
  `is_active` tinyint UNSIGNED NOT NULL DEFAULT '1',
  `created_at` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at` datetime DEFAULT NULL,
  `deleted_at` datetime DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_turkish_ci;

--
-- Tablo döküm verisi `shelter_sections`
--

INSERT INTO `shelter_sections` (`id`, `shelter_id`, `name`, `section_type`, `capacity`, `description`, `is_active`, `created_at`, `updated_at`, `deleted_at`) VALUES
(1, 1, 'Köpek Bölümü', 'KOPEK', 40, 'Genel köpek alanı', 1, '2026-07-07 04:41:45', NULL, NULL),
(2, 1, 'Kedi Bölümü', 'KEDI', 30, 'Genel kedi alanı', 1, '2026-07-07 04:41:45', NULL, NULL),
(3, 1, 'Karantina Bölümü', 'KARANTINA', 10, 'Yeni gelen veya bulaşıcı şüpheli hayvanlar', 1, '2026-07-07 04:41:45', NULL, NULL),
(4, 1, 'Tedavi Bölümü', 'TEDAVI', 10, 'Tedavisi devam eden hayvanlar', 1, '2026-07-07 04:41:45', NULL, NULL),
(5, 1, 'Sahiplendirme Alanı', 'SAHIPLENDIRME', 10, 'Sahiplendirmeye hazır hayvanlar', 1, '2026-07-07 04:41:45', NULL, NULL);

--
-- Tetikleyiciler `shelter_sections`
--
DELIMITER $$
CREATE TRIGGER `trg_shelter_sections_updated_at_bu` BEFORE UPDATE ON `shelter_sections` FOR EACH ROW BEGIN
    IF NEW.`updated_at` <=> OLD.`updated_at` THEN
        SET NEW.`updated_at` = NOW();
    END IF;
END
$$
DELIMITER ;

-- --------------------------------------------------------

--
-- Tablo için tablo yapısı `species`
--

CREATE TABLE `species` (
  `id` bigint UNSIGNED NOT NULL,
  `name` varchar(191) COLLATE utf8mb3_turkish_ci NOT NULL,
  `is_active` tinyint UNSIGNED NOT NULL DEFAULT '1',
  `created_at` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at` datetime DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_turkish_ci;

--
-- Tablo döküm verisi `species`
--

INSERT INTO `species` (`id`, `name`, `is_active`, `created_at`, `updated_at`) VALUES
(1, 'Köpek', 1, '2026-07-07 04:41:45', NULL),
(2, 'Kedi', 1, '2026-07-07 04:41:45', NULL),
(3, 'Kuş', 1, '2026-07-07 04:41:45', NULL),
(4, 'Tavşan', 1, '2026-07-07 04:41:45', NULL),
(5, 'Diğer', 1, '2026-07-07 04:41:45', NULL);

-- --------------------------------------------------------

--
-- Tablo için tablo yapısı `sterilizations`
--

CREATE TABLE `sterilizations` (
  `id` bigint UNSIGNED NOT NULL,
  `animal_id` bigint UNSIGNED NOT NULL,
  `planned_date` date DEFAULT NULL,
  `operation_date` date DEFAULT NULL,
  `status` enum('PLANLANDI','YAPILDI','ERTELENDI','UYGUN_DEGIL','IPTAL') CHARACTER SET utf8mb3 COLLATE utf8mb3_turkish_ci NOT NULL DEFAULT 'PLANLANDI',
  `veterinarian_user_id` bigint UNSIGNED DEFAULT NULL,
  `anesthesia_notes` text CHARACTER SET utf8mb3 COLLATE utf8mb3_turkish_ci,
  `operation_notes` text CHARACTER SET utf8mb3 COLLATE utf8mb3_turkish_ci,
  `recovery_status` varchar(100) CHARACTER SET utf8mb3 COLLATE utf8mb3_turkish_ci DEFAULT NULL,
  `control_date` date DEFAULT NULL,
  `created_at` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at` datetime DEFAULT NULL,
  `deleted_at` datetime DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_turkish_ci;

--
-- Tablo döküm verisi `sterilizations`
--

INSERT INTO `sterilizations` (`id`, `animal_id`, `planned_date`, `operation_date`, `status`, `veterinarian_user_id`, `anesthesia_notes`, `operation_notes`, `recovery_status`, `control_date`, `created_at`, `updated_at`, `deleted_at`) VALUES
(1, 3, NULL, '2026-07-14', 'IPTAL', NULL, NULL, NULL, NULL, NULL, '2026-07-14 09:12:24', NULL, NULL),
(2, 3, NULL, '2026-07-14', 'YAPILDI', 1, NULL, NULL, NULL, NULL, '2026-07-14 10:17:47', NULL, NULL),
(3, 2, NULL, '2026-07-14', 'PLANLANDI', 1, NULL, NULL, NULL, NULL, '2026-07-14 10:21:59', NULL, NULL),
(4, 5, '2026-07-20', NULL, 'PLANLANDI', 1, NULL, NULL, NULL, NULL, '2026-07-17 10:54:34', NULL, NULL);

-- --------------------------------------------------------

--
-- Tablo için tablo yapısı `users`
--

CREATE TABLE `users` (
  `id` bigint UNSIGNED NOT NULL,
  `username` varchar(191) COLLATE utf8mb3_turkish_ci NOT NULL,
  `password_hash` varchar(255) COLLATE utf8mb3_turkish_ci NOT NULL,
  `full_name` varchar(191) COLLATE utf8mb3_turkish_ci NOT NULL,
  `email` varchar(191) COLLATE utf8mb3_turkish_ci DEFAULT NULL,
  `phone` varchar(50) COLLATE utf8mb3_turkish_ci DEFAULT NULL,
  `is_active` tinyint UNSIGNED NOT NULL DEFAULT '1',
  `last_login_at` datetime DEFAULT NULL,
  `created_at` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at` datetime DEFAULT NULL,
  `deleted_at` datetime DEFAULT NULL,
  `role` varchar(50) COLLATE utf8mb3_turkish_ci DEFAULT 'Personel',
  `password` varchar(255) COLLATE utf8mb3_turkish_ci DEFAULT '123456'
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_turkish_ci;

--
-- Tablo döküm verisi `users`
--

INSERT INTO `users` (`id`, `username`, `password_hash`, `full_name`, `email`, `phone`, `is_active`, `last_login_at`, `created_at`, `updated_at`, `deleted_at`, `role`, `password`) VALUES
(1, 'admin', '$2y$10$wN1I3E0E.f1WfO9nB6B7eOq0D.wzZ.Hl5Jg.Oq4h9f4pTq8C7oU2a', 'Sistem Yöneticisi', 'admin@ottimo.com', '05418431117', 1, '2026-07-10 07:26:03', '2026-07-07 04:41:45', '2026-07-13 10:37:34', NULL, 'Yonetici', '123456'),
(2, 'Vet. Ayşe', '$2y$10$wN1I3E0E.f1WfO9nB6B7eOq0D.wzZ.Hl5Jg.Oq4h9f4pTq8C7oU2a', 'Ayşe Yılmaz', 'vet@mail.com', '05435655342', 1, NULL, '2026-07-12 07:45:13', '2026-07-20 15:40:04', NULL, 'Personel', '123456'),
(3, 'gonullu', '$2y$10$wN1I3E0E.f1WfO9nB6B7eOq0D.wzZ.Hl5Jg.Oq4h9f4pTq8C7oU2a', 'Ahmet Kaya', 'gonullu@mail.com', NULL, 0, NULL, '2026-07-12 07:45:13', '2026-07-17 10:00:05', NULL, 'Personel', '123456'),
(6, 'Vet.Fatma', '$2a$11$jA6fIUNM/ULvKo6eRdWSVeIQjHsaE.naCoto5KpjOgdYsQ1o4IsBa', 'Fatma Aydın', 'fatma@gmail.com', '05435655342', 1, NULL, '2026-07-23 07:29:47', NULL, NULL, 'Veteriner', '123456'),
(7, 'Veli Gür', '$2a$11$4llXRdQdW7Oxd9D0cqNW6.48E3IqXfuv5MuDu3Qjf3HEkwlFU7odm', 'Veli Gür', 'veli@gmail.com', '05553332244', 1, NULL, '2026-07-23 07:46:54', NULL, NULL, 'Personel', '123456'),
(8, 'S.Personel Ali', '$2a$11$gWLyWpA6gj4GVcXKqbRxMOzcWhe9o6qnPaJo2VD/aQGVqG8WVhDw.', 'Ali Tunca', 'ali@gmail.com', '0541 843 11 18', 1, NULL, '2026-07-23 08:07:39', NULL, NULL, 'SahaEkibi', '123456'),
(9, 'meriç', '$2a$11$Ar.GmOjkQCXy/lMEENv0eOJtay56viydqWVAAKwWf2DVHfNKWPgBm', 'Meriç Demiray', 'daemontargaryen@hotmail.com', '05553332245', 1, NULL, '2026-07-23 12:55:49', NULL, NULL, 'Veteriner', '123456');

--
-- Tetikleyiciler `users`
--
DELIMITER $$
CREATE TRIGGER `trg_users_updated_at_bu` BEFORE UPDATE ON `users` FOR EACH ROW BEGIN
    IF NEW.`updated_at` <=> OLD.`updated_at` THEN
        SET NEW.`updated_at` = NOW();
    END IF;
END
$$
DELIMITER ;

-- --------------------------------------------------------

--
-- Tablo için tablo yapısı `user_roles`
--

CREATE TABLE `user_roles` (
  `id` bigint UNSIGNED NOT NULL,
  `user_id` bigint UNSIGNED NOT NULL,
  `role_id` bigint UNSIGNED NOT NULL,
  `created_at` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_turkish_ci;

--
-- Tablo döküm verisi `user_roles`
--

INSERT INTO `user_roles` (`id`, `user_id`, `role_id`, `created_at`) VALUES
(1, 1, 1, '2026-07-07 04:41:45'),
(2, 2, 3, '2026-07-12 07:45:13'),
(3, 3, 6, '2026-07-12 07:45:13');

-- --------------------------------------------------------

--
-- Tablo için tablo yapısı `vaccinations`
--

CREATE TABLE `vaccinations` (
  `id` bigint UNSIGNED NOT NULL,
  `animal_id` bigint UNSIGNED NOT NULL,
  `vaccine_name` varchar(191) COLLATE utf8mb3_turkish_ci NOT NULL,
  `vaccine_type` varchar(100) COLLATE utf8mb3_turkish_ci DEFAULT NULL,
  `applied_date` date NOT NULL,
  `next_due_date` date DEFAULT NULL,
  `batch_no` varchar(191) COLLATE utf8mb3_turkish_ci DEFAULT NULL,
  `veterinarian_user_id` bigint UNSIGNED DEFAULT NULL,
  `notes` text COLLATE utf8mb3_turkish_ci,
  `created_at` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at` datetime DEFAULT NULL,
  `deleted_at` datetime DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_turkish_ci;

--
-- Tablo döküm verisi `vaccinations`
--

INSERT INTO `vaccinations` (`id`, `animal_id`, `vaccine_name`, `vaccine_type`, `applied_date`, `next_due_date`, `batch_no`, `veterinarian_user_id`, `notes`, `created_at`, `updated_at`, `deleted_at`) VALUES
(1, 5, 'Tetanus Toxoid', NULL, '2026-07-20', '2026-12-20', NULL, NULL, 'deneme', '2026-07-20 12:51:26', NULL, NULL);

--
-- Tetikleyiciler `vaccinations`
--
DELIMITER $$
CREATE TRIGGER `trg_vaccinations_updated_at_bu` BEFORE UPDATE ON `vaccinations` FOR EACH ROW BEGIN
    IF NEW.`updated_at` <=> OLD.`updated_at` THEN
        SET NEW.`updated_at` = NOW();
    END IF;
END
$$
DELIMITER ;

-- --------------------------------------------------------

--
-- Tablo için tablo yapısı `vaccines`
--

CREATE TABLE `vaccines` (
  `id` bigint UNSIGNED NOT NULL,
  `animal_id` bigint UNSIGNED NOT NULL,
  `vaccine_name` varchar(191) CHARACTER SET utf8mb3 COLLATE utf8mb3_turkish_ci NOT NULL,
  `application_date` date NOT NULL,
  `next_due_date` date NOT NULL,
  `notes` text CHARACTER SET utf8mb3 COLLATE utf8mb3_turkish_ci
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_turkish_ci;

--
-- Tablo döküm verisi `vaccines`
--

INSERT INTO `vaccines` (`id`, `animal_id`, `vaccine_name`, `application_date`, `next_due_date`, `notes`) VALUES
(6, 8, 'Myxomatosis', '2026-07-22', '2029-07-21', NULL);

-- --------------------------------------------------------

--
-- Tablo için tablo yapısı `volunteers`
--

CREATE TABLE `volunteers` (
  `id` bigint UNSIGNED NOT NULL,
  `full_name` varchar(191) COLLATE utf8mb3_turkish_ci NOT NULL,
  `phone` varchar(50) COLLATE utf8mb3_turkish_ci DEFAULT NULL,
  `email` varchar(191) COLLATE utf8mb3_turkish_ci DEFAULT NULL,
  `address` text COLLATE utf8mb3_turkish_ci,
  `skills` text COLLATE utf8mb3_turkish_ci,
  `is_active` tinyint UNSIGNED NOT NULL DEFAULT '1',
  `notes` text COLLATE utf8mb3_turkish_ci,
  `created_at` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at` datetime DEFAULT NULL,
  `deleted_at` datetime DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_turkish_ci;

--
-- Tablo döküm verisi `volunteers`
--

INSERT INTO `volunteers` (`id`, `full_name`, `phone`, `email`, `address`, `skills`, `is_active`, `notes`, `created_at`, `updated_at`, `deleted_at`) VALUES
(1, 'Ayşe Demir ', '05553332244', 'ayse@gmail.com', NULL, 'gönüllü veteriner hekim', 1, NULL, '2026-07-16 08:05:32', NULL, NULL);

-- --------------------------------------------------------

--
-- Görünüm yapısı durumu `v_adoption_followups_due`
-- (Asıl görünüm için aşağıya bakın)
--
CREATE TABLE `v_adoption_followups_due` (
`actual_date` date
,`adopter_name` varchar(191)
,`adopter_phone` varchar(50)
,`animal_name` varchar(191)
,`due_status` varchar(10)
,`followup_type` enum('TELEFON','ZIYARET','BELGE','DIGER')
,`id` bigint unsigned
,`local_code` varchar(191)
,`planned_date` date
,`result` enum('PLANLANDI','UYGUN','SORUNLU','ULASILAMADI','HAYVAN_GERI_ALINDI','TAKIP_DEVAM')
);

-- --------------------------------------------------------

--
-- Görünüm yapısı durumu `v_animal_full`
-- (Asıl görünüm için aşağıya bakın)
--
CREATE TABLE `v_animal_full` (
`adoption_status` enum('UYGUN_DEGIL','DEGERLENDIRMEDE','UYGUN','BASVURU_VAR','SAHIPLENDIRILDI','GERI_ALINDI')
,`birth_date` date
,`breed_name` varchar(191)
,`color` varchar(255)
,`created_at` timestamp
,`estimated_age_text` varchar(255)
,`health_status` enum('BILINMIYOR','SAGLIKLI','HAFIF_YARALI','AGIR_YARALI','TEDAVI_ALTINDA','KRONIK_HASTA','BULASICI_SUPHE','KARANTINA_GEREKLI','SAHIPLENDIRMEYE_UYGUN_DEGIL','SAHIPLENDIRMEYE_UYGUN')
,`id` bigint unsigned
,`intake_date` date
,`kennel_code` varchar(191)
,`kennel_name` varchar(191)
,`local_code` varchar(191)
,`main_status` varchar(50)
,`microchip_no` varchar(191)
,`ministry_animal_id` varchar(191)
,`ministry_sync_status` enum('GONDERILMEYECEK','GONDERIM_BEKLIYOR','GONDERILIYOR','GONDERILDI','HATA_ALDI','CAKISMA_VAR','MANUEL_KONTROL_GEREKLI')
,`name` varchar(191)
,`risk_level` enum('NORMAL','DIKKAT','OZEL_TAKIP','TEHLIKELI')
,`section_name` varchar(191)
,`sex` enum('ERKEK','DISI','BILINMIYOR')
,`shelter_name` varchar(191)
,`species_name` varchar(191)
,`sterilization_status` enum('BILINMIYOR','KISIRLASTIRILMADI','PLANLANDI','YAPILDI','UYGUN_DEGIL','ERTELENDI')
,`updated_at` datetime
,`weight_kg` decimal(10,2)
);

-- --------------------------------------------------------

--
-- Görünüm yapısı durumu `v_dashboard_counts`
-- (Asıl görünüm için aşağıya bakın)
--
CREATE TABLE `v_dashboard_counts` (
`metric_key` varchar(26)
,`metric_value` bigint
);

-- --------------------------------------------------------

--
-- Görünüm yapısı durumu `v_inventory_low_stock`
-- (Asıl görünüm için aşağıya bakın)
--
CREATE TABLE `v_inventory_low_stock` (
`current_stock` decimal(14,3)
,`id` bigint unsigned
,`item_type` enum('MAMA','ILAC','SARF','EKIPMAN','DIGER')
,`minimum_stock` decimal(14,3)
,`name` varchar(191)
,`stock_status` varchar(8)
,`unit` varchar(100)
);

-- --------------------------------------------------------

--
-- Görünüm yapısı durumu `v_kennel_occupancy`
-- (Asıl görünüm için aşağıya bakın)
--
CREATE TABLE `v_kennel_occupancy` (
`active_animal_count` bigint
,`capacity` int
,`current_status` enum('AKTIF','BAKIMDA','KAPALI','DEZENFEKSIYONDA')
,`kennel_code` varchar(191)
,`kennel_id` bigint unsigned
,`kennel_name` varchar(191)
,`occupancy_percent` decimal(26,2)
,`occupancy_status` varchar(13)
,`section_name` varchar(191)
,`shelter_name` varchar(191)
);

-- --------------------------------------------------------

--
-- Görünüm yapısı durumu `v_ministry_queue_summary`
-- (Asıl görünüm için aşağıya bakın)
--
CREATE TABLE `v_ministry_queue_summary` (
`newest_created_at` timestamp
,`oldest_created_at` timestamp
,`record_count` bigint
,`status` enum('PENDING','PROCESSING','SUCCESS','FAILED','CANCELLED')
);

-- --------------------------------------------------------

--
-- Görünüm yapısı durumu `v_vaccinations_due`
-- (Asıl görünüm için aşağıya bakın)
--
CREATE TABLE `v_vaccinations_due` (
`animal_name` varchar(191)
,`applied_date` date
,`due_status` varchar(10)
,`id` bigint unsigned
,`local_code` varchar(191)
,`next_due_date` date
,`species_name` varchar(191)
,`vaccine_name` varchar(191)
,`vaccine_type` varchar(100)
);

--
-- Dökümü yapılmış tablolar için indeksler
--

--
-- Tablo için indeksler `adopters`
--
ALTER TABLE `adopters`
  ADD PRIMARY KEY (`id`),
  ADD KEY `idx_adopters_phone` (`phone`);

--
-- Tablo için indeksler `adoption_applications`
--
ALTER TABLE `adoption_applications`
  ADD PRIMARY KEY (`id`),
  ADD KEY `idx_adoption_applications_status` (`status`),
  ADD KEY `idx_adoption_applications_adopter` (`adopter_id`),
  ADD KEY `idx_adoption_applications_animal` (`animal_id`),
  ADD KEY `fk_adoption_applications_manager_approval_user_id` (`manager_approval_user_id`),
  ADD KEY `fk_adoption_applications_vet_approval_user_id` (`vet_approval_user_id`);

--
-- Tablo için indeksler `adoption_deliveries`
--
ALTER TABLE `adoption_deliveries`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `uq_adoption_deliveries_adoption_application_id` (`adoption_application_id`),
  ADD KEY `fk_adoption_deliveries_delivered_by_user_id` (`delivered_by_user_id`);

--
-- Tablo için indeksler `adoption_followups`
--
ALTER TABLE `adoption_followups`
  ADD PRIMARY KEY (`id`),
  ADD KEY `idx_adoption_followups_planned` (`planned_date`,`result`),
  ADD KEY `fk_adoption_followups_created_by_user_id` (`created_by_user_id`),
  ADD KEY `fk_adoption_followups_adoption_application_id` (`adoption_application_id`);

--
-- Tablo için indeksler `ajanda_notlari`
--
ALTER TABLE `ajanda_notlari`
  ADD PRIMARY KEY (`id`);

--
-- Tablo için indeksler `animals`
--
ALTER TABLE `animals`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `uq_animals_local_code` (`local_code`),
  ADD UNIQUE KEY `uq_animals_microchip_no` (`microchip_no`),
  ADD UNIQUE KEY `uq_animals_ministry_animal_id` (`ministry_animal_id`),
  ADD KEY `idx_animals_deleted` (`deleted_at`),
  ADD KEY `idx_animals_ministry_sync_status` (`ministry_sync_status`),
  ADD KEY `idx_animals_intake_date` (`intake_date`),
  ADD KEY `idx_animals_current_kennel` (`current_kennel_id`),
  ADD KEY `idx_animals_adoption_status` (`adoption_status`),
  ADD KEY `idx_animals_sterilization_status` (`sterilization_status`),
  ADD KEY `idx_animals_health_status` (`health_status`),
  ADD KEY `idx_animals_main_status` (`main_status`),
  ADD KEY `idx_animals_breed` (`breed_id`),
  ADD KEY `idx_animals_species` (`species_id`);

--
-- Tablo için indeksler `animal_documents`
--
ALTER TABLE `animal_documents`
  ADD PRIMARY KEY (`id`),
  ADD KEY `idx_animal_documents_animal` (`animal_id`),
  ADD KEY `fk_animal_documents_uploaded_by_user_id` (`uploaded_by_user_id`);

--
-- Tablo için indeksler `animal_intakes`
--
ALTER TABLE `animal_intakes`
  ADD PRIMARY KEY (`id`),
  ADD KEY `idx_animal_intakes_animal` (`animal_id`),
  ADD KEY `fk_animal_intakes_created_by_user_id` (`created_by_user_id`),
  ADD KEY `fk_animal_intakes_complaint_id` (`complaint_id`);

--
-- Tablo için indeksler `animal_photos`
--
ALTER TABLE `animal_photos`
  ADD PRIMARY KEY (`id`),
  ADD KEY `idx_animal_photos_animal` (`animal_id`),
  ADD KEY `fk_animal_photos_uploaded_by_user_id` (`uploaded_by_user_id`);

--
-- Tablo için indeksler `app_settings`
--
ALTER TABLE `app_settings`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `uq_app_settings_setting_key` (`setting_key`);

--
-- Tablo için indeksler `asi_tanimlari`
--
ALTER TABLE `asi_tanimlari`
  ADD PRIMARY KEY (`id`);

--
-- Tablo için indeksler `audit_logs`
--
ALTER TABLE `audit_logs`
  ADD PRIMARY KEY (`id`),
  ADD KEY `idx_audit_logs_created` (`created_at`),
  ADD KEY `idx_audit_logs_user` (`user_id`),
  ADD KEY `idx_audit_logs_entity` (`entity_name`,`entity_id`);

--
-- Tablo için indeksler `breeds`
--
ALTER TABLE `breeds`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `uq_breeds_species_id_name` (`species_id`,`name`),
  ADD KEY `idx_breeds_species` (`species_id`);

--
-- Tablo için indeksler `complaints`
--
ALTER TABLE `complaints`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `uq_complaints_complaint_no` (`complaint_no`),
  ADD KEY `idx_complaints_type` (`complaint_type`),
  ADD KEY `idx_complaints_status` (`status`),
  ADD KEY `fk_complaints_assigned_team_user_id` (`assigned_team_user_id`);

--
-- Tablo için indeksler `complaint_photos`
--
ALTER TABLE `complaint_photos`
  ADD PRIMARY KEY (`id`),
  ADD KEY `fk_complaint_photos_uploaded_by_user_id` (`uploaded_by_user_id`),
  ADD KEY `fk_complaint_photos_complaint_id` (`complaint_id`);

--
-- Tablo için indeksler `donations`
--
ALTER TABLE `donations`
  ADD PRIMARY KEY (`id`),
  ADD KEY `fk_donations_received_by_user_id` (`received_by_user_id`);

--
-- Tablo için indeksler `external_id_mappings`
--
ALTER TABLE `external_id_mappings`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `uq_external_id_mappings_external_system_id_local_entity_c2dc7434` (`external_system_id`,`local_entity_name`,`external_id`),
  ADD UNIQUE KEY `uq_external_id_mappings_external_system_id_local_entity_c1ecc4e9` (`external_system_id`,`local_entity_name`,`local_entity_id`);

--
-- Tablo için indeksler `external_systems`
--
ALTER TABLE `external_systems`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `uq_external_systems_system_code` (`system_code`);

--
-- Tablo için indeksler `field_operations`
--
ALTER TABLE `field_operations`
  ADD PRIMARY KEY (`id`),
  ADD KEY `idx_field_operations_animal` (`animal_id`),
  ADD KEY `idx_field_operations_complaint` (`complaint_id`),
  ADD KEY `fk_field_operations_team_user_id` (`team_user_id`);

--
-- Tablo için indeksler `hastalik_tanimlari`
--
ALTER TABLE `hastalik_tanimlari`
  ADD PRIMARY KEY (`id`);

--
-- Tablo için indeksler `health_examinations`
--
ALTER TABLE `health_examinations`
  ADD PRIMARY KEY (`id`),
  ADD KEY `idx_health_examinations_next_control` (`next_control_date`),
  ADD KEY `idx_health_examinations_animal` (`animal_id`),
  ADD KEY `fk_health_examinations_veterinarian_user_id` (`veterinarian_user_id`);

--
-- Tablo için indeksler `integration_conflicts`
--
ALTER TABLE `integration_conflicts`
  ADD PRIMARY KEY (`id`),
  ADD KEY `idx_conflicts_status` (`status`),
  ADD KEY `fk_integration_conflicts_resolved_by_user_id` (`resolved_by_user_id`);

--
-- Tablo için indeksler `inventory_items`
--
ALTER TABLE `inventory_items`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `uq_inventory_items_name` (`name`),
  ADD KEY `idx_inventory_items_type` (`item_type`);

--
-- Tablo için indeksler `inventory_movements`
--
ALTER TABLE `inventory_movements`
  ADD PRIMARY KEY (`id`),
  ADD KEY `idx_inventory_movements_date` (`movement_date`),
  ADD KEY `idx_inventory_movements_item` (`item_id`),
  ADD KEY `fk_inventory_movements_created_by_user_id` (`created_by_user_id`),
  ADD KEY `fk_inventory_movements_related_animal_id` (`related_animal_id`);

--
-- Tablo için indeksler `irklar`
--
ALTER TABLE `irklar`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `uq_irklar_irk_adi` (`irk_adi`);

--
-- Tablo için indeksler `kennels`
--
ALTER TABLE `kennels`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `uq_kennels_shelter_id_code` (`shelter_id`,`code`),
  ADD KEY `idx_kennels_status` (`current_status`),
  ADD KEY `idx_kennels_section` (`section_id`);

--
-- Tablo için indeksler `kennel_assignments`
--
ALTER TABLE `kennel_assignments`
  ADD PRIMARY KEY (`id`),
  ADD KEY `idx_kennel_assignments_active` (`animal_id`,`kennel_id`,`removed_at`),
  ADD KEY `idx_kennel_assignments_animal` (`animal_id`),
  ADD KEY `fk_kennel_assignments_assigned_by_user_id` (`assigned_by_user_id`),
  ADD KEY `fk_kennel_assignments_kennel_id` (`kennel_id`);

--
-- Tablo için indeksler `medical_treatments`
--
ALTER TABLE `medical_treatments`
  ADD PRIMARY KEY (`id`),
  ADD KEY `idx_medical_treatments_status` (`status`),
  ADD KEY `idx_medical_treatments_animal` (`animal_id`),
  ADD KEY `fk_medical_treatments_veterinarian_user_id` (`veterinarian_user_id`);

--
-- Tablo için indeksler `ministry_sync_logs`
--
ALTER TABLE `ministry_sync_logs`
  ADD PRIMARY KEY (`id`),
  ADD KEY `idx_sync_logs_queue` (`queue_id`);

--
-- Tablo için indeksler `ministry_sync_queue`
--
ALTER TABLE `ministry_sync_queue`
  ADD PRIMARY KEY (`id`),
  ADD KEY `idx_sync_queue_entity` (`entity_name`,`entity_id`),
  ADD KEY `idx_sync_queue_status` (`status`);

--
-- Tablo için indeksler `parasite_treatments`
--
ALTER TABLE `parasite_treatments`
  ADD PRIMARY KEY (`id`),
  ADD KEY `idx_parasite_treatments_next_due` (`next_due_date`),
  ADD KEY `idx_parasite_treatments_animal` (`animal_id`),
  ADD KEY `fk_parasite_treatments_applied_by_user_id` (`applied_by_user_id`);

--
-- Tablo için indeksler `quarantine_records`
--
ALTER TABLE `quarantine_records`
  ADD PRIMARY KEY (`id`),
  ADD KEY `idx_quarantine_records_status` (`status`),
  ADD KEY `idx_quarantine_records_animal` (`animal_id`),
  ADD KEY `fk_quarantine_records_veterinarian_user_id` (`veterinarian_user_id`);

--
-- Tablo için indeksler `roles`
--
ALTER TABLE `roles`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `uq_roles_name` (`name`);

--
-- Tablo için indeksler `schema_migrations`
--
ALTER TABLE `schema_migrations`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `uq_schema_migrations_version` (`version`);

--
-- Tablo için indeksler `shelters`
--
ALTER TABLE `shelters`
  ADD PRIMARY KEY (`id`);

--
-- Tablo için indeksler `shelter_sections`
--
ALTER TABLE `shelter_sections`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `uq_shelter_sections_shelter_id_name` (`shelter_id`,`name`);

--
-- Tablo için indeksler `species`
--
ALTER TABLE `species`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `uq_species_name` (`name`);

--
-- Tablo için indeksler `sterilizations`
--
ALTER TABLE `sterilizations`
  ADD PRIMARY KEY (`id`),
  ADD KEY `idx_sterilizations_animal` (`animal_id`);

--
-- Tablo için indeksler `users`
--
ALTER TABLE `users`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `uq_users_username` (`username`),
  ADD KEY `idx_users_active` (`is_active`,`deleted_at`);

--
-- Tablo için indeksler `user_roles`
--
ALTER TABLE `user_roles`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `uq_user_roles_user_id_role_id` (`user_id`,`role_id`),
  ADD KEY `fk_user_roles_role_id` (`role_id`);

--
-- Tablo için indeksler `vaccinations`
--
ALTER TABLE `vaccinations`
  ADD PRIMARY KEY (`id`),
  ADD KEY `idx_vaccinations_next_due` (`next_due_date`),
  ADD KEY `idx_vaccinations_animal` (`animal_id`),
  ADD KEY `fk_vaccinations_veterinarian_user_id` (`veterinarian_user_id`);

--
-- Tablo için indeksler `vaccines`
--
ALTER TABLE `vaccines`
  ADD PRIMARY KEY (`id`),
  ADD KEY `fk_vaccines_animal_id` (`animal_id`);

--
-- Tablo için indeksler `volunteers`
--
ALTER TABLE `volunteers`
  ADD PRIMARY KEY (`id`);

--
-- Dökümü yapılmış tablolar için AUTO_INCREMENT değeri
--

--
-- Tablo için AUTO_INCREMENT değeri `adopters`
--
ALTER TABLE `adopters`
  MODIFY `id` bigint UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=8;

--
-- Tablo için AUTO_INCREMENT değeri `adoption_applications`
--
ALTER TABLE `adoption_applications`
  MODIFY `id` bigint UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=7;

--
-- Tablo için AUTO_INCREMENT değeri `adoption_deliveries`
--
ALTER TABLE `adoption_deliveries`
  MODIFY `id` bigint UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- Tablo için AUTO_INCREMENT değeri `adoption_followups`
--
ALTER TABLE `adoption_followups`
  MODIFY `id` bigint UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- Tablo için AUTO_INCREMENT değeri `ajanda_notlari`
--
ALTER TABLE `ajanda_notlari`
  MODIFY `id` bigint UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=5;

--
-- Tablo için AUTO_INCREMENT değeri `animals`
--
ALTER TABLE `animals`
  MODIFY `id` bigint UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=20;

--
-- Tablo için AUTO_INCREMENT değeri `animal_documents`
--
ALTER TABLE `animal_documents`
  MODIFY `id` bigint UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- Tablo için AUTO_INCREMENT değeri `animal_intakes`
--
ALTER TABLE `animal_intakes`
  MODIFY `id` bigint UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- Tablo için AUTO_INCREMENT değeri `animal_photos`
--
ALTER TABLE `animal_photos`
  MODIFY `id` bigint UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- Tablo için AUTO_INCREMENT değeri `app_settings`
--
ALTER TABLE `app_settings`
  MODIFY `id` bigint UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=9;

--
-- Tablo için AUTO_INCREMENT değeri `asi_tanimlari`
--
ALTER TABLE `asi_tanimlari`
  MODIFY `id` bigint UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=43;

--
-- Tablo için AUTO_INCREMENT değeri `audit_logs`
--
ALTER TABLE `audit_logs`
  MODIFY `id` bigint UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- Tablo için AUTO_INCREMENT değeri `breeds`
--
ALTER TABLE `breeds`
  MODIFY `id` bigint UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=21;

--
-- Tablo için AUTO_INCREMENT değeri `complaints`
--
ALTER TABLE `complaints`
  MODIFY `id` bigint UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=6;

--
-- Tablo için AUTO_INCREMENT değeri `complaint_photos`
--
ALTER TABLE `complaint_photos`
  MODIFY `id` bigint UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- Tablo için AUTO_INCREMENT değeri `donations`
--
ALTER TABLE `donations`
  MODIFY `id` bigint UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- Tablo için AUTO_INCREMENT değeri `external_id_mappings`
--
ALTER TABLE `external_id_mappings`
  MODIFY `id` bigint UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- Tablo için AUTO_INCREMENT değeri `external_systems`
--
ALTER TABLE `external_systems`
  MODIFY `id` bigint UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=3;

--
-- Tablo için AUTO_INCREMENT değeri `field_operations`
--
ALTER TABLE `field_operations`
  MODIFY `id` bigint UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=16;

--
-- Tablo için AUTO_INCREMENT değeri `hastalik_tanimlari`
--
ALTER TABLE `hastalik_tanimlari`
  MODIFY `id` bigint UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=35;

--
-- Tablo için AUTO_INCREMENT değeri `health_examinations`
--
ALTER TABLE `health_examinations`
  MODIFY `id` bigint UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=3;

--
-- Tablo için AUTO_INCREMENT değeri `integration_conflicts`
--
ALTER TABLE `integration_conflicts`
  MODIFY `id` bigint UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- Tablo için AUTO_INCREMENT değeri `inventory_items`
--
ALTER TABLE `inventory_items`
  MODIFY `id` bigint UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=6;

--
-- Tablo için AUTO_INCREMENT değeri `inventory_movements`
--
ALTER TABLE `inventory_movements`
  MODIFY `id` bigint UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- Tablo için AUTO_INCREMENT değeri `irklar`
--
ALTER TABLE `irklar`
  MODIFY `id` bigint UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=156;

--
-- Tablo için AUTO_INCREMENT değeri `kennels`
--
ALTER TABLE `kennels`
  MODIFY `id` bigint UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=11;

--
-- Tablo için AUTO_INCREMENT değeri `kennel_assignments`
--
ALTER TABLE `kennel_assignments`
  MODIFY `id` bigint UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- Tablo için AUTO_INCREMENT değeri `medical_treatments`
--
ALTER TABLE `medical_treatments`
  MODIFY `id` bigint UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- Tablo için AUTO_INCREMENT değeri `ministry_sync_logs`
--
ALTER TABLE `ministry_sync_logs`
  MODIFY `id` bigint UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- Tablo için AUTO_INCREMENT değeri `ministry_sync_queue`
--
ALTER TABLE `ministry_sync_queue`
  MODIFY `id` bigint UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- Tablo için AUTO_INCREMENT değeri `parasite_treatments`
--
ALTER TABLE `parasite_treatments`
  MODIFY `id` bigint UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- Tablo için AUTO_INCREMENT değeri `quarantine_records`
--
ALTER TABLE `quarantine_records`
  MODIFY `id` bigint UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- Tablo için AUTO_INCREMENT değeri `roles`
--
ALTER TABLE `roles`
  MODIFY `id` bigint UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=7;

--
-- Tablo için AUTO_INCREMENT değeri `schema_migrations`
--
ALTER TABLE `schema_migrations`
  MODIFY `id` bigint UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=2;

--
-- Tablo için AUTO_INCREMENT değeri `shelters`
--
ALTER TABLE `shelters`
  MODIFY `id` bigint UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=2;

--
-- Tablo için AUTO_INCREMENT değeri `shelter_sections`
--
ALTER TABLE `shelter_sections`
  MODIFY `id` bigint UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=6;

--
-- Tablo için AUTO_INCREMENT değeri `species`
--
ALTER TABLE `species`
  MODIFY `id` bigint UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=6;

--
-- Tablo için AUTO_INCREMENT değeri `sterilizations`
--
ALTER TABLE `sterilizations`
  MODIFY `id` bigint UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=5;

--
-- Tablo için AUTO_INCREMENT değeri `users`
--
ALTER TABLE `users`
  MODIFY `id` bigint UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=10;

--
-- Tablo için AUTO_INCREMENT değeri `user_roles`
--
ALTER TABLE `user_roles`
  MODIFY `id` bigint UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=4;

--
-- Tablo için AUTO_INCREMENT değeri `vaccinations`
--
ALTER TABLE `vaccinations`
  MODIFY `id` bigint UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=2;

--
-- Tablo için AUTO_INCREMENT değeri `vaccines`
--
ALTER TABLE `vaccines`
  MODIFY `id` bigint UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=8;

--
-- Tablo için AUTO_INCREMENT değeri `volunteers`
--
ALTER TABLE `volunteers`
  MODIFY `id` bigint UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=2;

-- --------------------------------------------------------

--
-- Görünüm yapısı `v_adoption_followups_due`
--
DROP TABLE IF EXISTS `v_adoption_followups_due`;

CREATE ALGORITHM=UNDEFINED DEFINER=`root`@`localhost` SQL SECURITY INVOKER VIEW `v_adoption_followups_due`  AS SELECT `f`.`id` AS `id`, `a`.`local_code` AS `local_code`, `a`.`name` AS `animal_name`, `ad`.`full_name` AS `adopter_name`, `ad`.`phone` AS `adopter_phone`, `f`.`planned_date` AS `planned_date`, `f`.`actual_date` AS `actual_date`, `f`.`followup_type` AS `followup_type`, `f`.`result` AS `result`, (case when ((`f`.`actual_date` is null) and (cast(`f`.`planned_date` as date) < curdate())) then 'GECIKTI' when ((`f`.`actual_date` is null) and (cast(`f`.`planned_date` as date) <= (curdate() + interval 7 day))) then 'YAKLASIYOR' else 'PLANLI' end) AS `due_status` FROM (((`adoption_followups` `f` join `adoption_applications` `aa` on((`aa`.`id` = `f`.`adoption_application_id`))) join `animals` `a` on((`a`.`id` = `aa`.`animal_id`))) join `adopters` `ad` on((`ad`.`id` = `aa`.`adopter_id`))) WHERE ((`f`.`deleted_at` is null) AND (`f`.`result` in ('PLANLANDI','TAKIP_DEVAM'))) ;

-- --------------------------------------------------------

--
-- Görünüm yapısı `v_animal_full`
--
DROP TABLE IF EXISTS `v_animal_full`;

CREATE ALGORITHM=UNDEFINED DEFINER=`root`@`localhost` SQL SECURITY INVOKER VIEW `v_animal_full`  AS SELECT `a`.`id` AS `id`, `a`.`local_code` AS `local_code`, `a`.`ministry_animal_id` AS `ministry_animal_id`, `a`.`microchip_no` AS `microchip_no`, `s`.`name` AS `species_name`, `b`.`name` AS `breed_name`, `a`.`name` AS `name`, `a`.`sex` AS `sex`, `a`.`birth_date` AS `birth_date`, `a`.`estimated_age_text` AS `estimated_age_text`, `a`.`color` AS `color`, `a`.`weight_kg` AS `weight_kg`, `a`.`main_status` AS `main_status`, `a`.`health_status` AS `health_status`, `a`.`sterilization_status` AS `sterilization_status`, `a`.`adoption_status` AS `adoption_status`, `a`.`risk_level` AS `risk_level`, `sh`.`name` AS `shelter_name`, `ss`.`name` AS `section_name`, `k`.`code` AS `kennel_code`, `k`.`name` AS `kennel_name`, `a`.`intake_date` AS `intake_date`, `a`.`ministry_sync_status` AS `ministry_sync_status`, `a`.`created_at` AS `created_at`, `a`.`updated_at` AS `updated_at` FROM (((((`animals` `a` join `species` `s` on((`s`.`id` = `a`.`species_id`))) left join `breeds` `b` on((`b`.`id` = `a`.`breed_id`))) left join `kennels` `k` on((`k`.`id` = `a`.`current_kennel_id`))) left join `shelter_sections` `ss` on((`ss`.`id` = `k`.`section_id`))) left join `shelters` `sh` on((`sh`.`id` = `k`.`shelter_id`))) WHERE (`a`.`deleted_at` is null) ;

-- --------------------------------------------------------

--
-- Görünüm yapısı `v_dashboard_counts`
--
DROP TABLE IF EXISTS `v_dashboard_counts`;

CREATE ALGORITHM=UNDEFINED DEFINER=`root`@`localhost` SQL SECURITY INVOKER VIEW `v_dashboard_counts`  AS SELECT 'TOPLAM_AKTIF_HAYVAN' AS `metric_key`, count(0) AS `metric_value` FROM `animals` WHERE ((`animals`.`deleted_at` is null) AND (`animals`.`main_status` in ('BARINAKTA','KARANTINADA','TEDAVIDE','GOZLEMDE','SAHIPLENDIRMEYE_HAZIR')))union all select 'BUGUN_GELEN_HAYVAN' AS `BUGUN_GELEN_HAYVAN`,count(0) AS `COUNT(*)` from `animals` where ((`animals`.`deleted_at` is null) and (cast(`animals`.`intake_date` as date) = curdate())) union all select 'KARANTINADA' AS `KARANTINADA`,count(0) AS `COUNT(*)` from `animals` where ((`animals`.`deleted_at` is null) and (`animals`.`main_status` = 'KARANTINADA')) union all select 'TEDAVIDE' AS `TEDAVIDE`,count(0) AS `COUNT(*)` from `animals` where ((`animals`.`deleted_at` is null) and (`animals`.`main_status` = 'TEDAVIDE')) union all select 'SAHIPLENDIRMEYE_HAZIR' AS `SAHIPLENDIRMEYE_HAZIR`,count(0) AS `COUNT(*)` from `animals` where ((`animals`.`deleted_at` is null) and (`animals`.`main_status` = 'SAHIPLENDIRMEYE_HAZIR')) union all select 'BEKLEYEN_IHBAR' AS `BEKLEYEN_IHBAR`,count(0) AS `COUNT(*)` from `complaints` where ((`complaints`.`deleted_at` is null) and (`complaints`.`status` in ('YENI','EKIBE_ATANDI','SAHADA'))) union all select 'BAKANLIK_GONDERIM_BEKLEYEN' AS `BAKANLIK_GONDERIM_BEKLEYEN`,count(0) AS `COUNT(*)` from `ministry_sync_queue` where (`ministry_sync_queue`.`status` = 'PENDING') union all select 'BAKANLIK_HATA' AS `BAKANLIK_HATA`,count(0) AS `COUNT(*)` from `ministry_sync_queue` where (`ministry_sync_queue`.`status` = 'FAILED')  ;

-- --------------------------------------------------------

--
-- Görünüm yapısı `v_inventory_low_stock`
--
DROP TABLE IF EXISTS `v_inventory_low_stock`;

CREATE ALGORITHM=UNDEFINED DEFINER=`root`@`localhost` SQL SECURITY INVOKER VIEW `v_inventory_low_stock`  AS SELECT `inventory_items`.`id` AS `id`, `inventory_items`.`name` AS `name`, `inventory_items`.`item_type` AS `item_type`, `inventory_items`.`unit` AS `unit`, `inventory_items`.`minimum_stock` AS `minimum_stock`, `inventory_items`.`current_stock` AS `current_stock`, (case when (`inventory_items`.`current_stock` <= 0) then 'STOK_YOK' when (`inventory_items`.`current_stock` < `inventory_items`.`minimum_stock`) then 'KRITIK' else 'UYGUN' end) AS `stock_status` FROM `inventory_items` WHERE ((`inventory_items`.`deleted_at` is null) AND (`inventory_items`.`is_active` = 1) AND (`inventory_items`.`current_stock` < `inventory_items`.`minimum_stock`)) ;

-- --------------------------------------------------------

--
-- Görünüm yapısı `v_kennel_occupancy`
--
DROP TABLE IF EXISTS `v_kennel_occupancy`;

CREATE ALGORITHM=UNDEFINED DEFINER=`root`@`localhost` SQL SECURITY INVOKER VIEW `v_kennel_occupancy`  AS SELECT `k`.`id` AS `kennel_id`, `sh`.`name` AS `shelter_name`, `ss`.`name` AS `section_name`, `k`.`code` AS `kennel_code`, `k`.`name` AS `kennel_name`, `k`.`capacity` AS `capacity`, `k`.`current_status` AS `current_status`, count(`a`.`id`) AS `active_animal_count`, (case when (`k`.`capacity` = 0) then 0 else round(((count(`a`.`id`) * 100.0) / `k`.`capacity`),2) end) AS `occupancy_percent`, (case when (`k`.`current_status` <> 'AKTIF') then 'KULLANILAMAZ' when (count(`a`.`id`) >= `k`.`capacity`) then 'DOLU' when ((`k`.`capacity` > 0) and (((count(`a`.`id`) * 100.0) / `k`.`capacity`) >= 80)) then 'DOLMAYA_YAKIN' else 'UYGUN' end) AS `occupancy_status` FROM (((`kennels` `k` join `shelters` `sh` on((`sh`.`id` = `k`.`shelter_id`))) join `shelter_sections` `ss` on((`ss`.`id` = `k`.`section_id`))) left join `animals` `a` on(((`a`.`current_kennel_id` = `k`.`id`) and (`a`.`deleted_at` is null) and (`a`.`main_status` in ('BARINAKTA','KARANTINADA','TEDAVIDE','GOZLEMDE','SAHIPLENDIRMEYE_HAZIR'))))) WHERE (`k`.`deleted_at` is null) GROUP BY `k`.`id`, `sh`.`name`, `ss`.`name`, `k`.`code`, `k`.`name`, `k`.`capacity`, `k`.`current_status` ;

-- --------------------------------------------------------

--
-- Görünüm yapısı `v_ministry_queue_summary`
--
DROP TABLE IF EXISTS `v_ministry_queue_summary`;

CREATE ALGORITHM=UNDEFINED DEFINER=`root`@`localhost` SQL SECURITY INVOKER VIEW `v_ministry_queue_summary`  AS SELECT `ministry_sync_queue`.`status` AS `status`, count(0) AS `record_count`, min(`ministry_sync_queue`.`created_at`) AS `oldest_created_at`, max(`ministry_sync_queue`.`created_at`) AS `newest_created_at` FROM `ministry_sync_queue` GROUP BY `ministry_sync_queue`.`status` ;

-- --------------------------------------------------------

--
-- Görünüm yapısı `v_vaccinations_due`
--
DROP TABLE IF EXISTS `v_vaccinations_due`;

CREATE ALGORITHM=UNDEFINED DEFINER=`root`@`localhost` SQL SECURITY INVOKER VIEW `v_vaccinations_due`  AS SELECT `v`.`id` AS `id`, `a`.`local_code` AS `local_code`, `a`.`name` AS `animal_name`, `s`.`name` AS `species_name`, `v`.`vaccine_name` AS `vaccine_name`, `v`.`vaccine_type` AS `vaccine_type`, `v`.`applied_date` AS `applied_date`, `v`.`next_due_date` AS `next_due_date`, (case when (cast(`v`.`next_due_date` as date) < curdate()) then 'GECIKTI' when (cast(`v`.`next_due_date` as date) <= (curdate() + interval 7 day)) then 'YAKLASIYOR' else 'PLANLI' end) AS `due_status` FROM ((`vaccinations` `v` join `animals` `a` on((`a`.`id` = `v`.`animal_id`))) join `species` `s` on((`s`.`id` = `a`.`species_id`))) WHERE ((`v`.`deleted_at` is null) AND (`a`.`deleted_at` is null) AND (`v`.`next_due_date` is not null)) ;

--
-- Dökümü yapılmış tablolar için kısıtlamalar
--

--
-- Tablo kısıtlamaları `adoption_applications`
--
ALTER TABLE `adoption_applications`
  ADD CONSTRAINT `fk_adoption_applications_adopter_id` FOREIGN KEY (`adopter_id`) REFERENCES `adopters` (`id`) ON DELETE RESTRICT ON UPDATE RESTRICT,
  ADD CONSTRAINT `fk_adoption_applications_animal_id` FOREIGN KEY (`animal_id`) REFERENCES `animals` (`id`) ON DELETE RESTRICT ON UPDATE RESTRICT,
  ADD CONSTRAINT `fk_adoption_applications_vet_approval_user_id` FOREIGN KEY (`vet_approval_user_id`) REFERENCES `users` (`id`) ON DELETE SET NULL ON UPDATE RESTRICT;

--
-- Tablo kısıtlamaları `adoption_deliveries`
--
ALTER TABLE `adoption_deliveries`
  ADD CONSTRAINT `fk_adoption_deliveries_adoption_application_id` FOREIGN KEY (`adoption_application_id`) REFERENCES `adoption_applications` (`id`) ON DELETE CASCADE ON UPDATE RESTRICT,
  ADD CONSTRAINT `fk_adoption_deliveries_delivered_by_user_id` FOREIGN KEY (`delivered_by_user_id`) REFERENCES `users` (`id`) ON DELETE SET NULL ON UPDATE RESTRICT;

--
-- Tablo kısıtlamaları `adoption_followups`
--
ALTER TABLE `adoption_followups`
  ADD CONSTRAINT `fk_adoption_followups_adoption_application_id` FOREIGN KEY (`adoption_application_id`) REFERENCES `adoption_applications` (`id`) ON DELETE CASCADE ON UPDATE RESTRICT,
  ADD CONSTRAINT `fk_adoption_followups_created_by_user_id` FOREIGN KEY (`created_by_user_id`) REFERENCES `users` (`id`) ON DELETE SET NULL ON UPDATE RESTRICT;

--
-- Tablo kısıtlamaları `animals`
--
ALTER TABLE `animals`
  ADD CONSTRAINT `fk_animals_breed_id` FOREIGN KEY (`breed_id`) REFERENCES `breeds` (`id`) ON DELETE SET NULL ON UPDATE RESTRICT,
  ADD CONSTRAINT `fk_animals_current_kennel_id` FOREIGN KEY (`current_kennel_id`) REFERENCES `kennels` (`id`) ON DELETE SET NULL ON UPDATE RESTRICT,
  ADD CONSTRAINT `fk_animals_species_id` FOREIGN KEY (`species_id`) REFERENCES `species` (`id`) ON DELETE RESTRICT ON UPDATE RESTRICT;

--
-- Tablo kısıtlamaları `animal_documents`
--
ALTER TABLE `animal_documents`
  ADD CONSTRAINT `fk_animal_documents_animal_id` FOREIGN KEY (`animal_id`) REFERENCES `animals` (`id`) ON DELETE CASCADE ON UPDATE RESTRICT,
  ADD CONSTRAINT `fk_animal_documents_uploaded_by_user_id` FOREIGN KEY (`uploaded_by_user_id`) REFERENCES `users` (`id`) ON DELETE SET NULL ON UPDATE RESTRICT;

--
-- Tablo kısıtlamaları `animal_intakes`
--
ALTER TABLE `animal_intakes`
  ADD CONSTRAINT `fk_animal_intakes_animal_id` FOREIGN KEY (`animal_id`) REFERENCES `animals` (`id`) ON DELETE CASCADE ON UPDATE RESTRICT,
  ADD CONSTRAINT `fk_animal_intakes_complaint_id` FOREIGN KEY (`complaint_id`) REFERENCES `complaints` (`id`) ON DELETE SET NULL ON UPDATE RESTRICT,
  ADD CONSTRAINT `fk_animal_intakes_created_by_user_id` FOREIGN KEY (`created_by_user_id`) REFERENCES `users` (`id`) ON DELETE SET NULL ON UPDATE RESTRICT;

--
-- Tablo kısıtlamaları `animal_photos`
--
ALTER TABLE `animal_photos`
  ADD CONSTRAINT `fk_animal_photos_animal_id` FOREIGN KEY (`animal_id`) REFERENCES `animals` (`id`) ON DELETE CASCADE ON UPDATE RESTRICT,
  ADD CONSTRAINT `fk_animal_photos_uploaded_by_user_id` FOREIGN KEY (`uploaded_by_user_id`) REFERENCES `users` (`id`) ON DELETE SET NULL ON UPDATE RESTRICT;

--
-- Tablo kısıtlamaları `audit_logs`
--
ALTER TABLE `audit_logs`
  ADD CONSTRAINT `fk_audit_logs_user_id` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE SET NULL ON UPDATE RESTRICT;

--
-- Tablo kısıtlamaları `breeds`
--
ALTER TABLE `breeds`
  ADD CONSTRAINT `fk_breeds_species_id` FOREIGN KEY (`species_id`) REFERENCES `species` (`id`) ON DELETE RESTRICT ON UPDATE RESTRICT;

--
-- Tablo kısıtlamaları `complaints`
--
ALTER TABLE `complaints`
  ADD CONSTRAINT `fk_complaints_assigned_team_user_id` FOREIGN KEY (`assigned_team_user_id`) REFERENCES `users` (`id`) ON DELETE SET NULL ON UPDATE RESTRICT;

--
-- Tablo kısıtlamaları `complaint_photos`
--
ALTER TABLE `complaint_photos`
  ADD CONSTRAINT `fk_complaint_photos_complaint_id` FOREIGN KEY (`complaint_id`) REFERENCES `complaints` (`id`) ON DELETE CASCADE ON UPDATE RESTRICT,
  ADD CONSTRAINT `fk_complaint_photos_uploaded_by_user_id` FOREIGN KEY (`uploaded_by_user_id`) REFERENCES `users` (`id`) ON DELETE SET NULL ON UPDATE RESTRICT;

--
-- Tablo kısıtlamaları `donations`
--
ALTER TABLE `donations`
  ADD CONSTRAINT `fk_donations_received_by_user_id` FOREIGN KEY (`received_by_user_id`) REFERENCES `users` (`id`) ON DELETE SET NULL ON UPDATE RESTRICT;

--
-- Tablo kısıtlamaları `external_id_mappings`
--
ALTER TABLE `external_id_mappings`
  ADD CONSTRAINT `fk_external_id_mappings_external_system_id` FOREIGN KEY (`external_system_id`) REFERENCES `external_systems` (`id`) ON DELETE CASCADE ON UPDATE RESTRICT;

--
-- Tablo kısıtlamaları `field_operations`
--
ALTER TABLE `field_operations`
  ADD CONSTRAINT `fk_field_operations_animal_id` FOREIGN KEY (`animal_id`) REFERENCES `animals` (`id`) ON DELETE SET NULL ON UPDATE RESTRICT,
  ADD CONSTRAINT `fk_field_operations_complaint_id` FOREIGN KEY (`complaint_id`) REFERENCES `complaints` (`id`) ON DELETE SET NULL ON UPDATE RESTRICT,
  ADD CONSTRAINT `fk_field_operations_team_user_id` FOREIGN KEY (`team_user_id`) REFERENCES `users` (`id`) ON DELETE SET NULL ON UPDATE RESTRICT;

--
-- Tablo kısıtlamaları `health_examinations`
--
ALTER TABLE `health_examinations`
  ADD CONSTRAINT `fk_health_examinations_animal_id` FOREIGN KEY (`animal_id`) REFERENCES `animals` (`id`) ON DELETE CASCADE ON UPDATE RESTRICT,
  ADD CONSTRAINT `fk_health_examinations_veterinarian_user_id` FOREIGN KEY (`veterinarian_user_id`) REFERENCES `users` (`id`) ON DELETE SET NULL ON UPDATE RESTRICT;

--
-- Tablo kısıtlamaları `integration_conflicts`
--
ALTER TABLE `integration_conflicts`
  ADD CONSTRAINT `fk_integration_conflicts_resolved_by_user_id` FOREIGN KEY (`resolved_by_user_id`) REFERENCES `users` (`id`) ON DELETE SET NULL ON UPDATE RESTRICT;

--
-- Tablo kısıtlamaları `inventory_movements`
--
ALTER TABLE `inventory_movements`
  ADD CONSTRAINT `fk_inventory_movements_created_by_user_id` FOREIGN KEY (`created_by_user_id`) REFERENCES `users` (`id`) ON DELETE SET NULL ON UPDATE RESTRICT,
  ADD CONSTRAINT `fk_inventory_movements_item_id` FOREIGN KEY (`item_id`) REFERENCES `inventory_items` (`id`) ON DELETE RESTRICT ON UPDATE RESTRICT,
  ADD CONSTRAINT `fk_inventory_movements_related_animal_id` FOREIGN KEY (`related_animal_id`) REFERENCES `animals` (`id`) ON DELETE SET NULL ON UPDATE RESTRICT;

--
-- Tablo kısıtlamaları `kennels`
--
ALTER TABLE `kennels`
  ADD CONSTRAINT `fk_kennels_section_id` FOREIGN KEY (`section_id`) REFERENCES `shelter_sections` (`id`) ON DELETE RESTRICT ON UPDATE RESTRICT,
  ADD CONSTRAINT `fk_kennels_shelter_id` FOREIGN KEY (`shelter_id`) REFERENCES `shelters` (`id`) ON DELETE RESTRICT ON UPDATE RESTRICT;

--
-- Tablo kısıtlamaları `kennel_assignments`
--
ALTER TABLE `kennel_assignments`
  ADD CONSTRAINT `fk_kennel_assignments_animal_id` FOREIGN KEY (`animal_id`) REFERENCES `animals` (`id`) ON DELETE CASCADE ON UPDATE RESTRICT,
  ADD CONSTRAINT `fk_kennel_assignments_assigned_by_user_id` FOREIGN KEY (`assigned_by_user_id`) REFERENCES `users` (`id`) ON DELETE SET NULL ON UPDATE RESTRICT,
  ADD CONSTRAINT `fk_kennel_assignments_kennel_id` FOREIGN KEY (`kennel_id`) REFERENCES `kennels` (`id`) ON DELETE RESTRICT ON UPDATE RESTRICT;

--
-- Tablo kısıtlamaları `medical_treatments`
--
ALTER TABLE `medical_treatments`
  ADD CONSTRAINT `fk_medical_treatments_animal_id` FOREIGN KEY (`animal_id`) REFERENCES `animals` (`id`) ON DELETE CASCADE ON UPDATE RESTRICT,
  ADD CONSTRAINT `fk_medical_treatments_veterinarian_user_id` FOREIGN KEY (`veterinarian_user_id`) REFERENCES `users` (`id`) ON DELETE SET NULL ON UPDATE RESTRICT;

--
-- Tablo kısıtlamaları `ministry_sync_logs`
--
ALTER TABLE `ministry_sync_logs`
  ADD CONSTRAINT `fk_ministry_sync_logs_queue_id` FOREIGN KEY (`queue_id`) REFERENCES `ministry_sync_queue` (`id`) ON DELETE SET NULL ON UPDATE RESTRICT;

--
-- Tablo kısıtlamaları `parasite_treatments`
--
ALTER TABLE `parasite_treatments`
  ADD CONSTRAINT `fk_parasite_treatments_animal_id` FOREIGN KEY (`animal_id`) REFERENCES `animals` (`id`) ON DELETE CASCADE ON UPDATE RESTRICT,
  ADD CONSTRAINT `fk_parasite_treatments_applied_by_user_id` FOREIGN KEY (`applied_by_user_id`) REFERENCES `users` (`id`) ON DELETE SET NULL ON UPDATE RESTRICT;

--
-- Tablo kısıtlamaları `quarantine_records`
--
ALTER TABLE `quarantine_records`
  ADD CONSTRAINT `fk_quarantine_records_animal_id` FOREIGN KEY (`animal_id`) REFERENCES `animals` (`id`) ON DELETE CASCADE ON UPDATE RESTRICT,
  ADD CONSTRAINT `fk_quarantine_records_veterinarian_user_id` FOREIGN KEY (`veterinarian_user_id`) REFERENCES `users` (`id`) ON DELETE SET NULL ON UPDATE RESTRICT;

--
-- Tablo kısıtlamaları `shelter_sections`
--
ALTER TABLE `shelter_sections`
  ADD CONSTRAINT `fk_shelter_sections_shelter_id` FOREIGN KEY (`shelter_id`) REFERENCES `shelters` (`id`) ON DELETE RESTRICT ON UPDATE RESTRICT;

--
-- Tablo kısıtlamaları `sterilizations`
--
ALTER TABLE `sterilizations`
  ADD CONSTRAINT `fk_sterilizations_animal_id` FOREIGN KEY (`animal_id`) REFERENCES `animals` (`id`) ON DELETE CASCADE;

--
-- Tablo kısıtlamaları `user_roles`
--
ALTER TABLE `user_roles`
  ADD CONSTRAINT `fk_user_roles_role_id` FOREIGN KEY (`role_id`) REFERENCES `roles` (`id`) ON DELETE CASCADE ON UPDATE RESTRICT,
  ADD CONSTRAINT `fk_user_roles_user_id` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE ON UPDATE RESTRICT;

--
-- Tablo kısıtlamaları `vaccinations`
--
ALTER TABLE `vaccinations`
  ADD CONSTRAINT `fk_vaccinations_animal_id` FOREIGN KEY (`animal_id`) REFERENCES `animals` (`id`) ON DELETE CASCADE ON UPDATE RESTRICT,
  ADD CONSTRAINT `fk_vaccinations_veterinarian_user_id` FOREIGN KEY (`veterinarian_user_id`) REFERENCES `users` (`id`) ON DELETE SET NULL ON UPDATE RESTRICT;

--
-- Tablo kısıtlamaları `vaccines`
--
ALTER TABLE `vaccines`
  ADD CONSTRAINT `fk_vaccines_animal_id` FOREIGN KEY (`animal_id`) REFERENCES `animals` (`id`) ON DELETE CASCADE;
COMMIT;

/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
