-- The SQL of every page of the website. The Flask site reads this file,
-- so each query starts with a comment of the form "-- F2.x" or "-- F2.x (a)".
USE library;

-- F2.1 Above the average (scalar subquery, uses the view book_details)
SELECT title, price,
       (SELECT ROUND(AVG(price), 2) FROM book_details) AS avg_price
FROM book_details
WHERE price > (SELECT AVG(price) FROM book_details)
ORDER BY price DESC;

-- F2.2 (a) Books that were never borrowed
SELECT b.book_id, b.title
FROM book b
WHERE NOT EXISTS (SELECT * FROM loan l WHERE l.book_id = b.book_id);

-- F2.2 (b) Members who never borrowed a book
SELECT m.member_id, m.name
FROM member m
WHERE NOT EXISTS (SELECT * FROM loan l WHERE l.member_id = m.member_id);

-- F2.3 (a) Most expensive book of each category (correlated subquery, uses book_details)
SELECT bd.category_name, bd.title, bd.price
FROM book_details bd
WHERE bd.price = (SELECT MAX(x.price) FROM book_details x WHERE x.category_id = bd.category_id)
ORDER BY bd.category_name;

-- F2.3 (b) Books that cost more than the average price of their own category
SELECT bd.category_name, bd.title, bd.price
FROM book_details bd
WHERE bd.price > (SELECT AVG(x.price) FROM book_details x WHERE x.category_id = bd.category_id)
ORDER BY bd.category_name, bd.price DESC;

-- F2.4 (a) Members with more loans than the average member (derived tables)
SELECT t.member_id, t.name, t.loans, ROUND(a.avg_loans, 2) AS avg_loans
FROM (SELECT m.member_id, m.name, COUNT(l.loan_id) AS loans
      FROM member m LEFT JOIN loan l ON l.member_id = m.member_id
      GROUP BY m.member_id, m.name) t
CROSS JOIN (SELECT AVG(c.loans) AS avg_loans
            FROM (SELECT COUNT(l.loan_id) AS loans
                  FROM member m LEFT JOIN loan l ON l.member_id = m.member_id
                  GROUP BY m.member_id) c) a
WHERE t.loans > a.avg_loans
ORDER BY t.loans DESC;

-- F2.4 (b) Authors with at least one book that was borrowed (EXISTS)
SELECT a.author_id, a.name
FROM author a
WHERE EXISTS (SELECT * FROM book b JOIN loan l ON l.book_id = b.book_id
              WHERE b.author_id = a.author_id);

-- F2.5 (a) Every book with its number of reviews, average rating and label
SELECT b.book_id, b.title,
       COUNT(r.review_id) AS num_reviews,
       COALESCE(ROUND(AVG(r.rating), 2), 0) AS avg_rating,
       CASE WHEN COUNT(r.review_id) = 0 THEN 'No review'
            WHEN AVG(r.rating) >= 4.5 THEN 'Excellent'
            WHEN AVG(r.rating) >= 3.5 THEN 'Good'
            ELSE 'Fair' END AS label
FROM book b LEFT JOIN review r ON r.book_id = b.book_id
GROUP BY b.book_id, b.title
ORDER BY avg_rating DESC, b.title;

-- F2.5 (b) Books whose average rating is higher than the average of all ratings
SELECT b.book_id, b.title, ROUND(AVG(r.rating), 2) AS avg_rating
FROM book b JOIN review r ON r.book_id = b.book_id
GROUP BY b.book_id, b.title
HAVING AVG(r.rating) > (SELECT AVG(rating) FROM review)
ORDER BY avg_rating DESC;

-- F2.6 (a) Countries of authors and publishers, each once (UNION)
SELECT country FROM author
UNION
SELECT country FROM publisher
ORDER BY country;

-- F2.6 (b) Countries that have both an author and a publisher (INTERSECT)
SELECT country FROM author
INTERSECT
SELECT country FROM publisher
ORDER BY country;

-- F2.6 (c) Countries that have an author but no publisher (EXCEPT)
SELECT country FROM author
EXCEPT
SELECT country FROM publisher
ORDER BY country;

-- F2.6 (d) Authors and members in one list
SELECT name, 'Author' AS type FROM author
UNION
SELECT name, 'Member' FROM member
ORDER BY name;
