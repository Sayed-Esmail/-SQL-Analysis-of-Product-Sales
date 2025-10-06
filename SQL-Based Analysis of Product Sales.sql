--Top 10 Tracks by Revenue
SELECT 
    t.Name AS Track,
    al.Title AS Album,
    ar.Name AS Artist,
    SUM(il.UnitPrice * il.Quantity) AS Revenue
FROM InvoiceLine il
JOIN Track t ON il.TrackId = t.TrackId
JOIN Album al ON t.AlbumId = al.AlbumId
JOIN Artist ar ON al.ArtistId = ar.ArtistId
GROUP BY t.Name, al.Title, ar.Name
ORDER BY Revenue DESC
LIMIT 10;
------------------------
--Top 5 Artists by Revenue per Country
WITH ArtistRevenue AS (
    SELECT 
        c.Country,
        ar.Name AS Artist,
        ROUND(SUM(il.UnitPrice * il.Quantity),2) AS Revenue,
        RANK() OVER (
            PARTITION BY c.Country ORDER BY SUM(il.UnitPrice * il.Quantity) DESC
        ) AS Rank
    FROM InvoiceLine il
    JOIN Invoice i ON il.InvoiceId = i.InvoiceId
    JOIN Customer c ON i.CustomerId = c.CustomerId
    JOIN Track t ON il.TrackId = t.TrackId
    JOIN Album al ON t.AlbumId = al.AlbumId
    JOIN Artist ar ON al.ArtistId = ar.ArtistId
    GROUP BY c.Country, ar.Name
)
SELECT * FROM ArtistRevenue WHERE Rank <= 5
ORDER BY Country, Rank;

----------------------------
--Customer Lifetime Value
SELECT 
    c.CustomerId,
    c.FirstName || ' ' || c.LastName AS CustomerName,
    SUM(i.Total) AS LifetimeValue,
    COUNT(i.InvoiceId) AS NumberOfPurchases,
    ROUND(AVG(i.Total),2) AS AvgOrderValue
FROM Customer c
JOIN Invoice i ON c.CustomerId = i.CustomerId
GROUP BY c.CustomerId
ORDER BY LifetimeValue DESC
LIMIT 10;
---------------------------
--Monthly Revenue + Growth Rate
WITH MonthlyRevenue AS (
    SELECT 
        strftime('%Y-%m', i.InvoiceDate) AS Month,
        SUM(i.Total) AS Revenue
    FROM Invoice i
    GROUP BY strftime('%Y-%m', i.InvoiceDate)
)
SELECT 
    Month,
    Revenue,
    ROUND(
        (Revenue - LAG(Revenue,1) OVER (ORDER BY Month)) * 100.0 
        / LAG(Revenue,1) OVER (ORDER BY Month), 2
    ) AS GrowthRatePercent
FROM MonthlyRevenue;
------------------------------------
--Most Popular Genre per Country
WITH GenreSales AS (
    SELECT 
        c.Country,
        g.Name AS Genre,
        COUNT(il.InvoiceLineId) AS Sales,
        RANK() OVER (
            PARTITION BY c.Country ORDER BY COUNT(il.InvoiceLineId) DESC
        ) AS Rank
    FROM InvoiceLine il
    JOIN Invoice i ON il.InvoiceId = i.InvoiceId
    JOIN Customer c ON i.CustomerId = c.CustomerId
    JOIN Track t ON il.TrackId = t.TrackId
    JOIN Genre g ON t.GenreId = g.GenreId
    GROUP BY c.Country, g.Name
)
SELECT Country, Genre, Sales
FROM GenreSales
WHERE Rank = 1
ORDER BY Country;
-----------------------------
--Average Revenue Per Artist Album
SELECT 
    ar.Name AS Artist,
    al.Title AS Album,
    ROUND(SUM(il.UnitPrice * il.Quantity),2) AS AlbumRevenue,
    ROUND(AVG(SUM(il.UnitPrice * il.Quantity)) 
          OVER (PARTITION BY ar.Name),2) AS AvgArtistAlbumRevenue
FROM InvoiceLine il
JOIN Track t ON il.TrackId = t.TrackId
JOIN Album al ON t.AlbumId = al.AlbumId
JOIN Artist ar ON al.ArtistId = ar.ArtistId
GROUP BY ar.Name, al.Title
ORDER BY Artist, AlbumRevenue DESC;
------------------------------
--Churn Analysis (Inactive Customers)
SELECT 
    c.CustomerId,
    c.FirstName || ' ' || c.LastName AS CustomerName,
    MAX(i.InvoiceDate) AS LastPurchaseDate
FROM Customer c
LEFT JOIN Invoice i ON c.CustomerId = i.CustomerId
GROUP BY c.CustomerId
HAVING DATE(LastPurchaseDate) < DATE('2012-01-01')
ORDER BY LastPurchaseDate ASC;
-------------------------
--Top 3 Customers per Country by Revenue
WITH CustomerRevenue AS (
    SELECT 
        c.Country,
        c.CustomerId,
        c.FirstName || ' ' || c.LastName AS CustomerName,
        SUM(i.Total) AS Revenue,
        RANK() OVER (
            PARTITION BY c.Country ORDER BY SUM(i.Total) DESC
        ) AS Rank
    FROM Customer c
    JOIN Invoice i ON c.CustomerId = i.CustomerId
    GROUP BY c.Country, c.CustomerId
)
SELECT * FROM CustomerRevenue WHERE Rank <= 3
ORDER BY Country, Rank;
-------------------------
--Sales Distribution by Media Type
SELECT 
    mt.Name AS MediaType,
    COUNT(il.InvoiceLineId) AS TotalSales,
    SUM(il.UnitPrice * il.Quantity) AS Revenue
FROM InvoiceLine il
JOIN Track t ON il.TrackId = t.TrackId
JOIN MediaType mt ON t.MediaTypeId = mt.MediaTypeId
GROUP BY mt.Name
ORDER BY Revenue DESC;
------------------------
--Employees’ Customers & Their Revenue
SELECT 
    e.FirstName || ' ' || e.LastName AS Employee,
    COUNT(DISTINCT c.CustomerId) AS NumberOfCustomers,
    ROUND(SUM(i.Total),2) AS TotalRevenue
FROM Employee e
JOIN Customer c ON e.EmployeeId = c.SupportRepId
JOIN Invoice i ON c.CustomerId = i.CustomerId
GROUP BY e.EmployeeId
ORDER BY TotalRevenue DESC;

