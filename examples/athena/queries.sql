-- Sample Athena queries

-- Inspect latest ratings (curated_zone)
SELECT *
FROM curated_zone.ratings
LIMIT 20;

-- Average rating by product
SELECT productcode, AVG(productrating) AS avg_rating
FROM curated_zone.ratings
GROUP BY 1
ORDER BY 2 DESC
LIMIT 20;

-- ML-ready slice
SELECT customerNumber, productCode, productLine, MSRP, buyPrice
FROM curated_zone.ratings_for_ml
LIMIT 50;

