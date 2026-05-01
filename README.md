# 🎵 Music Store Data Analysis — SQL Portfolio Project

![PostgreSQL](https://img.shields.io/badge/PostgreSQL-316192?style=for-the-badge&logo=postgresql&logoColor=white)
![SQL](https://img.shields.io/badge/SQL-Data%20Analysis-blue?style=for-the-badge)
![Status](https://img.shields.io/badge/Status-Completed-brightgreen?style=for-the-badge)

## 📌 Project Overview

This project analyzes the **Chinook Digital Music Store** database using PostgreSQL. The goal is to answer real-world business questions that a data analyst might face — ranging from customer behavior and sales performance to genre popularity and artist revenue.

The analysis is structured across three difficulty levels: **Easy**, **Medium**, and **Advanced**, progressively using more complex SQL concepts such as joins, subqueries, CTEs, and window functions.

---

## 🗄️ Database Schema

The Chinook database consists of **11 tables** representing a digital music store:

![Schema Diagram](schema_diagram.png)

| Table | Description |
|---|---|
| `artist` | Music artists |
| `album` | Albums linked to artists |
| `track` | Individual tracks with price, duration and genre |
| `genre` | Music genres (Rock, Jazz, Metal etc.) |
| `media_type` | Format of the track (MP3, AAC etc.) |
| `employee` | Store staff with hierarchy levels |
| `customer` | Music buyers from around the world |
| `invoice` | Customer purchases with billing info |
| `invoice_line` | Individual line items within each invoice |
| `playlist` | Named collections of tracks |
| `playlist_track` | Bridge table between playlists and tracks |

---

## 🎯 Business Questions & Solutions

---

#### Q1. Who is the senior most employee based on job title?

> Identifying the most senior staff member by their internal level ranking.

```sql
SELECT
    first_name,
    last_name,
    title,
    levels
FROM
    employee
ORDER BY
    levels DESC
LIMIT 1;
```

---

#### Q2. Which countries have the most invoices?

> Understanding which markets are generating the most transactions.

```sql
SELECT
    billing_country,
    COUNT(*) AS total_invoices
FROM
    invoice
GROUP BY
    billing_country
ORDER BY
    total_invoices DESC;
```

---

#### Q3. What are the top 3 invoice totals?

> Identifying the highest value transactions in the store.

```sql
SELECT
    invoice_id,
    billing_country,
    total
FROM
    invoice
ORDER BY
    total DESC
LIMIT 3;
```

---

#### Q4. Which city has the best customers?

> Finding the city that generated the most revenue — useful for planning promotional events.

```sql
SELECT
    billing_city,
    ROUND(SUM(total)::NUMERIC, 2) AS invoice_total
FROM
    invoice
GROUP BY
    billing_city
ORDER BY
    invoice_total DESC
LIMIT 1;
```

💡 **Insight:** If Chinook were to host a promotional music festival, **Prague** would be the ideal city with the highest revenue generated.

---

#### Q5. Who is the best customer?

> The customer who has spent the most money overall — the store's most valuable customer.

```sql
SELECT
    c.customer_id,
    c.first_name,
    c.last_name,
    c.country,
    ROUND(SUM(i.total)::NUMERIC, 2) AS total_spending
FROM
    invoice i
JOIN
    customer c ON i.customer_id = c.customer_id
GROUP BY
    c.customer_id,
    c.first_name,
    c.last_name,
    c.country
ORDER BY
    total_spending DESC
LIMIT 1;
```


---

#### Q6. Find all Rock music listeners

> Return the email, first name, last name and genre of all Rock music listeners, ordered alphabetically by email.

```sql
SELECT
    DISTINCT c.email AS Email,
    c.first_name AS First_name,
    c.last_name AS Last_name,
    g.name AS genre
FROM
    customer c
JOIN
    invoice i ON c.customer_id = i.customer_id
JOIN
    invoice_line il ON i.invoice_id = il.invoice_id
JOIN
    track t ON il.track_id = t.track_id
JOIN
    genre g ON t.genre_id = g.genre_id
WHERE
    g.name = 'Rock'
ORDER BY
    Email;
```

---

#### Q7. Who are the top 10 rock bands by number of tracks?

> Identifying the most prolific Rock artists in the store's catalog.

```sql
SELECT
    a.name AS rock_bands,
    COUNT(t.name) AS track_per_artist
FROM
    artist a
JOIN
    album ab ON a.artist_id = ab.artist_id
JOIN
    track t ON ab.album_id = t.album_id
JOIN
    genre g ON t.genre_id = g.genre_id
WHERE
    g.name = 'Rock'
GROUP BY
    rock_bands
ORDER BY
    track_per_artist DESC
LIMIT 10;
```

💡 **Insight:** **Led Zeppelin** leads with 114 Rock tracks, making them the most represented Rock artist in the catalog.

---

#### Q8. Which tracks are longer than the average song length?

> Finding tracks that exceed the average duration — useful for identifying extended or live recordings.

```sql
SELECT
    name,
    milliseconds
FROM
    track
WHERE
    milliseconds > (
        SELECT AVG(milliseconds)
        FROM track
    )
ORDER BY
    milliseconds DESC;
```

---

---

#### Q9. How much did each customer spend on the best selling artist?

> Using a CTE to first identify the best selling artist, then calculate how much each customer spent on them.

```sql
WITH best_selling_artist AS (
    SELECT
        a.artist_id,
        a.name AS artist_name,
        ROUND(SUM(il.unit_price * il.quantity)::NUMERIC, 2) AS total_sales
    FROM
        artist a
    JOIN
        album ab ON a.artist_id = ab.artist_id
    JOIN
        track t ON ab.album_id = t.album_id
    JOIN
        invoice_line il ON t.track_id = il.track_id
    GROUP BY
        a.artist_id, a.name
    ORDER BY
        total_sales DESC
    LIMIT 1
)
SELECT
    c.first_name,
    c.last_name,
    bsa.artist_name,
    ROUND(SUM(il.unit_price * il.quantity)::NUMERIC, 2) AS total_spent
FROM
    customer c
JOIN
    invoice i ON c.customer_id = i.customer_id
JOIN
    invoice_line il ON i.invoice_id = il.invoice_id
JOIN
    track t ON il.track_id = t.track_id
JOIN
    album ab ON t.album_id = ab.album_id
JOIN
    best_selling_artist bsa ON ab.artist_id = bsa.artist_id
GROUP BY
    c.first_name, c.last_name, bsa.artist_name
ORDER BY
    total_spent DESC;
```

---

#### Q10. What is the most popular music genre for each country?

> Using window functions to find the top genre per country. Where two genres are tied, both are returned.

```sql
WITH popular_genre AS (
    SELECT
        c.country,
        g.name AS genre,
        COUNT(il.quantity) AS purchases,
        ROW_NUMBER() OVER (
            PARTITION BY c.country
            ORDER BY COUNT(il.quantity) DESC
        ) AS row_no
    FROM
        customer c
    JOIN
        invoice i ON c.customer_id = i.customer_id
    JOIN
        invoice_line il ON i.invoice_id = il.invoice_id
    JOIN
        track t ON il.track_id = t.track_id
    JOIN
        genre g ON t.genre_id = g.genre_id
    GROUP BY
        c.country, g.name
)
SELECT
    country,
    genre,
    purchases
FROM
    popular_genre
WHERE
    row_no = 1
ORDER BY
    country;
```

💡 **Insight:** **Rock** dominates as the most popular genre across the majority of countries.

---

#### Q11. Who is the top spending customer in each country?

> Identifying the highest value customer per country using window functions.

```sql
WITH customer_spending AS (
    SELECT
        c.customer_id,
        c.first_name,
        c.last_name,
        c.country,
        ROUND(SUM(i.total)::NUMERIC, 2) AS total_spent,
        ROW_NUMBER() OVER (
            PARTITION BY c.country
            ORDER BY SUM(i.total) DESC
        ) AS row_no
    FROM
        customer c
    JOIN
        invoice i ON c.customer_id = i.customer_id
    GROUP BY
        c.customer_id, c.first_name, c.last_name, c.country
)
SELECT
    country,
    first_name,
    last_name,
    total_spent
FROM
    customer_spending
WHERE
    row_no = 1
ORDER BY
    country;
```

---

## 🛠️ SQL Concepts Used

| Concept | Questions |
|---|---|
| `SELECT`, `WHERE`, `ORDER BY`, `LIMIT` | Q1, Q3 |
| `COUNT`, `GROUP BY` | Q2 |
| `SUM`, `ROUND` | Q4, Q5 |
| `JOIN` (multiple tables) | Q5, Q6, Q7, Q9, Q10, Q11 |
| `DISTINCT` | Q6 |
| Subquery | Q8 |
| CTE (`WITH`) | Q9, Q10, Q11 |
| Window Functions (`ROW_NUMBER`, `PARTITION BY`, `OVER`) | Q10, Q11 |

---

## Project Structure

```
Music_Store_Data_Analysis/
│
├── Dataset/
│   ├── album.csv
│   ├── artist.csv
│   ├── customer.csv
│   ├── employee.csv
│   ├── genre.csv
│   ├── invoice.csv
│   ├── invoice_line.csv
│   ├── media_type.csv
│   ├── playlist.csv
│   ├── playlist_track.csv
│   └── track.csv
│
├── schema_diagram.png
├── chinook_schema.sql
├── music_store_analysis.sql
└── README.md
```

---

## ⚙️ How to Run This Project

**Prerequisites:**
- PostgreSQL installed
- VS Code with PostgreSQL extension

**Steps:**
1. Clone this repository
2. Create the database: `createdb chinook`
3. Run `chinook_schema.sql` to create all tables
4. Import CSVs using `\copy` commands in psql
5. Run queries from `music_store_analysis.sql` in VS Code

---

##  Author

**James Halam**
- GitHub: [@Jamesranglong](https://github.com/Jamesranglong)
- LinkedIn: [@James Halam](https://www.linkedin.com/in/jameshalam/)

---

## 📝 License

This project is open source and available under the [MIT License](LICENSE).
