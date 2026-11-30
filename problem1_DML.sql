USE company;

-- Departments (manager is filled in after the employees exist)
INSERT INTO department (Dnumber, Dname) VALUES
 (1, 'Headquarters'),
 (4, 'Administration'),
 (5, 'Research'),
 (6, 'IT'),          -- has employees but controls NO project
 (7, 'Marketing');   -- has no employee and no project

-- Employees: ssn, fname, lname, bdate, address, gender, salary, super_ssn, Dno
INSERT INTO employee VALUES
 ('888665555','James','Borg','1957-11-10','Alexandria','M',8000,NULL,1),
 ('333445555','Franklin','Wong','1965-12-08','Alexandria','M',5500,'888665555',5),
 ('987654321','Jennifer','Wallace','1971-06-20','Cairo','F',4300,'888665555',4),
 ('111222333','Sara','Hassan','1980-03-14','Alexandria','F',7000,'888665555',6),
 ('123456789','John','Smith','1990-01-09','Alexandria','M',3000,'333445555',5),
 ('666884444','Ramesh','Narayan','1982-09-15','Giza','M',3800,'333445555',5),
 ('453453453','Joyce','English','1992-07-31','Alexandria','F',2500,'333445555',5),
 ('999887777','Alicia','Zelaya','1988-07-19','Cairo','F',2500,'987654321',4),
 ('987987987','Ahmad','Jabbar','1989-03-29','Alexandria','M',2500,'987654321',4),
 ('333444555','Mona','Adel','1991-05-02','Alexandria','F',3500,'111222333',6);

UPDATE department SET mgr_ssn='888665555', mgr_start_date='2020-06-19' WHERE Dnumber=1;
UPDATE department SET mgr_ssn='987654321', mgr_start_date='2021-01-01' WHERE Dnumber=4;
UPDATE department SET mgr_ssn='333445555', mgr_start_date='2022-05-22' WHERE Dnumber=5;
UPDATE department SET mgr_ssn='111222333', mgr_start_date='2023-02-01' WHERE Dnumber=6;

-- Projects: department 5 has 3 projects; project 40 has nobody working on it
INSERT INTO project VALUES
 (1,'ProductX','Alexandria',5),
 (2,'ProductY','Cairo',5),
 (3,'ProductZ','Alexandria',5),
 (10,'Computerization','Cairo',4),
 (20,'Reorganization','Alexandria',1),
 (30,'Newbenefits','Cairo',4),
 (40,'Audit','Alexandria',1);

-- Franklin Wong works on ALL projects of department 5 (division query)
INSERT INTO works_on VALUES
 ('123456789',1,32.5),('123456789',2,7.5),
 ('666884444',3,40.0),
 ('453453453',1,20.0),('453453453',2,20.0),
 ('333445555',1,10.0),('333445555',2,10.0),('333445555',3,10.0),('333445555',10,10.0),('333445555',20,10.0),
 ('999887777',30,30.0),('999887777',10,10.0),
 ('987987987',10,35.0),('987987987',30,5.0),
 ('987654321',30,20.0),('987654321',20,15.0);

-- 'Zelaya' is a dependent whose name equals an employee's last name
INSERT INTO dependent VALUES
 ('333445555','Alice','F','1996-04-05','Daughter'),
 ('333445555','Theodore','M','1998-10-25','Son'),
 ('333445555','Joy','F','1968-05-03','Spouse'),
 ('987654321','Abner','M','1962-02-28','Spouse'),
 ('123456789','Michael','M','2018-01-04','Son'),
 ('123456789','Alice','F','2020-12-30','Daughter'),
 ('666884444','Zelaya','F','2015-08-17','Cousin');
