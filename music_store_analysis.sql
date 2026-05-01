-- Q1: Who is the senior most employee based on job Title?

SELECT
    first_name,
    last_name,
    levels,
    title
FROM
    employee
ORDER BY   
    levels DESC
LIMIT 
    1;


-- Q2: Top 10 countries with the highest invoices.

SELECT
    billing_country,
    COUNT(*) AS country_counts 
FROM
    invoice
GROUP BY
    billing_country
ORDER BY
    country_counts DESC
LIMIT 10;




-- Q3: What are the top 3 invoice totals?

SELECT
    invoice_id,
    billing_country,
    total
FROM    
    invoice
ORDER BY
    total DESC
LIMIT
    3;


-- Q4: which city has the best customers?

SELECT
    billing_city,
    ROUND(SUM(total)::numeric, 2) AS total_revenue
FROM
    invoice
GROUP BY
    billing_city
ORDER BY
    total_revenue DESC
LIMIT
    1;



-- Q5: Who is the best Customer?

SELECT
    c.customer_id,
    c.first_name,
    c.last_name,
    c.country,
    ROUND(SUM(i.total)::numeric, 2) AS total_spending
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
LIMIT
    1;



-- Q6. Return the email, first name, last name of all Rock music listeners(ordered alphabetically by email)

SELECT  
    DISTINCT c.email AS email,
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
    email ASC;


-- Q7: What are the top 10 Rock bands by number of tracks?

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
LIMIT
    10;


-- Q8: which tracks are longer than the average song length?

SELECT
    name,
    milliseconds
FROM
    track
WHERE  
    milliseconds > 
    (SELECT
        AVG(milliseconds)
    FROM
        track
)
ORDER BY
    milliseconds DESC;


-- Q9: Total amount spent by each customer on the best selling artist?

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


-- Q10: Most popular Music genre for each country.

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


-- Q11: Customer that spent the most for each country.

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