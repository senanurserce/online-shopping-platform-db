-- ============================================================
-- Online Alisveris Platformu (Online Shopping Platform)
-- Script 02: Updates, Queries & Reports
-- ============================================================
USE online_alisveris_platformu;
GO

-- ============================================================
-- A. DATA MANIPULATION (UPDATE / DELETE / TRUNCATE)
-- ============================================================

-- Update customer city and email
UPDATE Musteri
SET    SEHIR = 'Antalya',
       EMAIL = 'ahmet.yilmaz.yeni@email.com'
WHERE  ID = 1;

-- Delete out-of-stock products
DELETE FROM Urun
WHERE STOK = 0;

-- TRUNCATE demo using a temporary table
-- (TRUNCATE is irreversible; never run directly on production tables)
CREATE TABLE Test_Siparis (
    ID          INT          IDENTITY(1,1) PRIMARY KEY,
    MUSTERI_AD  NVARCHAR(50),
    TARIH       DATE
);
INSERT INTO Test_Siparis (MUSTERI_AD, TARIH) VALUES
    ('Test Musteri 1', '2024-03-01'),
    ('Test Musteri 2', '2024-03-02'),
    ('Test Musteri 3', '2024-03-03');
TRUNCATE TABLE Test_Siparis;
DROP TABLE Test_Siparis;

-- ============================================================
-- B. STOCK MANAGEMENT
-- ============================================================

-- Decrease stock for a specific order item
UPDATE Urun
SET    STOK = STOK - 1
WHERE  ID = 1;

-- Replenish low-stock products (stock < 20)
UPDATE Urun
SET    STOK = STOK + 100
WHERE  STOK < 20;

-- Zero-out low-stock seasonal items (e.g. Toys category)
UPDATE Urun
SET    STOK = 0
WHERE  KATEGORI_ID = 7 AND STOK < 10;

-- ============================================================
-- C. BASIC REPORTS
-- ============================================================

-- Top 5 customers by order count
SELECT TOP 5
    MUSTERI_ID,
    COUNT(*) AS Siparis_Sayisi
FROM Siparis
GROUP BY MUSTERI_ID
ORDER BY Siparis_Sayisi DESC;

-- Top 5 best-selling products by quantity
SELECT TOP 5
    URUN_ID,
    SUM(ADET) AS Toplam_Satis_Adedi
FROM Siparis_Detay
GROUP BY URUN_ID
ORDER BY Toplam_Satis_Adedi DESC;

-- Top sellers by revenue
SELECT
    U.SATICI_ID,
    SUM(SD.ADET * SD.FIYAT) AS Toplam_Ciro
FROM Urun U
JOIN Siparis_Detay SD ON U.ID = SD.URUN_ID
GROUP BY U.SATICI_ID
ORDER BY Toplam_Ciro DESC;

-- ============================================================
-- D. AGGREGATE & GROUP BY
-- ============================================================

-- Customer count by city
SELECT
    SEHIR,
    COUNT(*) AS Musteri_Sayisi
FROM Musteri
GROUP BY SEHIR
ORDER BY Musteri_Sayisi DESC;

-- Total sales by category
SELECT
    U.KATEGORI_ID,
    SUM(SD.ADET * SD.FIYAT) AS Toplam_Satis
FROM Urun U
JOIN Siparis_Detay SD ON U.ID = SD.URUN_ID
GROUP BY U.KATEGORI_ID
ORDER BY Toplam_Satis DESC;

-- Monthly order counts
SELECT
    MONTH(TARIH) AS Ay,
    COUNT(*)     AS Siparis_Sayisi
FROM Siparis
GROUP BY MONTH(TARIH)
ORDER BY Ay;

-- ============================================================
-- E. JOINS
-- ============================================================

-- Full order details: customer + product + seller info
SELECT
    S.ID        AS Siparis_ID,
    M.AD        AS Musteri_Adi,
    M.SOYAD     AS Musteri_Soyadi,
    U.AD        AS Urun_Adi,
    SD.ADET,
    SD.FIYAT,
    U.SATICI_ID
FROM Siparis S
JOIN Musteri       M  ON S.MUSTERI_ID  = M.ID
JOIN Siparis_Detay SD ON S.ID          = SD.SIPARIS_ID
JOIN Urun          U  ON SD.URUN_ID    = U.ID;

-- Products that have never been sold
SELECT
    U.ID          AS Urun_ID,
    U.AD          AS Urun_Adi,
    U.FIYAT,
    U.STOK,
    U.KATEGORI_ID
FROM Urun U
LEFT JOIN Siparis_Detay SD ON U.ID = SD.URUN_ID
WHERE SD.ID IS NULL;

-- Customers who have never placed an order
SELECT
    M.ID           AS Musteri_ID,
    M.AD,
    M.SOYAD,
    M.EMAIL,
    M.SEHIR,
    M.KAYIT_TARIHI
FROM Musteri M
LEFT JOIN Siparis S ON M.ID = S.MUSTERI_ID
WHERE S.ID IS NULL;

-- ============================================================
-- F. ADVANCED QUERIES
-- ============================================================

-- Top 3 highest-earning categories
SELECT TOP 3
    U.KATEGORI_ID,
    SUM(SD.ADET * SD.FIYAT) AS Toplam_Kazanc
FROM Urun U
JOIN Siparis_Detay SD ON U.ID = SD.URUN_ID
GROUP BY U.KATEGORI_ID
ORDER BY Toplam_Kazanc DESC;

-- Orders above the average order value (subquery)
SELECT
    ID            AS Siparis_ID,
    TOPLAM_TUTAR
FROM Siparis
WHERE TOPLAM_TUTAR > (SELECT AVG(TOPLAM_TUTAR) FROM Siparis)
ORDER BY TOPLAM_TUTAR DESC;

-- Customers who purchased at least one electronics product
SELECT DISTINCT
    M.ID    AS Musteri_ID,
    M.AD,
    M.SOYAD
FROM Musteri M
JOIN Siparis       S  ON M.ID         = S.MUSTERI_ID
JOIN Siparis_Detay SD ON S.ID         = SD.SIPARIS_ID
JOIN Urun          U  ON SD.URUN_ID   = U.ID
WHERE U.KATEGORI_ID = 1;
