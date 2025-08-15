Microsoft Windows [Version 10.0.26100.4652]
(c) Microsoft Corporation. All rights reserved.

C:\Users\KARTIKI>mysql -u root -p
Enter password: *********
Welcome to the MySQL monitor.  Commands end with ; or \g.
Your MySQL connection id is 11
Server version: 8.0.43 MySQL Community Server - GPL

Copyright (c) 2000, 2025, Oracle and/or its affiliates.

Oracle is a registered trademark of Oracle Corporation and/or its
affiliates. Other names may be trademarks of their respective
owners.

Type 'help;' or '\h' for help. Type '\c' to clear the current input statement.

mysql> -- 1. Create Database
mysql> CREATE DATABASE IF NOT EXISTS EmployeePayrollDB;
Query OK, 1 row affected (0.01 sec)

mysql> USE EmployeePayrollDB;
Database changed
mysql>
mysql> -- 2. Drop Existing Tables (for clean setup)
mysql> DROP TABLE IF EXISTS Attendance;
Query OK, 0 rows affected, 1 warning (0.01 sec)

mysql> DROP TABLE IF EXISTS Payroll;
Query OK, 0 rows affected, 1 warning (0.01 sec)

mysql> DROP TABLE IF EXISTS Employees;
Query OK, 0 rows affected, 1 warning (0.00 sec)

mysql>
mysql> -- 3. Create Tables
mysql> CREATE TABLE Employees (
    ->     emp_id INT PRIMARY KEY AUTO_INCREMENT,
    ->     name VARCHAR(50) NOT NULL,
    ->     department VARCHAR(30),
    ->     position VARCHAR(30),
    ->     basic_salary DECIMAL(10,2)
    -> );
Query OK, 0 rows affected (0.03 sec)

mysql>
mysql> CREATE TABLE Attendance (
    ->     att_id INT PRIMARY KEY AUTO_INCREMENT,
    ->     emp_id INT,
    ->     attendance_date DATE,
    ->     status ENUM('Present', 'Absent') NOT NULL,
    ->     FOREIGN KEY (emp_id) REFERENCES Employees(emp_id)
    -> );
Query OK, 0 rows affected (0.06 sec)

mysql>
mysql> CREATE TABLE Payroll (
    ->     pay_id INT PRIMARY KEY AUTO_INCREMENT,
    ->     emp_id INT,
    ->     payroll_month VARCHAR(20),
    ->     days_present INT,
    ->     salary_paid DECIMAL(10,2),
    ->     FOREIGN KEY (emp_id) REFERENCES Employees(emp_id),
    ->     UNIQUE(emp_id, payroll_month)
    -> );
Query OK, 0 rows affected (0.06 sec)

mysql>
mysql> -- 4. Insert Sample Data
mysql> INSERT INTO Employees (name, department, position, basic_salary) VALUES
    -> ('Alice', 'HR', 'Manager', 50000),
    -> ('Bob', 'IT', 'Developer', 40000),
    -> ('Charlie', 'Finance', 'Analyst', 45000);
Query OK, 3 rows affected (0.01 sec)
Records: 3  Duplicates: 0  Warnings: 0

mysql>
mysql> INSERT INTO Attendance (emp_id, attendance_date, status) VALUES
    -> (1, '2025-08-01', 'Present'),
    -> (1, '2025-08-02', 'Absent'),
    -> (2, '2025-08-01', 'Present'),
    -> (2, '2025-08-02', 'Present'),
    -> (3, '2025-08-01', 'Absent'),
    -> (3, '2025-08-02', 'Present');
Query OK, 6 rows affected (0.01 sec)
Records: 6  Duplicates: 0  Warnings: 0

mysql>
mysql> -- 5. Queries
mysql>
mysql> -- a) All Employees
mysql> SELECT * FROM Employees;
+--------+---------+------------+-----------+--------------+
| emp_id | name    | department | position  | basic_salary |
+--------+---------+------------+-----------+--------------+
|      1 | Alice   | HR         | Manager   |     50000.00 |
|      2 | Bob     | IT         | Developer |     40000.00 |
|      3 | Charlie | Finance    | Analyst   |     45000.00 |
+--------+---------+------------+-----------+--------------+
3 rows in set (0.00 sec)

mysql>
mysql> -- b) Attendance of Alice
mysql> SELECT e.name, a.attendance_date, a.status
    -> FROM Employees e
    -> JOIN Attendance a ON e.emp_id = a.emp_id
    -> WHERE e.name = 'Alice';
+-------+-----------------+---------+
| name  | attendance_date | status  |
+-------+-----------------+---------+
| Alice | 2025-08-01      | Present |
| Alice | 2025-08-02      | Absent  |
+-------+-----------------+---------+
2 rows in set (0.00 sec)

mysql>
mysql> -- c) Days Present Per Employee
mysql> SELECT e.name,
    ->        SUM(CASE WHEN a.status='Present' THEN 1 ELSE 0 END) AS days_present
    -> FROM Employees e
    -> JOIN Attendance a ON e.emp_id = a.emp_id
    -> GROUP BY e.name;
+---------+--------------+
| name    | days_present |
+---------+--------------+
| Alice   |            1 |
| Bob     |            2 |
| Charlie |            1 |
+---------+--------------+
3 rows in set (0.00 sec)

mysql>
mysql> -- d) Salary Based on Attendance
mysql> SELECT e.name,
    ->        e.basic_salary,
    ->        SUM(CASE WHEN a.status='Present' THEN 1 ELSE 0 END) AS days_present,
    ->        ROUND((e.basic_salary / 30.0 * SUM(CASE WHEN a.status='Present' THEN 1 ELSE 0 END)), 2) AS salary_paid
    -> FROM Employees e
    -> JOIN Attendance a ON e.emp_id = a.emp_id
    -> GROUP BY e.emp_id;
+---------+--------------+--------------+-------------+
| name    | basic_salary | days_present | salary_paid |
+---------+--------------+--------------+-------------+
| Alice   |     50000.00 |            1 |     1666.67 |
| Bob     |     40000.00 |            2 |     2666.67 |
| Charlie |     45000.00 |            1 |     1500.00 |
+---------+--------------+--------------+-------------+
3 rows in set (0.01 sec)

mysql>
mysql> -- e) Employees with <80% Attendance
mysql> SELECT e.name,
    ->        ROUND((SUM(CASE WHEN a.status='Present' THEN 1 ELSE 0 END) / 30.0 * 100), 2) AS attendance_percent
    -> FROM Employees e
    -> JOIN Attendance a ON e.emp_id = a.emp_id
    -> GROUP BY e.emp_id
    -> HAVING attendance_percent < 80;
+---------+--------------------+
| name    | attendance_percent |
+---------+--------------------+
| Alice   |               3.33 |
| Bob     |               6.67 |
| Charlie |               3.33 |
+---------+--------------------+
3 rows in set (0.00 sec)

mysql>
mysql> -- 6. Create Payroll Summary View
mysql> CREATE OR REPLACE VIEW PayrollSummary AS
    -> SELECT e.emp_id,
    ->        e.name,
    ->        SUM(CASE WHEN a.status='Present' THEN 1 ELSE 0 END) AS days_present,
    ->        ROUND((e.basic_salary / 30.0 * SUM(CASE WHEN a.status='Present' THEN 1 ELSE 0 END)), 2) AS salary_paid
    -> FROM Employees e
    -> JOIN Attendance a ON e.emp_id = a.emp_id
    -> GROUP BY e.emp_id;
Query OK, 0 rows affected (0.01 sec)

mysql>
mysql> -- Query Payroll View
mysql> SELECT * FROM PayrollSummary;
+--------+---------+--------------+-------------+
| emp_id | name    | days_present | salary_paid |
+--------+---------+--------------+-------------+
|      1 | Alice   |            1 |     1666.67 |
|      2 | Bob     |            2 |     2666.67 |
|      3 | Charlie |            1 |     1500.00 |
+--------+---------+--------------+-------------+
3 rows in set (0.00 sec)

mysql>
mysql> -- 7. Department-wise Salary Report
mysql> CREATE TEMPORARY TABLE EmployeeAttendance AS
    -> SELECT e.emp_id, e.department,
    ->        SUM(CASE WHEN a.status='Present' THEN 1 ELSE 0 END) AS days_present,
    ->        e.basic_salary
    -> FROM Employees e
    -> JOIN Attendance a ON e.emp_id = a.emp_id
    -> GROUP BY e.emp_id;
Query OK, 3 rows affected (0.00 sec)
Records: 3  Duplicates: 0  Warnings: 0

mysql>
mysql> SELECT department,
    ->        ROUND(SUM(basic_salary / 30.0 * days_present), 2) AS total_salary
    -> FROM EmployeeAttendance
    -> GROUP BY department;
+------------+--------------+
| department | total_salary |
+------------+--------------+
| HR         |      1666.67 |
| IT         |      2666.67 |
| Finance    |      1500.00 |
+------------+--------------+
3 rows in set (0.00 sec)

mysql>
mysql> DROP TEMPORARY TABLE EmployeeAttendance;
Query OK, 0 rows affected (0.00 sec)

mysql>
