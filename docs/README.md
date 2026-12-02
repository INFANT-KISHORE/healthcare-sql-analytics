# Healthcare Analytics: Patient Care & Cost Analysis

**Tools:** Python (pandas) · MySQL 8 · MySQL Workbench · Jupyter (VS Code)

An end-to-end data analysis project on hospital data: raw records are **cleaned in Python**, loaded into a **relational MySQL database with primary and foreign keys**, and analysed with **SQL** to answer real business questions about patients, costs and insurance.

---

## 1. Business problem

A group of hospitals wants to understand:

- **Where does the money go?** Which types of care cost the most?
- **Which patients need the most care?** Which conditions are most common?
- **How well does insurance protect patients?** Who pays the most out of pocket?

The raw data was messy and spread across 11 tables, so these questions couldn't be answered reliably. My job was to **clean the data, build a reliable database and answer the questions with SQL**.

---

## 2. Dataset

- **Source:** [Synthea](https://github.com/synthetichealth/synthea-sample-data) synthetic patient records (sample data, April 2020 release)
- **Synthetic data:** computer-generated records, so there are no real patients. This is standard practice in healthcare, where real patient data is private.
- **Size:** 1,171 patients in Massachusetts, USA, with visits up to April 2020
- **11 tables, 221,574 rows**

| Table | Rows | One row means |
|---|---:|---|
| patients | 1,171 | one patient |
| hospitals | 1,119 | one hospital or clinic |
| doctors | 5,855 | one doctor or nurse |
| insurance | 10 | one insurance company |
| insurance_history | 3,801 | one period of a patient's insurance |
| visits | 53,346 | one hospital visit (**central table**) |
| diagnoses | 8,376 | one diagnosis |
| medicines | 42,989 | one prescription |
| treatments | 34,981 | one treatment or test |
| vaccines | 15,478 | one vaccine |
| measurements | 54,448 | one health measurement (BMI, blood pressure…) |

---

## 3. Project workflow

```
Raw CSV files (11 tables)
        │
        ▼
1. Data cleaning ──────────── Python (pandas)
        │
        ▼
2. Database design ────────── MySQL: primary keys, foreign keys, data types
        │
        ▼
3. Data loading ───────────── LOAD DATA (221,574 rows, 0 warnings)
        │
        ▼
4. Business analysis ──────── SQL: JOINs, subqueries, CTEs, window functions
        │
        ▼
5. Advanced SQL ───────────── View, stored procedure, trigger
```

---

## 4. Project structure

```
Healthcare_Analytics_Project/
├── data/
│   ├── raw/                     # original CSV files (never edited)
│   └── cleaned/                 # cleaned CSV files, ready for MySQL
├── python/
│   └── 01_data_cleaning.ipynb   # data cleaning in pandas
├── sql/
│   ├── 01_create_tables.sql     # database, tables, primary and foreign keys
│   ├── 02_load_data.sql         # LOAD DATA + row count check
│   └── 03_analysis.sql          # business questions, view, stored procedure, trigger
├── docs/
│   └── README.md                # dataset column descriptions
└── README.md
```

---

## 5. Data cleaning (Python, pandas)

Every table went through the same 6 steps: **Understand → Explore → List problems → Clean → Verify → Document.**

| Problem found | How it was fixed |
|---|---|
| Digits added to every patient and doctor name (`Milo271`) | Removed the digits with a regex |
| Medical coding labels in descriptions (`(disorder)`, `(procedure)`, `(finding)`) | Removed them (but kept real abbreviations such as `(EEG)`) |
| The same medical code written with different spellings | Used the **official code** to find them and unified each to one name |
| Codes instead of words (`M`/`S`, `urgentcare`, `NO_INSURANCE`) | Decoded to readable values |
| Timestamps with time zone (`2019-04-05T09:55:43Z`) | Converted to dates and removed the time zone for MySQL |
| One column mixing numbers and text (BMI values and smoking status) | **Split** into `value_number` and `value_text` |
| Empty values with a meaning (no end date = condition still active) | Kept them, and added clear flag columns (`is_active`, `is_deceased`) |
| **178 visits lasting more than 30 days** | **Flagged** (`is_duration_outlier`) and excluded from duration averages |
| **9 visits and 1 vaccine recorded after the patient's death** | **Flagged** (`is_after_death`) instead of deleted |
| 5 prescriptions ending before they started | **Flagged** (`is_date_error`) |
| Tables without a primary key | Created surrogate keys (`diagnosis_id`, `medicine_id` …) |
| Links between tables | Checked every foreign key: **0 orphan records** |

**Key decision:** rows were **flagged instead of deleted** when the rest of the row was still valid, so costs and counts stay correct while the errors can be excluded where they matter.

**Columns were renamed** to clear names that match between tables (`visit_id`, `patient_id`, `hospital_id` …), so the joins are easy to read.

---

## 6. Database design (MySQL)

- **11 tables**, each with a **primary key**
- **Foreign keys** connect every child table to its parent tables, so MySQL rejects any record that points to a non-existent patient, visit, hospital, doctor or insurer
- Appropriate data types: `DECIMAL` for money, `DATE` / `DATETIME` for dates, `TINYINT` for yes/no flags

### ER diagram

```mermaid
erDiagram
    PATIENTS ||--o{ VISITS : "has"
    HOSPITALS ||--o{ VISITS : "hosts"
    DOCTORS ||--o{ VISITS : "treats"
    INSURANCE ||--o{ VISITS : "pays for"
    HOSPITALS ||--o{ DOCTORS : "employs"
    PATIENTS ||--o{ INSURANCE_HISTORY : "has"
    INSURANCE ||--o{ INSURANCE_HISTORY : "covers"
    VISITS ||--o{ DIAGNOSES : "records"
    VISITS ||--o{ MEDICINES : "prescribes"
    VISITS ||--o{ TREATMENTS : "performs"
    VISITS ||--o{ VACCINES : "gives"
    VISITS ||--o{ MEASUREMENTS : "records"
    PATIENTS ||--o{ DIAGNOSES : "has"
    PATIENTS ||--o{ MEDICINES : "takes"
    PATIENTS ||--o{ TREATMENTS : "receives"
    PATIENTS ||--o{ VACCINES : "receives"
    PATIENTS ||--o{ MEASUREMENTS : "has"
    INSURANCE ||--o{ MEDICINES : "pays for"

    PATIENTS {
        varchar patient_id PK
        date birth_date
        char gender
        tinyint is_deceased
    }
    HOSPITALS {
        varchar hospital_id PK
        varchar hospital_name
        varchar city
    }
    DOCTORS {
        varchar doctor_id PK
        varchar hospital_id FK
        varchar specialty
    }
    INSURANCE {
        varchar insurance_id PK
        varchar insurance_name
        varchar insurance_type
    }
    INSURANCE_HISTORY {
        int history_id PK
        varchar patient_id FK
        varchar insurance_id FK
        int start_year
        int end_year
    }
    VISITS {
        varchar visit_id PK
        varchar patient_id FK
        varchar hospital_id FK
        varchar doctor_id FK
        varchar insurance_id FK
        datetime start_time
        varchar visit_type
        decimal total_cost
    }
    DIAGNOSES {
        int diagnosis_id PK
        varchar patient_id FK
        varchar visit_id FK
        varchar diagnosis
        tinyint is_active
    }
    MEDICINES {
        int medicine_id PK
        varchar patient_id FK
        varchar visit_id FK
        varchar insurance_id FK
        varchar medicine
        decimal total_cost
    }
    TREATMENTS {
        int treatment_id PK
        varchar patient_id FK
        varchar visit_id FK
        varchar treatment
        decimal treatment_cost
    }
    VACCINES {
        int vaccine_id PK
        varchar patient_id FK
        varchar visit_id FK
        varchar vaccine
        decimal vaccine_cost
    }
    MEASUREMENTS {
        int measurement_id PK
        varchar patient_id FK
        varchar visit_id FK
        varchar measurement
        decimal value_number
    }
```

**How to read it:** `PK` = primary key, `FK` = foreign key. A line from `||` to `o{` means **one to many**: for example, one patient has many visits. **visits** is the central table, linking patients, hospitals, doctors and insurance to the clinical tables. Only the key columns are shown; the full column list is in `docs/README.md`.

All 221,574 rows were loaded with `LOAD DATA` with **0 skipped rows and 0 warnings**.

---

## 7. Business questions and key findings

SQL used: `GROUP BY`, `HAVING`, subqueries, `INNER JOIN`, `LEFT JOIN`, CTEs, and window functions (`RANK`, `DENSE_RANK`, `ROW_NUMBER`, `LAG`, `SUM() OVER`, `AVG() OVER`).

### Patients and demand
| # | Question | Finding |
|---|---|---|
| Q1 | How many patients, and how many are alive? | 1,171 patients: 1,000 alive, 171 deceased |
| Q2 | Living patients by gender | 540 female, 460 male |
| Q5 | Which types of visit are most common? | **Over 70% are routine** (wellness 35.8%, ambulatory 35.5%); emergency 3.9%, inpatient 3.4% |
| Q11 | How do visits add up over the years? | 15,373 visits in total from 2015 to 2019 (running total) |
| Q12 | Are visits going up or down compared with last year? | Stable at ~3,000 per year, then down two years in a row (2018: −63, 2019: −171) |

### Health conditions
| # | Question | Finding |
|---|---|---|
| Q3 | Most common diagnoses | Short-term infections lead: viral sinusitis (743 patients) |
| Q4 | Long-term conditions affecting 100+ patients | **Obesity (449), prediabetes (317), hypertension (302)** |
| Q13 | Top 3 ongoing conditions by gender | **Obesity is number 1 for both women and men** |
| Q15 | Main reason for each visit type | Pregnancy for regular and emergency visits; breast cancer for hospital stays |

### Costs and insurance
| # | Question | Finding |
|---|---|---|
| Q16 | Where does the money go? | **Treatments (~$172M) and medicines (~$100M)** drive total costs; visits ~$6.9M, vaccines ~$2.2M |
| Q7 | How much of medicine cost does insurance cover? | **Private insurance covered only 2.9%**, government 17%; privately insured patients paid the most per prescription (~$3,188) |
| Q10 | Which insurers bring the most visits? | **"No Insurance" ranks first**: 10,175 visits (19%) |
| Q14 | Which insurers' patients pay more than average for medicines? | Cigna patients pay ~$1,388 more than average; Medicare patients pay the least |
| Q9 | Most expensive patients | The most expensive patient cost about $12.8M alone |

### Operations
| # | Question | Finding |
|---|---|---|
| Q6 | Busiest hospitals | VA Boston Healthcare System (3,217 visits), Worcester Outpatient Clinic (1,972) |
| Q8 | Hospitals with no visits | 16 hospitals (LEFT JOIN) |

---

## 8. Recommendations

1. **Prevention programmes** for weight, diet and blood pressure: obesity, prediabetes and hypertension are the most common long-term conditions, and they lead to expensive diabetes and heart disease later.
2. **Financial support for patients:** uninsured patients make up the largest group of visits, so offer payment plans and help eligible patients enrol in Medicaid.
3. **Review insurer contracts and promote generic medicines:** private insurance covered only 2.9% of medicine costs.
4. **Focus cost control on treatments and medicines**, which are almost all of the spending, rather than visit fees.
5. **Plan staffing mainly for routine care**, which makes up over 70% of visits.
6. **Add validation at data entry**, so impossible records (like the ones found during cleaning) can't be saved. This is implemented with a trigger (below).

---

## 9. Advanced SQL

| Object | Name | What it does | Business reason |
|---|---|---|---|
| **View** | `visit_details` | Joins visits with patients, hospitals and insurance | Readable data without rewriting the same joins |
| **Stored procedure** | `top_hospitals(visit_type)` | Returns the top 5 hospitals for any visit type | One reusable report, e.g. `CALL top_hospitals('Emergency');` |
| **Trigger** | `check_new_patient` | Blocks birth dates in the future and deaths before birth; sets `is_deceased` automatically | Stops the same data-quality problems found during cleaning from coming back |
