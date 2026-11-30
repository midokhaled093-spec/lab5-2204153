-- Problem 1: COMPANY database (same schema as Lab 4, no new table)
DROP DATABASE IF EXISTS company;
CREATE DATABASE company;
USE company;

CREATE TABLE department (
    Dnumber        INT PRIMARY KEY,
    Dname          VARCHAR(50) NOT NULL UNIQUE,
    mgr_ssn        CHAR(9),
    mgr_start_date DATE
);

CREATE TABLE employee (
    ssn       CHAR(9) PRIMARY KEY,
    fname     VARCHAR(30) NOT NULL,
    lname     VARCHAR(30) NOT NULL,
    bdate     DATE,
    address   VARCHAR(100),
    gender    CHAR(1),
    salary    DECIMAL(10,2),
    super_ssn CHAR(9),
    Dno       INT,
    FOREIGN KEY (super_ssn) REFERENCES employee(ssn),
    FOREIGN KEY (Dno) REFERENCES department(Dnumber)
);

-- department.mgr_ssn -> employee.ssn closes the circular reference
ALTER TABLE department
    ADD FOREIGN KEY (mgr_ssn) REFERENCES employee(ssn);

CREATE TABLE project (
    Pnumber   INT PRIMARY KEY,
    Pname     VARCHAR(50) NOT NULL,
    Plocation VARCHAR(50),
    Dno       INT NOT NULL,
    FOREIGN KEY (Dno) REFERENCES department(Dnumber)
);

CREATE TABLE works_on (
    essn  CHAR(9),
    Pno   INT,
    hours DECIMAL(4,1),
    PRIMARY KEY (essn, Pno),
    FOREIGN KEY (essn) REFERENCES employee(ssn),
    FOREIGN KEY (Pno)  REFERENCES project(Pnumber)
);

CREATE TABLE dependent (
    essn           CHAR(9),
    dependent_name VARCHAR(30),
    gender         CHAR(1),
    bdate          DATE,
    relationship   VARCHAR(20),
    PRIMARY KEY (essn, dependent_name),
    FOREIGN KEY (essn) REFERENCES employee(ssn)
);
