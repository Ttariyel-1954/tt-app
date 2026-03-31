-- ═══════════════════════════════════════════════════════════════
-- TƏMİR-TİKİNTİ İDARƏSİ — TAM BAZA DATA (Böyük versiya)
-- 73 region, 12 bina növü, 40 material, 25+ bina, podratçılar
-- Serverdə icra edin: sudo -u postgres psql -d temir_tikinti_db -f seed_full.sql
-- ═══════════════════════════════════════════════════════════════

BEGIN;

-- ═══════════════════════════════════════════════════════════════
-- 1. REGIONLAR — 73 region (Bakı rayonları daxil!)
-- ═══════════════════════════════════════════════════════════════
DELETE FROM regions;
ALTER SEQUENCE IF EXISTS regions_id_seq RESTART WITH 1;

INSERT INTO regions (name, region_type, iqtisadi_zone) VALUES
-- Bakı şəhəri
('Bakı (mərkəz)', 'paytaxt', 'Bakı'),
-- Bakı rayonları (11 rayon)
('Binəqədi', 'baki_rayonu', 'Bakı'),
('Xətai', 'baki_rayonu', 'Bakı'),
('Nəsimi', 'baki_rayonu', 'Bakı'),
('Nizami', 'baki_rayonu', 'Bakı'),
('Sabunçu', 'baki_rayonu', 'Bakı'),
('Səbail', 'baki_rayonu', 'Bakı'),
('Suraxanı', 'baki_rayonu', 'Bakı'),
('Yasamal', 'baki_rayonu', 'Bakı'),
('Pirallahı', 'baki_rayonu', 'Bakı'),
('Xəzər', 'baki_rayonu', 'Bakı'),
('Qaradağ', 'baki_rayonu', 'Bakı'),
-- Digər şəhərlər
('Sumqayıt', 'şəhər', 'Abşeron'),
('Gəncə', 'şəhər', 'Gəncə-Qazax'),
('Mingəçevir', 'şəhər', 'Aran'),
('Şirvan', 'şəhər', 'Aran'),
('Naxçıvan', 'şəhər', 'Naxçıvan'),
('Şəki', 'şəhər', 'Şəki-Zaqatala'),
('Lənkəran', 'şəhər', 'Lənkəran'),
('Xankəndi', 'şəhər', 'Yuxarı Qarabağ'),
-- Rayonlar (53 rayon)
('Abşeron', 'rayon', 'Abşeron'),
('Ağcabədi', 'rayon', 'Aran'),
('Ağdam', 'rayon', 'Yuxarı Qarabağ'),
('Ağdaş', 'rayon', 'Aran'),
('Ağstafa', 'rayon', 'Gəncə-Qazax'),
('Ağsu', 'rayon', 'Dağlıq Şirvan'),
('Astara', 'rayon', 'Lənkəran'),
('Balakən', 'rayon', 'Şəki-Zaqatala'),
('Bərdə', 'rayon', 'Aran'),
('Beyləqan', 'rayon', 'Aran'),
('Biləsuvar', 'rayon', 'Aran'),
('Cəbrayıl', 'rayon', 'Yuxarı Qarabağ'),
('Cəlilabad', 'rayon', 'Lənkəran'),
('Daşkəsən', 'rayon', 'Gəncə-Qazax'),
('Füzuli', 'rayon', 'Yuxarı Qarabağ'),
('Gədəbəy', 'rayon', 'Gəncə-Qazax'),
('Goranboy', 'rayon', 'Gəncə-Qazax'),
('Göyçay', 'rayon', 'Aran'),
('Göygöl', 'rayon', 'Gəncə-Qazax'),
('Hacıqabul', 'rayon', 'Aran'),
('İmişli', 'rayon', 'Aran'),
('İsmayıllı', 'rayon', 'Dağlıq Şirvan'),
('Kəlbəcər', 'rayon', 'Kəlbəcər-Laçın'),
('Kürdəmir', 'rayon', 'Aran'),
('Laçın', 'rayon', 'Kəlbəcər-Laçın'),
('Lerik', 'rayon', 'Lənkəran'),
('Masallı', 'rayon', 'Lənkəran'),
('Neftçala', 'rayon', 'Aran'),
('Oğuz', 'rayon', 'Şəki-Zaqatala'),
('Qax', 'rayon', 'Şəki-Zaqatala'),
('Qazax', 'rayon', 'Gəncə-Qazax'),
('Qəbələ', 'rayon', 'Şəki-Zaqatala'),
('Qobustan', 'rayon', 'Dağlıq Şirvan'),
('Quba', 'rayon', 'Quba-Xaçmaz'),
('Qubadlı', 'rayon', 'Kəlbəcər-Laçın'),
('Qusar', 'rayon', 'Quba-Xaçmaz'),
('Saatlı', 'rayon', 'Aran'),
('Sabirabad', 'rayon', 'Aran'),
('Salyan', 'rayon', 'Aran'),
('Samux', 'rayon', 'Gəncə-Qazax'),
('Şabran', 'rayon', 'Quba-Xaçmaz'),
('Şamaxı', 'rayon', 'Dağlıq Şirvan'),
('Şəmkir', 'rayon', 'Gəncə-Qazax'),
('Şuşa', 'rayon', 'Yuxarı Qarabağ'),
('Siyəzən', 'rayon', 'Quba-Xaçmaz'),
('Tərtər', 'rayon', 'Aran'),
('Tovuz', 'rayon', 'Gəncə-Qazax'),
('Ucar', 'rayon', 'Aran'),
('Xaçmaz', 'rayon', 'Quba-Xaçmaz'),
('Xızı', 'rayon', 'Abşeron'),
('Xocalı', 'rayon', 'Yuxarı Qarabağ'),
('Xocavənd', 'rayon', 'Yuxarı Qarabağ'),
('Yardımlı', 'rayon', 'Lənkəran'),
('Yevlax', 'rayon', 'Aran'),
('Zaqatala', 'rayon', 'Şəki-Zaqatala'),
('Zəngilan', 'rayon', 'Kəlbəcər-Laçın'),
('Zərdab', 'rayon', 'Aran');

-- ═══════════════════════════════════════════════════════════════
-- 2. BİNA NÖVLƏRİ — 12 növ
-- ═══════════════════════════════════════════════════════════════
DELETE FROM building_types;
ALTER SEQUENCE IF EXISTS building_types_id_seq RESTART WITH 1;

INSERT INTO building_types (name, description) VALUES
('Ümumtəhsil məktəbi', 'I-XI sinif ümumtəhsil müəssisəsi'),
('Lisey', 'Texniki və peşə yönümlü lisey'),
('Gimnaziya', 'Dərinləşdirilmiş təhsil gimnaziyası'),
('Məktəbəqədər (Bağça)', 'Uşaq bağçası və məktəbəqədər müəssisə'),
('Texnikum', 'Orta ixtisas təhsil müəssisəsi'),
('Peşə məktəbi', 'Peşə təhsili müəssisəsi'),
('Universitet', 'Ali təhsil müəssisəsi binası'),
('İnzibati bina', 'Nazirlik və idarə binaları'),
('İdman zalı', 'İdman və olimpiya kompleksləri'),
('Yataqxana', 'Tələbə və şagird yataqxanaları'),
('Kitabxana', 'Təhsil kitabxanası binaları'),
('Laboratoriya', 'Tədqiqat və tədris laboratoriyaları');

-- ═══════════════════════════════════════════════════════════════
-- 3. DEPARTAMENTLƏR — 8 şöbə (mövcudları saxla, yeniləri əlavə et)
-- ═══════════════════════════════════════════════════════════════
DELETE FROM departamentler;

INSERT INTO departamentler (ad, kod, tesvir, aktiv) VALUES
('Rəhbərlik', 'REH', 'İdarənin rəhbərliyi', true),
('Tikinti Şöbəsi', 'TIK', 'Tikinti-təmir layihələrinin idarə edilməsi', true),
('Maliyyə Şöbəsi', 'MAL', 'Büdcə, ödəniş, maliyyə hesabatları', true),
('Kadrlar Şöbəsi', 'KAD', 'İşçi idarəetməsi, kadr uçotu', true),
('Material-Texniki Təminat', 'MTT', 'Material alışı, anbar idarəetməsi', true),
('İT Şöbəsi', 'IT', 'İnformasiya texnologiyaları', true),
('Hüquq Şöbəsi', 'HUQ', 'Müqavilələr, tender, hüquqi məsələlər', true),
('Keyfiyyət Nəzarəti', 'KEY', 'Tikinti keyfiyyətinin yoxlanması', true);

-- ═══════════════════════════════════════════════════════════════
-- 4. MATERIALLAR — 40 material (tam katalog)
-- ═══════════════════════════════════════════════════════════════
DELETE FROM materiallar;

INSERT INTO materiallar (ad, kod, kateqoriya, olcu_vahidi, vahid_qiymeti, min_ehtiyat, cari_miqdar) VALUES
-- Bağlayıcı materiallar
('Sement M400', 'SEM-400', 'Bağlayıcı', 'ton', 95.00, 10, 45),
('Sement M500', 'SEM-500', 'Bağlayıcı', 'ton', 115.00, 5, 22),
('Əhəng', 'EHN-01', 'Bağlayıcı', 'ton', 65.00, 5, 18),
('Gips', 'GIP-01', 'Bağlayıcı', 'ton', 78.00, 3, 12),
-- Metal
('Armatur d12', 'ARM-12', 'Metal', 'ton', 850.00, 3, 15),
('Armatur d16', 'ARM-16', 'Metal', 'ton', 870.00, 2, 8),
('Armatur d20', 'ARM-20', 'Metal', 'ton', 890.00, 2, 5),
('Profil boru 60x40', 'PRF-6040', 'Metal', 'metr', 8.50, 200, 850),
('Metal təbəqə 2mm', 'MTL-2', 'Metal', 'vərəq', 35.00, 50, 180),
('Dəmir bucaq 50x50', 'BUC-50', 'Metal', 'metr', 5.20, 200, 950),
-- İnert materiallar
('Qum', 'QUM-01', 'İnert material', 'ton', 18.00, 20, 120),
('Çınqıl', 'CNQ-01', 'İnert material', 'ton', 22.00, 15, 85),
('Mərmər qırıntısı', 'MRM-01', 'İnert material', 'ton', 45.00, 5, 15),
-- Divar materialları
('Kərpic (qırmızı)', 'KRP-Q', 'Divar materialı', 'ədəd', 0.35, 5000, 25000),
('Kərpic (sarı)', 'KRP-S', 'Divar materialı', 'ədəd', 0.42, 3000, 12000),
('Beton blok', 'BLK-01', 'Divar materialı', 'ədəd', 1.80, 1000, 4500),
('Gips karton', 'GKR-01', 'Daxili material', 'vərəq', 7.80, 100, 520),
('Penoplast 5sm', 'PNP-05', 'İzolyasiya', 'vərəq', 4.50, 200, 1200),
-- Santexnika
('PVC Boru d110', 'PVC-110', 'Santexnika', 'metr', 4.50, 200, 850),
('PVC Boru d50', 'PVC-50', 'Santexnika', 'metr', 2.80, 300, 1200),
('PPR Boru d25', 'PPR-25', 'Santexnika', 'metr', 3.20, 300, 1500),
('Kran (şarovoy)', 'KRN-01', 'Santexnika', 'ədəd', 12.00, 30, 85),
('Unitaz dəsti', 'UNT-01', 'Santexnika', 'dəst', 180.00, 10, 35),
('Lavabo', 'LVB-01', 'Santexnika', 'ədəd', 95.00, 15, 40),
-- Elektrik
('Elektrik kabel 3x2.5', 'KBL-325', 'Elektrik', 'metr', 1.90, 500, 3500),
('Elektrik kabel 3x1.5', 'KBL-315', 'Elektrik', 'metr', 1.40, 500, 2800),
('Rozetka', 'RZT-01', 'Elektrik', 'ədəd', 3.50, 100, 450),
('Açar (elektrik)', 'ACR-01', 'Elektrik', 'ədəd', 4.20, 100, 380),
('LED panel 60x60', 'LED-60', 'Elektrik', 'ədəd', 28.00, 50, 220),
('Avtomat 25A', 'AVT-25', 'Elektrik', 'ədəd', 8.50, 30, 120),
-- Örtük / Dam
('Dam örtüyü (ondulin)', 'DAM-OND', 'Örtük', 'm²', 12.50, 100, 600),
('Metal profil (dam)', 'DAM-MTL', 'Örtük', 'm²', 15.80, 100, 450),
('Hidroizolyasiya', 'HID-01', 'İzolyasiya', 'm²', 6.30, 200, 1100),
('İstilik izolyasiyası', 'IZO-IST', 'İzolyasiya', 'm²', 8.75, 200, 1500),
-- Boya və suvaq
('Boya (fasad)', 'BOY-FAS', 'Boya', 'litr', 6.20, 100, 450),
('Boya (daxili)', 'BOY-DAX', 'Boya', 'litr', 4.80, 150, 680),
('Şpaklyovka', 'SPK-01', 'Boya', 'kg', 3.40, 200, 800),
('Astar (primer)', 'AST-01', 'Boya', 'litr', 3.80, 100, 520),
-- Döşəmə
('Laminat (sinif 32)', 'LAM-32', 'Döşəmə', 'm²', 14.50, 100, 650),
('Kafel (döşəmə)', 'KFL-D', 'Döşəmə', 'm²', 18.00, 100, 480);

-- ═══════════════════════════════════════════════════════════════
-- 5. BİNALAR — 25 bina (bütün Azərbaycan)
-- ═══════════════════════════════════════════════════════════════
DELETE FROM anbar_hereketler;
DELETE FROM merheleler;
DELETE FROM budceler;
DELETE FROM aktlar;
DELETE FROM layiheler;
DELETE FROM binalar;

INSERT INTO binalar (ad, region_id, bina_tipi_id, mertebe_sayi, otaq_sayi, sahe, tikilme_ili, son_temir_ili, veziyyet) VALUES
-- Bakı rayonları
('Binəqədi 45 nömrəli məktəb', 2, 1, 3, 42, 3200, 1975, 2015, 'pis'),
('Nəsimi 132 nömrəli məktəb', 4, 1, 3, 36, 2800, 1982, 2019, 'kafi'),
('Yasamal 6 nömrəli lisey', 9, 2, 4, 55, 4100, 1990, 2022, 'yaxsi'),
('Səbail 23 nömrəli gimnaziya', 7, 3, 2, 30, 2500, 1968, 2010, 'pis'),
('Sabunçu 78 nömrəli məktəb', 6, 1, 2, 28, 2100, 1980, 2012, 'pis'),
('Xətai 15 nömrəli bağça', 3, 4, 1, 14, 900, 2005, 2020, 'yaxsi'),
('Suraxanı 91 nömrəli məktəb', 8, 1, 3, 38, 3000, 1977, 2016, 'kafi'),
('Nizami peşə məktəbi', 5, 6, 3, 32, 2600, 1985, 2018, 'kafi'),
-- Digər şəhərlər
('Sumqayıt 5 nömrəli məktəb', 13, 1, 3, 45, 3500, 1985, 2017, 'kafi'),
('Sumqayıt Gimnaziya №7', 13, 3, 4, 48, 4100, 1990, 2020, 'yaxsi'),
('Gəncə 12 nömrəli məktəb', 14, 1, 3, 38, 2900, 1978, 2014, 'pis'),
('Gəncə Texniki Peşə Liseyi', 14, 2, 3, 35, 2800, 1988, 2019, 'kafi'),
('Mingəçevir 45 nömrəli məktəb', 15, 1, 2, 22, 1900, 1992, 2021, 'yaxsi'),
('Şirvan 3 nömrəli lisey', 16, 2, 2, 26, 2200, 1987, 2018, 'kafi'),
('Naxçıvan İnternat Məktəbi', 17, 1, 3, 52, 4500, 1970, 2010, 'qezali'),
('Şəki 3 nömrəli lisey', 18, 2, 2, 28, 2200, 1995, 2020, 'yaxsi'),
('Şəki Gimnaziya №1', 18, 3, 2, 24, 1800, 1978, 2012, 'pis'),
('Lənkəran 8 nömrəli məktəb', 19, 1, 2, 32, 2600, 1972, 2008, 'qezali'),
('Lənkəran Lisey №3', 19, 2, 2, 20, 1600, 1985, 2016, 'kafi'),
-- Rayonlar
('Quba 1 nömrəli məktəb', 54, 1, 2, 24, 1800, 1980, 2015, 'kafi'),
('Quba Uşaq Bağçası №3', 54, 4, 1, 12, 800, 2005, 2022, 'ela'),
('Şəmkir 5 nömrəli məktəb', 63, 1, 2, 20, 1600, 1983, 2013, 'pis'),
('Zaqatala 2 nömrəli məktəb', 74, 1, 2, 22, 1700, 1979, 2011, 'pis'),
('Şuşa Yeni Məktəb', 64, 1, 3, 30, 2800, 2024, 2024, 'ela'),
('Ağdam Yenidənqurma Məktəbi', 23, 1, 3, 28, 2600, 2025, 2025, 'ela');

-- ═══════════════════════════════════════════════════════════════
-- 6. İŞÇİLƏR — 15 işçi (genişləndirilmiş)
-- ═══════════════════════════════════════════════════════════════
DELETE FROM isciler;

INSERT INTO isciler (ad, soyad, ata_adi, telefon, email, ise_baslama_tarixi, maas, status, rol) VALUES
('Tariyel', 'Talıbov', 'İsmayıl', '+994502001001', 'tariyel@tt.az', '2020-01-15', 2500, 'aktiv', 'admin'),
('Elçin', 'Məmmədov', 'Rauf', '+994502001002', 'elchin@tt.az', '2021-03-01', 1800, 'aktiv', 'muhendis'),
('Aynur', 'Hüseynova', 'Əli', '+994502001003', 'aynur@tt.az', '2021-06-15', 1600, 'aktiv', 'muhasib'),
('Rəşad', 'Əliyev', 'Kamil', '+994502001004', 'reshad@tt.az', '2022-01-10', 1700, 'aktiv', 'muhendis'),
('Günel', 'Qasımova', 'Vüqar', '+994502001005', 'gunel@tt.az', '2022-04-01', 1400, 'aktiv', 'operator'),
('Fərid', 'İsmayılov', 'Orxan', '+994502001006', 'ferid@tt.az', '2023-02-20', 1900, 'aktiv', 'muhendis'),
('Nigar', 'Əhmədova', 'Faiq', '+994502001007', 'nigar@tt.az', '2023-05-01', 1500, 'aktiv', 'operator'),
('Murad', 'Bayramov', 'Elşən', '+994502001008', 'murad@tt.az', '2020-09-01', 2200, 'aktiv', 'muhendis'),
('Vüsal', 'Həsənov', 'Telman', '+994502001009', 'vusal@tt.az', '2021-08-15', 1750, 'aktiv', 'muhendis'),
('Ləman', 'Babayeva', 'Rəhim', '+994502001010', 'leman@tt.az', '2022-03-01', 1550, 'aktiv', 'muhasib'),
('Orxan', 'Nəbiyev', 'Rafiq', '+994502001011', 'orxan@tt.az', '2023-01-10', 1650, 'aktiv', 'muhendis'),
('Səbinə', 'Rzayeva', 'Asif', '+994502001012', 'sebine@tt.az', '2023-06-01', 1350, 'aktiv', 'operator'),
('Kamran', 'Sultanov', 'Həsən', '+994502001013', 'kamran@tt.az', '2024-01-15', 1800, 'aktiv', 'muhendis'),
('Aysel', 'Məmmədli', 'Namiq', '+994502001014', 'aysel@tt.az', '2024-03-01', 1450, 'aktiv', 'operator'),
('Tural', 'Hüseynzadə', 'Əkrəm', '+994502001015', 'tural@tt.az', '2020-06-01', 2100, 'aktiv', 'muhendis');

-- ═══════════════════════════════════════════════════════════════
-- 7. LAYİHƏLƏR — 15 layihə (bütün Azərbaycan)
-- ═══════════════════════════════════════════════════════════════
INSERT INTO layiheler (ad, kod, region_id, nov, status, prioritet, baslama_tarixi, bitme_tarixi, plan_budce, faktiki_xerc, icra_faizi) VALUES
('Binəqədi 45 məktəb əsaslı təmir', 'LY-2026-001', 2, 'esasli_temir', 'icrada', 'yuksek', '2026-01-20', '2026-08-30', 320000, 140000, 45),
('Səbail 23 gimnaziya dam təmiri', 'LY-2026-002', 7, 'cari_temir', 'icrada', 'orta', '2026-02-01', '2026-06-30', 85000, 42500, 50),
('Sumqayıt Gimnaziya istilik sistemi', 'LY-2026-003', 13, 'esasli_temir', 'icrada', 'yuksek', '2026-01-15', '2026-07-15', 180000, 195000, 63),
('Şəki Gimnaziya istilik sistemi', 'LY-2026-004', 18, 'esasli_temir', 'dayandirilmis', 'tecili', '2026-02-10', '2026-09-10', 145000, 58000, 20),
('Lənkəran Lisey santexnika', 'LY-2026-005', 19, 'cari_temir', 'icrada', 'orta', '2026-03-01', '2026-07-01', 92000, 27600, 18),
('Naxçıvan İnternat yenidənqurma', 'LY-2026-006', 17, 'yenidenqurma', 'icrada', 'tecili', '2026-02-20', '2026-12-20', 520000, 145600, 28),
('Mingəçevir 45 məktəb fasad', 'LY-2026-007', 15, 'cari_temir', 'icrada', 'orta', '2026-03-10', '2026-06-10', 78000, 46800, 60),
('Quba Bağça fasad təmiri', 'LY-2026-008', 54, 'cari_temir', 'planlasdirma', 'asagi', '2026-04-01', '2026-07-01', 62000, 18600, 22),
('Lənkəran 8 məktəb elektrik', 'LY-2026-009', 19, 'esasli_temir', 'planlasdirma', 'yuksek', '2026-04-15', '2026-08-15', 95000, 19000, 10),
('Gəncə 12 məktəb əsaslı təmir', 'LY-2026-010', 14, 'esasli_temir', 'icrada', 'yuksek', '2026-03-01', '2026-10-30', 280000, 84000, 30),
('Sabunçu 78 məktəb dam təmiri', 'LY-2026-011', 6, 'cari_temir', 'icrada', 'orta', '2026-02-15', '2026-05-15', 68000, 47600, 70),
('Şəmkir 5 məktəb santexnika', 'LY-2026-012', 63, 'cari_temir', 'planlasdirma', 'orta', '2026-05-01', '2026-08-01', 55000, 0, 0),
('Zaqatala 2 məktəb istilik', 'LY-2026-013', 74, 'esasli_temir', 'planlasdirma', 'yuksek', '2026-05-15', '2026-10-15', 120000, 0, 0),
('Şuşa Yeni Məktəb tikintisi', 'LY-2026-014', 64, 'yeni_tikinti', 'icrada', 'tecili', '2026-01-01', '2026-12-31', 850000, 340000, 40),
('Ağdam Yenidənqurma Məktəbi', 'LY-2026-015', 23, 'yenidenqurma', 'icrada', 'tecili', '2026-01-15', '2027-06-15', 720000, 216000, 30);

-- ═══════════════════════════════════════════════════════════════
-- 8. BÜDCƏLƏR — hər layihə üçün 4 kateqoriya
-- ═══════════════════════════════════════════════════════════════
INSERT INTO budceler (layihe_id, kateqoriya, plan_mebleg, faktiki_mebleg)
SELECT id, 'Material', plan_budce * 0.55, faktiki_xerc * 0.50 FROM layiheler
UNION ALL
SELECT id, 'İş haqqı', plan_budce * 0.30, faktiki_xerc * 0.35 FROM layiheler
UNION ALL
SELECT id, 'Nəqliyyat', plan_budce * 0.10, faktiki_xerc * 0.10 FROM layiheler
UNION ALL
SELECT id, 'Digər', plan_budce * 0.05, faktiki_xerc * 0.05 FROM layiheler;

-- ═══════════════════════════════════════════════════════════════
-- 9. MƏRHƏLƏLƏR — hər layihə üçün 4 mərhələ
-- ═══════════════════════════════════════════════════════════════
INSERT INTO merheleler (layihe_id, ad, sira_no, icra_faizi, status)
SELECT id, 'Hazırlıq və smeta', 1, 100, 'tamamlanib' FROM layiheler WHERE icra_faizi > 0
UNION ALL
SELECT id, 'Material alışı', 2, CASE WHEN icra_faizi > 30 THEN 100 ELSE icra_faizi * 2 END,
    CASE WHEN icra_faizi > 30 THEN 'tamamlanib' ELSE 'icrada' END FROM layiheler WHERE icra_faizi > 0
UNION ALL
SELECT id, 'Əsas tikinti/təmir', 3, GREATEST(icra_faizi - 20, 0),
    CASE WHEN icra_faizi > 80 THEN 'tamamlanib' ELSE 'icrada' END FROM layiheler WHERE icra_faizi > 0
UNION ALL
SELECT id, 'Yekun yoxlama və təhvil', 4, 0, 'gozleyir' FROM layiheler;

-- Planlaşdırma layihələri üçün
INSERT INTO merheleler (layihe_id, ad, sira_no, icra_faizi, status)
SELECT id, 'Hazırlıq və smeta', 1, 0, 'gozleyir' FROM layiheler WHERE icra_faizi = 0;

-- ═══════════════════════════════════════════════════════════════
-- 10. SİSTEM AYARLARI
-- ═══════════════════════════════════════════════════════════════
DELETE FROM sistem_ayarlari;

INSERT INTO sistem_ayarlari (acar, deyer, tesvir) VALUES
('app_name', 'Təmir-Tikinti İdarəetmə Sistemi', 'Tətbiqin adı'),
('app_version', '3.0', 'Versiya nömrəsi'),
('ai_model', 'claude-sonnet-4-20250514', 'Claude AI model'),
('ai_max_tokens', '4096', 'AI max token'),
('backup_retention_days', '30', 'Backup saxlama müddəti'),
('default_currency', 'AZN', 'Default valyuta'),
('max_upload_mb', '50', 'Maks fayl ölçüsü'),
('session_timeout', '3600', 'Sessiya müddəti'),
('timezone', 'Asia/Baku', 'Vaxt zonası');

-- ═══════════════════════════════════════════════════════════════
-- 11. VIEW-LARI YENİLƏ
-- ═══════════════════════════════════════════════════════════════
CREATE OR REPLACE VIEW v_layihe_tam AS
SELECT l.id, l.kod, l.ad AS layihe_adi, r.name AS region, r.iqtisadi_zone AS zona,
    l.nov, l.status, l.prioritet, l.plan_budce, l.faktiki_xerc, l.icra_faizi,
    l.plan_budce - l.faktiki_xerc AS qaliq,
    CASE WHEN l.faktiki_xerc > l.plan_budce THEN 'ASHIM!' ELSE 'Normal' END AS budje_veziyyeti,
    l.baslama_tarixi, l.bitme_tarixi, b.ad AS bina_adi, b.veziyyet AS bina_veziyyeti,
    i.ad || ' ' || i.soyad AS mesul_sexs
FROM layiheler l LEFT JOIN regions r ON l.region_id = r.id
LEFT JOIN binalar b ON l.bina_id = b.id LEFT JOIN isciler i ON l.mesul_id = i.id;

CREATE OR REPLACE VIEW v_zona_xulase AS
SELECT r.iqtisadi_zone AS zona, count(DISTINCT l.id) AS layihe_sayi,
    count(DISTINCT r.id) AS region_sayi, COALESCE(sum(l.plan_budce),0) AS umumi_budce,
    COALESCE(sum(l.faktiki_xerc),0) AS umumi_xerc, ROUND(AVG(l.icra_faizi),1) AS orta_icra_faizi,
    count(DISTINCT l.id) FILTER (WHERE l.status='icrada') AS icrada,
    count(DISTINCT l.id) FILTER (WHERE l.faktiki_xerc > l.plan_budce) AS budje_ashimi
FROM regions r LEFT JOIN layiheler l ON r.id = l.region_id
GROUP BY r.iqtisadi_zone ORDER BY umumi_budce DESC;

CREATE OR REPLACE VIEW v_material_veziyyet AS
SELECT ad, kod, kateqoriya, olcu_vahidi, cari_miqdar, min_ehtiyat, vahid_qiymeti,
    ROUND(cari_miqdar * vahid_qiymeti, 2) AS umumi_deyer,
    CASE WHEN cari_miqdar <= min_ehtiyat THEN 'KRİTİK'
         WHEN cari_miqdar <= min_ehtiyat * 2 THEN 'DİQQƏT' ELSE 'Normal' END AS veziyyet,
    CASE WHEN min_ehtiyat > 0 THEN ROUND((cari_miqdar / min_ehtiyat * 100)::numeric, 0) ELSE 0 END AS ehtiyat_faizi
FROM materiallar ORDER BY (cari_miqdar::float / NULLIF(min_ehtiyat, 0));

-- ═══════════════════════════════════════════════════════════════
-- 12. YEKUN HESABAT
-- ═══════════════════════════════════════════════════════════════
SELECT 'regions' AS cedvel, count(*) AS say FROM regions
UNION ALL SELECT 'building_types', count(*) FROM building_types
UNION ALL SELECT 'departamentler', count(*) FROM departamentler
UNION ALL SELECT 'isciler', count(*) FROM isciler
UNION ALL SELECT 'materiallar', count(*) FROM materiallar
UNION ALL SELECT 'binalar', count(*) FROM binalar
UNION ALL SELECT 'layiheler', count(*) FROM layiheler
UNION ALL SELECT 'budceler', count(*) FROM budceler
UNION ALL SELECT 'merheleler', count(*) FROM merheleler
UNION ALL SELECT 'sistem_ayarlari', count(*) FROM sistem_ayarlari
ORDER BY say DESC;

COMMIT;
