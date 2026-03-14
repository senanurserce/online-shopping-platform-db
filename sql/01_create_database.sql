-- ============================================================
-- Online Alisveris Platformu (Online Shopping Platform)
-- Script 01: Database & Table Creation + Seed Data
-- ============================================================

CREATE DATABASE online_alisveris_platformu;
GO
USE online_alisveris_platformu;
GO

-- ============================================================
-- TABLE DEFINITIONS
-- ============================================================

-- 1. Kategori (Category)
CREATE TABLE Kategori (
    ID   INT           IDENTITY(1,1) PRIMARY KEY,
    AD   NVARCHAR(100) NOT NULL UNIQUE
);

-- 2. Satici (Seller)
CREATE TABLE Satici (
    ID     INT           IDENTITY(1,1) PRIMARY KEY,
    AD     NVARCHAR(100) NOT NULL,
    ADRES  NVARCHAR(MAX) NOT NULL
);

-- 3. Musteri (Customer)
CREATE TABLE Musteri (
    ID            INT           IDENTITY(1,1) PRIMARY KEY,
    AD            NVARCHAR(50)  NOT NULL,
    SOYAD         NVARCHAR(50)  NOT NULL,
    EMAIL         NVARCHAR(100) NOT NULL UNIQUE,
    SEHIR         NVARCHAR(50)  NOT NULL,
    KAYIT_TARIHI  DATE          NOT NULL DEFAULT (GETDATE())
);

-- 4. Urun (Product)
CREATE TABLE Urun (
    ID           INT            IDENTITY(1,1) PRIMARY KEY,
    AD           NVARCHAR(200)  NOT NULL,
    FIYAT        DECIMAL(10,2)  NOT NULL CHECK (FIYAT > 0),
    STOK         INT            NOT NULL DEFAULT 0 CHECK (STOK >= 0),
    KATEGORI_ID  INT            NOT NULL,
    SATICI_ID    INT            NOT NULL,
    FOREIGN KEY (KATEGORI_ID) REFERENCES Kategori(ID),
    FOREIGN KEY (SATICI_ID)   REFERENCES Satici(ID)
);

-- 5. Siparis (Order)
CREATE TABLE Siparis (
    ID            INT            IDENTITY(1,1) PRIMARY KEY,
    MUSTERI_ID    INT            NOT NULL,
    TARIH         DATETIME       NOT NULL DEFAULT GETDATE(),
    TOPLAM_TUTAR  DECIMAL(10,2)  NOT NULL CHECK (TOPLAM_TUTAR > 0),
    ODEME_TURU    NVARCHAR(20)   NOT NULL CHECK (ODEME_TURU IN (
                      'Kredi Karti', 'Nakit', 'Havale', 'Kapida Odeme')),
    FOREIGN KEY (MUSTERI_ID) REFERENCES Musteri(ID)
);

-- 6. Siparis_Detay (Order Detail)
CREATE TABLE Siparis_Detay (
    ID          INT           IDENTITY(1,1) PRIMARY KEY,
    SIPARIS_ID  INT           NOT NULL,
    URUN_ID     INT           NOT NULL,
    ADET        INT           NOT NULL CHECK (ADET > 0),
    FIYAT       DECIMAL(10,2) NOT NULL CHECK (FIYAT > 0),
    CONSTRAINT unique_siparis_urun UNIQUE (SIPARIS_ID, URUN_ID),
    FOREIGN KEY (SIPARIS_ID) REFERENCES Siparis(ID),
    FOREIGN KEY (URUN_ID)    REFERENCES Urun(ID)
);

-- ============================================================
-- SEED DATA
-- ============================================================

-- Categories
SET IDENTITY_INSERT Kategori ON;
INSERT INTO Kategori (ID, AD) VALUES
    (1, 'Elektronik'),
    (2, 'Giyim'),
    (3, 'Kitap'),
    (4, 'Ev & Yasam'),
    (5, 'Spor & Outdoor'),
    (6, 'Kozmetik'),
    (7, 'Oyuncak'),
    (8, 'Otomotiv');
SET IDENTITY_INSERT Kategori OFF;

-- Sellers
SET IDENTITY_INSERT Satici ON;
INSERT INTO Satici (ID, AD, ADRES) VALUES
    (1, 'TechStore',     'Istanbul, Kadikoy'),
    (2, 'FashionWorld',  'Ankara, Cankaya'),
    (3, 'BookCorner',    'Izmir, Alsancak'),
    (4, 'HomeDecor',     'Bursa, Nilufer'),
    (5, 'SportMax',      'Antalya, Muratpasa'),
    (6, 'BeautyCenter',  'Istanbul, Besiktas'),
    (7, 'ToyLand',       'Ankara, Kizilay'),
    (8, 'AutoParts',     'Istanbul, Umraniye');
SET IDENTITY_INSERT Satici OFF;

-- Customers
INSERT INTO Musteri (AD, SOYAD, EMAIL, SEHIR, KAYIT_TARIHI) VALUES
    ('Ahmet',  'Yilmaz', 'ahmet.yilmaz@email.com',  'Istanbul', '2024-01-15'),
    ('Ayse',   'Kaya',   'ayse.kaya@email.com',     'Ankara',   '2024-02-20'),
    ('Mehmet', 'Demir',  'mehmet.demir@email.com',  'Izmir',    '2024-01-30'),
    ('Fatma',  'Ozkan',  'fatma.ozkan@email.com',   'Bursa',    '2024-03-10'),
    ('Ali',    'Celik',  'ali.celik@email.com',     'Antalya',  '2024-02-05'),
    ('Zeynep', 'Arslan', 'zeynep.arslan@email.com', 'Istanbul', '2024-01-25'),
    ('Emre',   'Guler',  'emre.guler@email.com',    'Ankara',   '2024-03-15'),
    ('Selin',  'Duman',  'selin.duman@email.com',   'Izmir',    '2024-02-12'),
    ('Burak',  'Koc',    'burak.koc@email.com',     'Istanbul', '2024-01-08'),
    ('Elif',   'Sahin',  'elif.sahin@email.com',    'Bursa',    '2024-03-22');

-- Products
INSERT INTO Urun (AD, FIYAT, STOK, KATEGORI_ID, SATICI_ID) VALUES
    -- Electronics  (Kategori 1 / TechStore)
    ('iPhone 15',           45000.00, 50, 1, 1),
    ('Samsung Galaxy S24',  42000.00, 30, 1, 1),
    ('MacBook Air M2',      65000.00, 20, 1, 1),
    ('Sony WH-1000XM5',     8500.00,  40, 1, 1),
    ('iPad Air',            28000.00, 25, 1, 1),
    -- Clothing  (Kategori 2 / FashionWorld)
    ('Levis 501 Jeans',     899.00,  100, 2, 2),
    ('Nike Air Max',        1200.00,  60, 2, 2),
    ('Zara Blazer',          750.00,  45, 2, 2),
    ('H&M T-Shirt',          150.00, 200, 2, 2),
    -- Books  (Kategori 3 / BookCorner)
    ('Suc ve Ceza',           85.00, 150, 3, 3),
    ('1984',                  75.00, 120, 3, 3),
    ('Simyaci',               90.00,  80, 3, 3),
    -- Home & Living  (Kategori 4 / HomeDecor)
    ('Dyson V15',           4500.00,  15, 4, 4),
    ('Tefal Tencere Seti',   850.00,  30, 4, 4),
    ('Philips Airfryer',    1800.00,  25, 4, 4),
    -- Sports & Outdoor  (Kategori 5 / SportMax)
    ('Decathlon Bisiklet',  2500.00,  12, 5, 5),
    ('Adidas Futbol Topu',   350.00,  80, 5, 5),
    -- Cosmetics  (Kategori 6 / BeautyCenter)
    ('LOreal Shampoo',       120.00, 200, 6, 6),
    ('MAC Ruj',              450.00, 100, 6, 6),
    -- Toys  (Kategori 7 / ToyLand)
    ('LEGO Creator',        1200.00,  35, 7, 7),
    ('Barbie Bebek',         300.00,  60, 7, 7),
    -- Automotive  (Kategori 8 / AutoParts)
    ('Bosch Aku',           1800.00,  20, 8, 8),
    ('Michelin Lastik',     2200.00,  40, 8, 8);

-- Orders
INSERT INTO Siparis (MUSTERI_ID, TARIH, TOPLAM_TUTAR, ODEME_TURU) VALUES
    (1,  '2024-03-01 10:30:00', 45899.00, 'Kredi Karti'),
    (2,  '2024-03-02 14:15:00',  1849.00, 'Kapida Odeme'),
    (3,  '2024-03-03 09:45:00',   160.00, 'Havale'),
    (4,  '2024-03-04 16:20:00',  5350.00, 'Kredi Karti'),
    (5,  '2024-03-05 11:10:00',  2850.00, 'Kredi Karti'),
    (6,  '2024-03-06 13:30:00', 28750.00, 'Kredi Karti'),
    (8,  '2024-03-07 15:45:00',  1950.00, 'Nakit'),
    (8,  '2024-03-08 12:00:00',   570.00, 'Kapida Odeme'),
    (9,  '2024-03-09 10:15:00',  1575.00, 'Kredi Karti'),
    (10, '2024-03-10 17:30:00',  4950.00, 'Havale');

-- Order Details
INSERT INTO Siparis_Detay (SIPARIS_ID, URUN_ID, ADET, FIYAT) VALUES
    (1,  1,  1, 45000.00),  -- iPhone 15
    (1,  6,  1,   899.00),  -- Levis Jeans
    (2,  6,  1,   899.00),  -- Levis Jeans
    (2,  7,  1,  1200.00),  -- Nike Air Max
    (2,  9,  5,   150.00),  -- H&M T-Shirt x5
    (3,  10, 1,    85.00),  -- Suc ve Ceza
    (3,  11, 1,    75.00),  -- 1984
    (4,  13, 1,  4500.00),  -- Dyson V15
    (4,  14, 1,   850.00),  -- Tefal Tencere Seti
    (5,  16, 1,  2500.00),  -- Decathlon Bisiklet
    (5,  17, 1,   350.00),  -- Adidas Futbol Topu
    (6,  5,  1, 28000.00),  -- iPad Air
    (6,  8,  1,   750.00),  -- Zara Blazer
    (7,  15, 1,  1800.00),  -- Philips Airfryer
    (7,  9,  1,   150.00),  -- H&M T-Shirt
    (8,  18, 1,   120.00),  -- LOreal Shampoo
    (8,  19, 1,   450.00),  -- MAC Ruj
    (9,  20, 1,  1200.00),  -- LEGO Creator
    (9,  21, 1,   300.00),  -- Barbie Bebek
    (9,  11, 1,    75.00),  -- 1984
    (10, 22, 1,  1800.00),  -- Bosch Aku
    (10, 12, 2,    90.00),  -- Simyaci x2
    (10, 23, 1,  2200.00),  -- Michelin Lastik
    (10, 14, 1,   850.00);  -- Tefal Tencere Seti
