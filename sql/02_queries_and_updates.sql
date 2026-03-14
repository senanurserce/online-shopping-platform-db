-------- Online Alisveris Platformu Bitirme Projesi------ 
---------------------------------------------------------
-------------- B.VERI EKLEME VE GUNCELLEME---------------
USE online_alisveris_platformu

-------------- Musteri bilgilerini guncelleme------------

--Update Kullanimi
UPDATE Musteri SET SEHIR = 'Antalya', EMAIL = 'ahmet.yilmaz.yeni@email.com'
WHERE ID = 1;

-- Delete Kullanimi
DELETE FROM Urun 
WHERE STOK = 0;

-- Truncate Kullanimi
-- Truncate tum verileri silip geri almadigi icin test amacli gecici tablo olusturup kullanilmistir.
CREATE TABLE Test_Siparis (ID INT IDENTITY(1,1) PRIMARY KEY,
                           MUSTERI_AD NVARCHAR(50),
                           TARIH DATE);
INSERT INTO Test_Siparis (MUSTERI_AD, TARIH) VALUES 
('Test Musteri 1', '2024-03-01'),
('Test Musteri 2', '2024-03-02'),
('Test Musteri 3', '2024-03-03');
TRUNCATE TABLE Test_Siparis;
DROP TABLE Test_Siparis;

-------------------- Stok Azaltma Islemleri-------------------
-- Siparis ID 1 icin stok azaltma
UPDATE Urun 
SET STOK = STOK - 1 
WHERE ID = 1; 

-- Stogu az urunlere stok ekleme
UPDATE Urun 
SET STOK = STOK + 100 
WHERE STOK < 20;

-- Sezonu gecmis urunlerin stoklarini sifirlama
UPDATE Urun 
SET STOK = 0 
WHERE KATEGORI_ID = 7 AND STOK < 10; -- Az stoklu oyuncaklari sifirla


---------------------------------------------------------
-------------- C.VERI SORGULAMA VE RAPORLAMA -------------
 
 ------ TEMEL SORGULAR
-- En cok siparis veren 5 musteri
SELECT TOP 5 MUSTERI_ID, COUNT(*) AS Siparis_Sayisi FROM Siparis
GROUP BY MUSTERI_ID
ORDER BY Siparis_Sayisi DESC;

-- En cok satilan urunler
SELECT TOP 5 URUN_ID, SUM(ADET) AS Toplam_Satis_AdedI FROM Siparis_Detay
GROUP BY URUN_ID
ORDER BY Toplam_Satis_Adedi DESC;

-- En yuksek cirosu olan saticilar
SELECT U.SATICI_ID, SUM(SD.ADET * SD.FIYAT) AS Toplam_Ciro FROM Urun U
JOIN Siparis_Detay SD ON U.ID = SD.URUN_ID
GROUP BY U.SATICI_ID
ORDER BY Toplam_Ciro DESC;

 ------ AGGREGATE & GROUPBY

-- Sehirlere gore musteri sayisi
SELECT SEHIR, COUNT(*) AS Musteri_Sayisi FROM Musteri
GROUP BY SEHIR
ORDER BY Musteri_Sayisi DESC;

-- Kategori bazli toplam satislar
SELECT U.KATEGORI_ID, SUM(SD.ADET * SD.FIYAT) AS Toplam_Satis FROM Urun U
JOIN Siparis_Detay SD ON U.ID = SD.URUN_ID
GROUP BY U.KATEGORI_ID
ORDER BY Toplam_Satis DESC;

-- Aylara gore siparis sayisi
SELECT MONTH(TARIH) AS Ay, COUNT(*) AS Siparis_Sayisi FROM Siparis
GROUP BY MONTH(TARIH)
ORDER BY Ay;

 ------ JOIN'LER

-- Siparislerde Satici Bilgisi + Musteri Bilgisi + Urun Bilgisi
SELECT S.ID AS Siparis_ID, S.MUSTERI_ID, M.AD AS Musteri_Adi, M.SOYAD AS Musteri_Soyadi,
SD.URUN_ID, U.AD AS Urun_Adi, SD.ADET, SD.FIYAT, U.SATICI_ID FROM Siparis S

JOIN Musteri M ON S.MUSTERI_ID = M.ID
JOIN Siparis_Detay SD ON S.ID = SD.SIPARIS_ID
JOIN Urun U ON SD.URUN_ID = U.ID

-- Hic satilmamis urunler
SELECT U.ID AS Urun_ID, U.AD AS Urun_Adi, U.FIYAT, U.STOK, U.KATEGORI_ID FROM Urun U
LEFT JOIN Siparis_Detay SD ON U.ID = SD.URUN_ID
WHERE SD.ID IS NULL;

-- Hic siparis vermemis musteriler
SELECT M.ID AS Musteri_ID, M.AD, M.SOYAD, M.EMAIL, M.SEHIR, M.KAYIT_TARIHI FROM Musteri M
LEFT JOIN Siparis S ON M.ID = S.MUSTERI_ID
WHERE S.ID IS NULL;

--------------- D.ILERI SEVIYE GOREVLER ----------------

-- En cok kazanc saglayan ilk 3 kategori
SELECT TOP 3 U.KATEGORI_ID, SUM(SD.ADET * SD.FIYAT) AS Toplam_Kazanc FROM Urun U
JOIN Siparis_Detay SD ON U.ID = SD.URUN_ID
GROUP BY U.KATEGORI_ID
ORDER BY Toplam_Kazanc DESC;


-- Ortalama siparis tutarini gecen siparisleri bul
SELECT ID AS Siparis_ID, TOPLAM_TUTAR FROM Siparis
WHERE TOPLAM_TUTAR > (SELECT AVG(TOPLAM_TUTAR) FROM Siparis)
ORDER BY TOPLAM_TUTAR DESC;


-- En az bir kez elektronik urun satin alan musteriler
SELECT DISTINCT M.ID AS Musteri_ID, M.AD, M.SOYAD FROM Musteri M
JOIN Siparis S ON M.ID = S.MUSTERI_ID
JOIN Siparis_Detay SD ON S.ID = SD.SIPARIS_ID
JOIN Urun U ON SD.URUN_ID = U.ID
WHERE U.KATEGORI_ID = 1;
