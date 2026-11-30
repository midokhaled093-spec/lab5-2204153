USE library;

-- Colombia has an author but NO publisher; USA has a publisher but no author
INSERT INTO author (author_id, name, country) VALUES
 (1,'Naguib Mahfouz','Egypt'),
 (2,'Taha Hussein','Egypt'),
 (3,'George Orwell','UK'),
 (4,'Jane Austen','UK'),
 (5,'Haruki Murakami','Japan'),
 (6,'Gabriel Garcia Marquez','Colombia');

INSERT INTO publisher (publisher_id, name, country) VALUES
 (1,'Dar El Shorouk','Egypt'),
 (2,'Penguin Books','UK'),
 (3,'Vintage','USA'),
 (4,'Kodansha','Japan');

INSERT INTO category (category_id, name) VALUES
 (1,'Fiction'), (2,'Classics'), (3,'Non-fiction');

-- Average price = 14.68, so books 1,2,7,8,9 cost more than the average
-- Fiction has 9.50 .. 20.00 (different prices)
INSERT INTO book (book_id, title, price, publish_year, author_id, publisher_id, category_id) VALUES
 (1,'Palace Walk',18.00,1956,1,1,2),
 (2,'Children of the Alley',15.50,1959,1,1,1),
 (3,'The Days',12.00,1929,2,1,3),
 (4,'1984',14.00,1949,3,2,2),
 (5,'Animal Farm',9.50,1945,3,2,1),
 (6,'Pride and Prejudice',11.00,1813,4,2,2),
 (7,'Norwegian Wood',16.00,1987,5,4,1),
 (8,'Kafka on the Shore',20.00,2002,5,3,1),
 (9,'One Hundred Years of Solitude',22.00,1967,6,3,2),
 (10,'Homage to Catalonia',13.00,1938,3,2,3),
 (11,'Emma',10.50,1815,4,2,2);

-- Members 5 and 6 never borrowed; member 1 has 4 loans (average is 1.5)
INSERT INTO member (member_id, name, email, join_date) VALUES
 (1,'Ahmed Khaled','ahmed@example.com','2026-01-10'),
 (2,'Mona Adel','mona@example.com','2026-02-14'),
 (3,'Omar Hassan','omar@example.com','2026-03-01'),
 (4,'Sara Ali','sara@example.com','2026-04-20'),
 (5,'Youssef Nabil','youssef@example.com','2026-05-05'),
 (6,'Laila Samir','laila@example.com','2026-06-18');

-- Books 3, 10 and 11 were never borrowed
INSERT INTO loan (loan_id, book_id, member_id, loan_date, return_date) VALUES
 (1,1,1,'2026-09-01','2026-09-15'),
 (2,4,1,'2026-09-10','2026-09-24'),
 (3,8,1,'2026-10-01',NULL),
 (4,2,1,'2026-10-05','2026-10-19'),
 (5,4,2,'2026-09-12','2026-09-26'),
 (6,7,2,'2026-10-02','2026-10-16'),
 (7,9,3,'2026-09-20','2026-10-04'),
 (8,1,4,'2026-10-10','2026-10-24'),
 (9,6,4,'2026-10-11',NULL);

-- 10 reviews, average of all ratings = 4.0
-- Books without review: 3, 5, 10, 11. Book 1 (avg 4.67) and book 9 (avg 5) are above 4.0
-- Books 1 and 4 have reviews with different ratings
INSERT INTO review (review_id, book_id, member_id, rating, review_date) VALUES
 (1,1,1,5,'2026-09-16'),
 (2,1,2,4,'2026-09-20'),
 (3,4,1,5,'2026-09-25'),
 (4,4,3,3,'2026-09-28'),
 (5,8,1,4,'2026-10-10'),
 (6,9,3,5,'2026-10-06'),
 (7,7,2,3,'2026-10-17'),
 (8,2,1,2,'2026-10-20'),
 (9,6,4,4,'2026-10-15'),
 (10,1,4,5,'2026-10-25');
