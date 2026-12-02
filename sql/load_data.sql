USE hospital_db;

-- 1. Parent tables (no foreign keys)
LOAD DATA LOCAL INFILE 'D:/Healthcare_Analytics_Project/data/cleaned/patients.csv'
INTO TABLE patients
FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 LINES;

LOAD DATA LOCAL INFILE 'D:/Healthcare_Analytics_Project/data/cleaned/hospitals.csv'
INTO TABLE hospitals
FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 LINES;

LOAD DATA LOCAL INFILE 'D:/Healthcare_Analytics_Project/data/cleaned/insurance.csv'
INTO TABLE insurance
FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 LINES;

-- 2. Tables that need the parents above
LOAD DATA LOCAL INFILE 'D:/Healthcare_Analytics_Project/data/cleaned/doctors.csv'
INTO TABLE doctors
FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 LINES;

LOAD DATA LOCAL INFILE 'D:/Healthcare_Analytics_Project/data/cleaned/insurance_history.csv'
INTO TABLE insurance_history
FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 LINES;

-- 3. The central table
LOAD DATA LOCAL INFILE 'D:/Healthcare_Analytics_Project/data/cleaned/visits.csv'
INTO TABLE visits
FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 LINES;

-- 4. Clinical tables (need patients and visits)
LOAD DATA LOCAL INFILE 'D:/Healthcare_Analytics_Project/data/cleaned/diagnoses.csv'
INTO TABLE diagnoses
FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 LINES;

LOAD DATA LOCAL INFILE 'D:/Healthcare_Analytics_Project/data/cleaned/medicines.csv'
INTO TABLE medicines
FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 LINES;

LOAD DATA LOCAL INFILE 'D:/Healthcare_Analytics_Project/data/cleaned/treatments.csv'
INTO TABLE treatments
FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 LINES;

LOAD DATA LOCAL INFILE 'D:/Healthcare_Analytics_Project/data/cleaned/vaccines.csv'
INTO TABLE vaccines
FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 LINES;

LOAD DATA LOCAL INFILE 'D:/Healthcare_Analytics_Project/data/cleaned/measurements.csv'
INTO TABLE measurements
FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 LINES;

-- 5. Check the row counts
SELECT 'patients' AS table_name, COUNT(*) AS row_count FROM patients
UNION ALL SELECT 'hospitals', COUNT(*) FROM hospitals
UNION ALL SELECT 'doctors', COUNT(*) FROM doctors
UNION ALL SELECT 'insurance', COUNT(*) FROM insurance
UNION ALL SELECT 'insurance_history', COUNT(*) FROM insurance_history
UNION ALL SELECT 'visits', COUNT(*) FROM visits
UNION ALL SELECT 'diagnoses', COUNT(*) FROM diagnoses
UNION ALL SELECT 'medicines', COUNT(*) FROM medicines
UNION ALL SELECT 'treatments', COUNT(*) FROM treatments
UNION ALL SELECT 'vaccines', COUNT(*) FROM vaccines
UNION ALL SELECT 'measurements', COUNT(*) FROM measurements;