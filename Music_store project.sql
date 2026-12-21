use music_store;

-- who is the senior most employee based on job title?
select * from employee;
WITH RANKED AS
(select *, dense_rank() over(order by levels desc) senior_level from employee) 
SELECT * FROM RANKED WHERE SENIOR_LEVEL = 1;


-- which country have most invoice ?
SELECT * FROM INVOICE; 
SELECT COUNT(BILLING_COUNTRY) COUNT, BILLING_COUNTRY FROM	INVOICE GROUP BY BILLING_COUNTRY ORDER BY COUNT DESC;

-- WHAT ARE TOP 3 VALUE OF TOTAL INVOICE
SELECT * FROM INVOICE;
SELECT TOTAL FROM INVOICE ORDER BY TOTAL DESC LIMIT 3;

-- Which city has the best customers? We would like to throw a promotional 
-- Music Festival in the city we made the most money. Write a query that returns one 
-- city that has the highest sum of invoice totals. Return both the city name & sum of all invoice totals
SELECT * FROM INVOICE;
SELECT ROUND(SUM(TOTAL),2) AS INVOICE_CITY, BILLING_CITY FROM INVOICE group by BILLING_CITY
ORDER BY INVOICE_CITY DESC;


-- Who is the best customer? The customer who has spent the most money will be declared the best customer.
--  Write a query that returns the person who has spent the most money.

SELECT * FROM CUSTOMER;
SELECT * FROM INVOICE;

SELECT C.CUSTOMER_ID, CONCAT_WS(" ",C.FIRST_NAME, C.LAST_NAME) AS CUSTOMER_NAME, ROUND(SUM(I.TOTAL),2) I_TOTAL FROM CUSTOMER C
JOIN INVOICE I
ON C.CUSTOMER_ID = I.CUSTOMER_ID
GROUP BY C.CUSTOMER_ID,C.FIRST_NAME, C.LAST_NAME ORDER BY I_TOTAL DESC LIMIT 1;

--  Write query to return the email, first name, last name, & Genre of all Rock Music listeners.
--  Return your list ordered alphabetically by email starting with A

SELECT * FROM CUSTOMER;
SELECT * FROM GENRE;

SELECT * FROM TRACK; 

SELECT distinct C.EMAIL,C.FIRST_NAME, C.LAST_NAME FROM CUSTOMER C
JOIN INVOICE I ON I.CUSTOMER_ID = C.CUSTOMER_ID
JOIN INVOICE_LINE IL ON IL.INVOICE_ID = I.INVOICE_ID
WHERE TRACK_ID IN(
SELECT TRACK_ID FROM TRACK T
JOIN GENRE G ON G.GENRE_ID = T.GENRE_ID
WHERE G.NAME LIKE 'Rock')
ORDER BY C.EMAIL;

-- Q2: Let's invite the artists who have written the most rock music in our dataset. 
-- Write a query that returns the Artist name and total track count of the top 10 rock bands 

SELECT A.ARTIST_ID, A.NAME, COUNT(T.TRACK_ID) AS NUMBER_OF_SONGS
FROM TRACK T
JOIN ALBUM AL ON T.ALBUM_ID = AL.ALBUM_ID
JOIN ARTIST A ON A.ARTIST_ID = AL.ARTIST_ID
JOIN GENRE G ON G.GENRE_ID = T.GENRE_ID
WHERE G.NAME LIKE 'Rock'
GROUP BY A.ARTIST_ID
ORDER BY NUMBER_OF_SONGS DESC;


-- Return all the track names that have a song length longer than the average song length. 
-- Return the Name and Milliseconds for each track. Order by the song length with the longest songs listed first.

SELECT NAME, MILLISECONDS FROM TRACK WHERE MILLISECONDS >
(SELECT AVG(MILLISECONDS) AS AVG_TRACK_LENGTH FROM TRACK)
ORDER BY MILLISECONDS DESC;

-- Find how much amount spent by each customer on artists? 
-- Write a query to return customer name, artist name and total spent

WITH BEST_SELLING_ARTIST AS (
	SELECT ARTIST.ARTIST_ID AS ARTIST_ID, ARTIST.NAME AS ARTIST_NAME,
    SUM(INVOICE_LINE.UNIT_PRICE*INVOICE_LINE.QUANTITY) AS TOTAL_SALES
    FROM INVOICE_LINE
    JOIN TRACK ON TRACK.TRACK_ID = INVOICE_LINE.TRACK_ID
    JOIN ALBUM ON ALBUM.ALBUM_ID = TRACK.ALBUM_ID
    JOIN ARTIST ON ARTIST.ARTIST_ID = ALBUM.ARTIST_ID
    GROUP BY ARTIST.ARTIST_ID, ARTIST.NAME
ORDER BY TOTAL_SALES DESC
LIMIT 1
)
SELECT C.CUSTOMER_ID, C.FIRST_NAME, C.LAST_NAME, BSA.ARTIST_NAME,
SUM(IL.UNIT_PRICE*IL.QUANTITY) AS AMOUNT_SPENT
FROM INVOICE I
JOIN CUSTOMER C ON C.CUSTOMER_ID = I.CUSTOMER_ID
JOIN INVOICE_LINE IL ON IL.INVOICE_ID = I.INVOICE_ID
JOIN TRACK T ON T.TRACK_ID = IL.TRACK_ID
JOIN ALBUM A ON A.ALBUM_ID = T.ALBUM_ID
JOIN BEST_SELLING_ARTIST BSA ON BSA.ARTIST_ID = A.ARTIST_ID
group by 1,2,3,4
order by 5 DESC;


-- Q2: We want to find out the most popular music Genre for each country. 
-- We determine the most popular genre as the genre with the highest amount of purchases.
-- Write a query that returns each country along with the top Genre. 
-- For countries where the maximum number of purchases is shared return all Genres. 


WITH POPULAR_GENRE AS (
	SELECT SUM(IL.QUANTITY) AS PURCHASE, C.COUNTRY, G.NAME AS GENRE_NAME, G.GENRE_ID,
    row_number() OVER(PARTITION BY C.COUNTRY ORDER BY SUM(IL.QUANTITY) DESC) AS ROW_NUM
    FROM INVOICE_LINE IL
    JOIN INVOICE I ON I.INVOICE_ID = IL.INVOICE_ID
    JOIN CUSTOMER C ON C.CUSTOMER_ID = I.CUSTOMER_ID
    JOIN TRACK T ON T.TRACK_ID = IL.TRACK_ID
    JOIN GENRE G ON G.GENRE_ID = T.GENRE_ID
    GROUP BY 2,3,4
    ORDER BY 2 ASC, 1 DESC
)
SELECT * FROM POPULAR_GENRE WHERE ROW_NUM = 1;

-- Write a query that determines the customer that has spent the most on music for each country. 
-- Write a query that returns the country along with the top customer and how much they spent. 
-- For countries where the top amount spent is shared, provide all customers who spent this amount

WITH CUSTOMER_WITH_COUNTRY AS(
	SELECT C.CUSTOMER_ID, C.FIRST_NAME, C.LAST_NAME, BILLING_COUNTRY, SUM(TOTAL) AS TOTAL_SPENDING,
    row_number() OVER(PARTITION BY BILLING_COUNTRY ORDER BY SUM(TOTAL) DESC) AS ROW_NUM
    FROM INVOICE I
    JOIN CUSTOMER C ON C.CUSTOMER_ID = I.CUSTOMER_ID
    GROUP BY 1,2,3,4
    ORDER BY 4 ASC, 5 DESC)
    
    SELECT * FROM CUSTOMER_WITH_COUNTRY WHERE ROW_NUM = 1;