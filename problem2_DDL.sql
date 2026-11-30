-- Problem 2: LIBRARY database (Lab 4 tables + the new REVIEW table)
DROP DATABASE IF EXISTS library;
CREATE DATABASE library;
USE library;

CREATE TABLE author (
    author_id INT AUTO_INCREMENT PRIMARY KEY,
    name      VARCHAR(100) NOT NULL,
    country   VARCHAR(50)  NOT NULL
);

CREATE TABLE publisher (
    publisher_id INT AUTO_INCREMENT PRIMARY KEY,
    name         VARCHAR(100) NOT NULL,
    country      VARCHAR(50)  NOT NULL
);

CREATE TABLE category (
    category_id INT AUTO_INCREMENT PRIMARY KEY,
    name        VARCHAR(50) NOT NULL UNIQUE
);

CREATE TABLE book (
    book_id      INT AUTO_INCREMENT PRIMARY KEY,
    title        VARCHAR(150) NOT NULL,
    price        DECIMAL(8,2) NOT NULL CHECK (price >= 0),
    publish_year INT,
    author_id    INT NOT NULL,
    publisher_id INT NOT NULL,
    category_id  INT NOT NULL,
    FOREIGN KEY (author_id)    REFERENCES author(author_id)       ON DELETE CASCADE,
    FOREIGN KEY (publisher_id) REFERENCES publisher(publisher_id) ON DELETE CASCADE,
    FOREIGN KEY (category_id)  REFERENCES category(category_id)   ON DELETE CASCADE
);

CREATE TABLE member (
    member_id INT AUTO_INCREMENT PRIMARY KEY,
    name      VARCHAR(100) NOT NULL,
    email     VARCHAR(100) NOT NULL UNIQUE,
    join_date DATE NOT NULL
);

CREATE TABLE loan (
    loan_id     INT AUTO_INCREMENT PRIMARY KEY,
    book_id     INT NOT NULL,
    member_id   INT NOT NULL,
    loan_date   DATE NOT NULL,
    return_date DATE,
    FOREIGN KEY (book_id)   REFERENCES book(book_id)     ON DELETE CASCADE,
    FOREIGN KEY (member_id) REFERENCES member(member_id) ON DELETE CASCADE
);

-- NEW in Lab 5
CREATE TABLE review (
    review_id   INT AUTO_INCREMENT PRIMARY KEY,
    book_id     INT NOT NULL,
    member_id   INT NOT NULL,
    rating      TINYINT NOT NULL,
    review_date DATE NOT NULL,
    CONSTRAINT chk_rating CHECK (rating BETWEEN 1 AND 5),
    CONSTRAINT uq_review UNIQUE (book_id, member_id),
    FOREIGN KEY (book_id)   REFERENCES book(book_id)     ON DELETE CASCADE,
    FOREIGN KEY (member_id) REFERENCES member(member_id) ON DELETE CASCADE
);

-- Bonus: the join of the catalogue page, saved as a view
CREATE VIEW book_details AS
SELECT b.book_id, b.title, b.price, b.publish_year,
       a.author_id,    a.name AS author_name,    a.country AS author_country,
       p.publisher_id, p.name AS publisher_name, p.country AS publisher_country,
       c.category_id,  c.name AS category_name
FROM book b
JOIN author a    ON a.author_id    = b.author_id
JOIN publisher p ON p.publisher_id = b.publisher_id
JOIN category c  ON c.category_id  = b.category_id;
