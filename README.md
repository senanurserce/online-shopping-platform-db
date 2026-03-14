# Online Shopping Platform — Database Project

A relational database project built with **SQL Server (T-SQL)** that models a full e-commerce platform including customers, products, sellers, categories, orders, and order details.

---

## Entity-Relationship Diagram

![ER Diagram](assets/erdiagram.png)

---

## Database Schema

| Table | Description | Records |
|---|---|---|
| `Kategori` | Product categories | 8 |
| `Satici` | Sellers | 8 |
| `Musteri` | Customers | 10 |
| `Urun` | Products | 23 |
| `Siparis` | Orders | 10 |
| `Siparis_Detay` | Order line items | 24 |

### Relationships

```
Kategori  (1) ──< (N)  Urun
Satici    (1) ──< (N)  Urun
Musteri   (1) ──< (N)  Siparis
Siparis   (1) ──< (N)  Siparis_Detay
Urun      (1) ──< (N)  Siparis_Detay
```

### Key Constraints
- `Urun.FIYAT` — must be greater than 0
- `Urun.STOK` — cannot be negative
- `Siparis.ODEME_TURU` — restricted to: `Kredi Karti`, `Nakit`, `Havale`, `Kapida Odeme`
- `Siparis_Detay (SIPARIS_ID, URUN_ID)` — unique composite key to prevent duplicate line items

---

## Project Structure

```
online-alisveris-platformu/
├── sql/
│   ├── 01_create_database.sql    # Schema + seed data
│   └── 02_queries_and_updates.sql # DML + reports + advanced queries
├── assets/
│   └── erdiagram.png             # ER diagram
├── docs/
│   └── bitirme_projesi_dokumantasyon.pdf
├── .gitignore
└── README.md
```

---

## SQL Features Covered

**DDL**
- `CREATE DATABASE`, `CREATE TABLE`
- Primary keys, foreign keys, unique constraints, check constraints
- `IDENTITY` columns, `DEFAULT` values

**DML**
- `INSERT`, `UPDATE`, `DELETE`, `TRUNCATE`
- Safe TRUNCATE demo using a temporary table

**Queries**
- `SELECT`, `WHERE`, `ORDER BY`, `GROUP BY`
- `JOIN`, `LEFT JOIN` (unsold products, inactive customers)
- Subqueries (orders above average value)
- `DISTINCT`, `TOP N`
- Aggregate functions: `COUNT`, `SUM`, `AVG`
- Date functions: `MONTH()`, `GETDATE()`

---

## Getting Started

1. Open **SQL Server Management Studio (SSMS)** or **Azure Data Studio**
2. Run `sql/01_create_database.sql` to create and populate the database
3. Run `sql/02_queries_and_updates.sql` to execute updates and reports

> Requires SQL Server 2016+ or any compatible T-SQL engine.

---

## Sample Queries

**Top 5 best-selling products:**
```sql
SELECT TOP 5
    URUN_ID,
    SUM(ADET) AS Toplam_Satis_Adedi
FROM Siparis_Detay
GROUP BY URUN_ID
ORDER BY Toplam_Satis_Adedi DESC;
```

**Customers who never placed an order:**
```sql
SELECT M.ID, M.AD, M.SOYAD
FROM Musteri M
LEFT JOIN Siparis S ON M.ID = S.MUSTERI_ID
WHERE S.ID IS NULL;
```

**Orders above average order value:**
```sql
SELECT ID, TOPLAM_TUTAR
FROM Siparis
WHERE TOPLAM_TUTAR > (SELECT AVG(TOPLAM_TUTAR) FROM Siparis)
ORDER BY TOPLAM_TUTAR DESC;
```
