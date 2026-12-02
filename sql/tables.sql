CREATE DATABASE hospital_db;
USE hospital_db;

CREATE TABLE patients (
    patient_id          VARCHAR(36)   PRIMARY KEY,
    birth_date          DATE          NOT NULL,
    death_date          DATE,
    first_name          VARCHAR(50)   NOT NULL,
    last_name           VARCHAR(50)   NOT NULL,
    gender              CHAR(1)       NOT NULL,
    marital_status      VARCHAR(10),
    race                VARCHAR(20),
    ethnicity           VARCHAR(20),
    city                VARCHAR(50),
    county              VARCHAR(50),
    healthcare_expenses DECIMAL(12,2),
    healthcare_coverage DECIMAL(12,2),
    is_deceased         TINYINT       NOT NULL
);

CREATE TABLE hospitals (
    hospital_id   VARCHAR(36)  PRIMARY KEY,
    hospital_name VARCHAR(100) NOT NULL,
    city          VARCHAR(50)
);

CREATE TABLE insurance (
    insurance_id   VARCHAR(36) PRIMARY KEY,
    insurance_name VARCHAR(50) NOT NULL,
    insurance_type VARCHAR(20)
);

CREATE TABLE doctors (
    doctor_id   VARCHAR(36) PRIMARY KEY,
    hospital_id VARCHAR(36) NOT NULL,
    doctor_name VARCHAR(50) NOT NULL,
    gender      CHAR(1),
    specialty   VARCHAR(60),
    FOREIGN KEY (hospital_id) REFERENCES hospitals(hospital_id)
);

CREATE TABLE insurance_history (
    history_id    INT         PRIMARY KEY,
    patient_id    VARCHAR(36) NOT NULL,
    insurance_id  VARCHAR(36) NOT NULL,
    start_year    INT         NOT NULL,
    end_year      INT         NOT NULL,
    policy_holder VARCHAR(10),
    FOREIGN KEY (patient_id)   REFERENCES patients(patient_id),
    FOREIGN KEY (insurance_id) REFERENCES insurance(insurance_id)
);

CREATE TABLE visits (
    visit_id            VARCHAR(36)  PRIMARY KEY,
    start_time          DATETIME     NOT NULL,
    end_time            DATETIME     NOT NULL,
    patient_id          VARCHAR(36)  NOT NULL,
    hospital_id         VARCHAR(36)  NOT NULL,
    doctor_id           VARCHAR(36)  NOT NULL,
    insurance_id        VARCHAR(36)  NOT NULL,
    visit_type          VARCHAR(20)  NOT NULL,
    visit_code          BIGINT,
    visit_description   VARCHAR(100),
    total_cost          DECIMAL(10,2),
    insurance_paid      DECIMAL(10,2),
    visit_reason        VARCHAR(100),
    patient_paid        DECIMAL(10,2),
    duration_minutes    INT,
    is_duration_outlier TINYINT      NOT NULL,
    is_after_death      TINYINT      NOT NULL,
    FOREIGN KEY (patient_id)   REFERENCES patients(patient_id),
    FOREIGN KEY (hospital_id)  REFERENCES hospitals(hospital_id),
    FOREIGN KEY (doctor_id)    REFERENCES doctors(doctor_id),
    FOREIGN KEY (insurance_id) REFERENCES insurance(insurance_id)
);

CREATE TABLE diagnoses (
    diagnosis_id   INT          PRIMARY KEY,
    patient_id     VARCHAR(36)  NOT NULL,
    visit_id       VARCHAR(36)  NOT NULL,
    start_date     DATE         NOT NULL,
    end_date       DATE,
    diagnosis_code BIGINT,
    diagnosis      VARCHAR(100) NOT NULL,
    is_active      TINYINT      NOT NULL,
    FOREIGN KEY (patient_id) REFERENCES patients(patient_id),
    FOREIGN KEY (visit_id)   REFERENCES visits(visit_id)
);

CREATE TABLE medicines (
    medicine_id    INT           PRIMARY KEY,
    patient_id     VARCHAR(36)   NOT NULL,
    visit_id       VARCHAR(36)   NOT NULL,
    insurance_id   VARCHAR(36)   NOT NULL,
    start_date     DATETIME      NOT NULL,
    end_date       DATETIME,
    medicine_code  BIGINT,
    medicine       VARCHAR(150)  NOT NULL,
    dispenses      INT,
    total_cost     DECIMAL(12,2),
    insurance_paid DECIMAL(12,2),
    patient_paid   DECIMAL(12,2),
    reason         VARCHAR(100),
    is_active      TINYINT       NOT NULL,
    is_date_error  TINYINT       NOT NULL,
    FOREIGN KEY (patient_id)   REFERENCES patients(patient_id),
    FOREIGN KEY (visit_id)     REFERENCES visits(visit_id),
    FOREIGN KEY (insurance_id) REFERENCES insurance(insurance_id)
);

CREATE TABLE treatments (
    treatment_id   INT           PRIMARY KEY,
    patient_id     VARCHAR(36)   NOT NULL,
    visit_id       VARCHAR(36)   NOT NULL,
    treatment_date DATETIME      NOT NULL,
    treatment_code BIGINT,
    treatment      VARCHAR(150)  NOT NULL,
    treatment_cost DECIMAL(12,2),
    reason         VARCHAR(100),
    FOREIGN KEY (patient_id) REFERENCES patients(patient_id),
    FOREIGN KEY (visit_id)   REFERENCES visits(visit_id)
);

CREATE TABLE vaccines (
    vaccine_id     INT           PRIMARY KEY,
    patient_id     VARCHAR(36)   NOT NULL,
    visit_id       VARCHAR(36)   NOT NULL,
    vaccine_date   DATETIME      NOT NULL,
    vaccine_code   INT,
    vaccine        VARCHAR(60)   NOT NULL,
    vaccine_cost   DECIMAL(10,2),
    is_after_death TINYINT       NOT NULL,
    FOREIGN KEY (patient_id) REFERENCES patients(patient_id),
    FOREIGN KEY (visit_id)   REFERENCES visits(visit_id)
);

CREATE TABLE measurements (
    measurement_id   INT           PRIMARY KEY,
    patient_id       VARCHAR(36)   NOT NULL,
    visit_id         VARCHAR(36)   NOT NULL,
    measurement_date DATETIME      NOT NULL,
    measurement_code VARCHAR(10),
    measurement      VARCHAR(30)   NOT NULL,
    value_number     DECIMAL(8,2),
    value_text       VARCHAR(30),
    unit             VARCHAR(10),
    FOREIGN KEY (patient_id) REFERENCES patients(patient_id),
    FOREIGN KEY (visit_id)   REFERENCES visits(visit_id)
);

SHOW TABLES;
DESCRIBE visits;

SET GLOBAL local_infile = 1;
SHOW GLOBAL VARIABLES LIKE 'local_infile';