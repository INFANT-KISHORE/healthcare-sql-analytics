use hospital_db

-- Q1. How many patients do we have, and how many are alive?
select count(*) as total_patients from patients

select is_deceased, count(*) as patients from patients group by is_deceased

-- Q2. Living patients by gender
select gender, count(*) as patients  from patients where is_deceased=0 group by gender

-- Q3. Top 10 most common diagnoses
SELECT diagnosis, COUNT(DISTINCT patient_id) AS patients FROM diagnoses
GROUP BY diagnosis ORDER BY patients DESC
LIMIT 10;

-- Q4. Which long-term (still active) conditions affect 100+ patients?
SELECT diagnosis, COUNT(DISTINCT patient_id) AS patients FROM diagnoses
WHERE is_active = 1 GROUP BY diagnosis HAVING COUNT(DISTINCT patient_id) >= 100
ORDER BY patients DESC;

-- Q5. What types of visits do we handle most?
SELECT visit_type, COUNT(*) AS total_visits,
       ROUND(COUNT(*) * 100.0 / (SELECT COUNT(*) FROM visits), 1) AS pct_of_visits
FROM visits
GROUP BY visit_type
ORDER BY total_visits DESC;

-- Q6. Which 10 hospitals are the busiest?
SELECT h.hospital_name, h.city, COUNT(v.visit_id) AS total_visits
FROM visits v JOIN hospitals h ON v.hospital_id = h.hospital_id
GROUP BY h.hospital_id, h.hospital_name, h.city
ORDER BY total_visits DESC
LIMIT 10;

-- Q7. How much of medicine cost does each insurance type cover?
SELECT i.insurance_type, COUNT(*) AS prescriptions, ROUND(SUM(m.total_cost)) AS medicine_cost, ROUND(SUM(m.insurance_paid) * 100 / SUM(m.total_cost), 1) AS pct_paid_by_insurance,
ROUND(AVG(m.patient_paid)) AS avg_patient_paid
FROM medicines m JOIN insurance i ON m.insurance_id = i.insurance_id
GROUP BY i.insurance_type
ORDER BY medicine_cost DESC;

-- Q8. Which hospitals had no visits from our patients? 
SELECT h.hospital_name, h.city FROM hospitals h
LEFT JOIN visits v ON h.hospital_id = v.hospital_id
WHERE v.visit_id IS NULL;

-- Q9.Who are the 5 most expensive patients? 
 with patient_costs AS (
    SELECT patient_id, total_cost AS cost FROM visits
    UNION ALL
    SELECT patient_id, total_cost FROM medicines
    UNION ALL
    SELECT patient_id, treatment_cost FROM treatments
    UNION ALL
    SELECT patient_id, vaccine_cost FROM vaccines
)
SELECT CONCAT(p.first_name, ' ', p.last_name) AS patient, ROUND(SUM(c.cost)) AS total_cost
FROM patient_costs c
JOIN patients p ON c.patient_id = p.patient_id
GROUP BY p.patient_id, patient
ORDER BY total_cost DESC
LIMIT 5;

-- Q10. Which insurers bring the most visits?
SELECT i.insurance_name, COUNT(*) AS total_visits,
       RANK() OVER (ORDER BY COUNT(*) DESC) AS visit_rank
FROM visits v
JOIN insurance i ON v.insurance_id = i.insurance_id
GROUP BY i.insurance_name;

-- Q11.How do visits add up over the years?
SELECT YEAR(start_time) AS visit_year, COUNT(*) AS visits, SUM(COUNT(*)) OVER (ORDER BY YEAR(start_time)) AS running_total
FROM visits
WHERE YEAR(start_time) BETWEEN 2015 AND 2019
GROUP BY YEAR(start_time);

-- Q12. Are visits going up or down compared with last year?
SELECT YEAR(start_time) AS visit_year, COUNT(*) AS visits,
       LAG(COUNT(*)) OVER (ORDER BY YEAR(start_time)) AS last_year,
       COUNT(*) - LAG(COUNT(*)) OVER (ORDER BY YEAR(start_time)) AS change_from_last_year
FROM visits
WHERE YEAR(start_time) BETWEEN 2015 AND 2019
GROUP BY YEAR(start_time);

-- Q13. What are the top 3 ongoing conditions for women and for men?
SELECT *
FROM (
    SELECT p.gender, d.diagnosis, COUNT(DISTINCT d.patient_id) AS patients,
           DENSE_RANK() OVER (PARTITION BY p.gender ORDER BY COUNT(DISTINCT d.patient_id) DESC) AS rank_in_gender
    FROM diagnoses d
    JOIN patients p ON d.patient_id = p.patient_id
    WHERE d.is_active = 1
    GROUP BY p.gender, d.diagnosis
) ranked
WHERE rank_in_gender <= 3;

-- Q14. Patients of which insurance companies pay more for medicines than average?
SELECT i.insurance_name,
       ROUND(AVG(m.patient_paid)) AS avg_patient_paid,
       ROUND(AVG(AVG(m.patient_paid)) OVER ()) AS avg_of_all_insurers,
       ROUND(AVG(m.patient_paid) - AVG(AVG(m.patient_paid)) OVER ()) AS difference
FROM medicines m
JOIN insurance i ON m.insurance_id = i.insurance_id
GROUP BY i.insurance_name
ORDER BY avg_patient_paid DESC;

-- Q15. What's the most common reason patients come for each type of visit?
SELECT visit_type, visit_reason, visits
FROM (
    SELECT visit_type,
           visit_reason,
           COUNT(*) AS visits,
           ROW_NUMBER() OVER (PARTITION BY visit_type ORDER BY COUNT(*) DESC) AS rn
    FROM visits
    WHERE visit_reason <> 'Not specified'
    GROUP BY visit_type, visit_reason
) ranked
WHERE rn = 1
ORDER BY visits DESC;

-----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
-- views
-- Every time we want names instead of IDs, we write the same 3 JOINs again (visits + patients + hospitals + insurance)
CREATE VIEW visit_details AS
SELECT CONCAT(p.first_name, ' ', p.last_name) AS patient_name,
	   v.visit_id,
       v.start_time,
       v.visit_type,
       h.hospital_name,
       i.insurance_name,
       i.insurance_type,
       v.total_cost,
       v.insurance_paid,
       v.patient_paid
FROM visits v
JOIN patients p  ON v.patient_id = p.patient_id
JOIN hospitals h ON v.hospital_id = h.hospital_id
JOIN insurance i ON v.insurance_id = i.insurance_id;

SELECT * FROM visit_details LIMIT 5;

-- . How much do patients pay for emergency visits, by insurance type?
SELECT insurance_type,
       COUNT(*) AS visits,
       ROUND(SUM(patient_paid)) AS paid_by_patients
FROM visit_details
WHERE visit_type = 'Emergency'
GROUP BY insurance_type;

----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
-- stored Procedure
-- A manager asks: "Show me the top 5 hospitals for emergency visits." Next day: "…now for inpatient visits."

DELIMITER //

CREATE PROCEDURE top_hospitals(IN chosen_type VARCHAR(20))
BEGIN
    SELECT hospital_name,
           COUNT(*) AS total_visits
    FROM visit_details
    WHERE visit_type = chosen_type
    GROUP BY hospital_name
    ORDER BY total_visits DESC
    LIMIT 5;
END //

DELIMITER ;

CALL top_hospitals('Emergency');
CALL top_hospitals('Inpatient');

----------------------------------------------------------------------------------------------------------------------------------------------------------------------------

-- TRIGGER
-- stop impossible patient records (born in the future, died before birth), and make sure is_deceased always matches death_date.

DELIMITER //

CREATE TRIGGER check_new_patient
BEFORE INSERT ON patients
FOR EACH ROW
BEGIN
    IF NEW.birth_date > CURDATE() THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Error: birth date cannot be in the future';
    END IF;

    IF NEW.death_date IS NOT NULL AND NEW.death_date < NEW.birth_date THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Error: death date cannot be before birth date';
    END IF;

    SET NEW.is_deceased = (NEW.death_date IS NOT NULL);
END //

DELIMITER ;
