# 🏦 Bank Customer Churn Analysis

## 📌 Project Overview
End-to-end data analytics project analysing customer churn for a bank with **10,000 customers**, identifying the key variables driving customers to leave and providing actionable recommendations to reduce churn below 20%.

---

## 🛠 Tools Used
| Tool | Purpose |
|------|---------|
| **SQL Server (SSMS)** | Data cleaning and transformation |
| **Power BI** | Dashboard and visualisation |

---

## 🧹 Data Cleaning Steps (SQL Server)
- Removed **53 duplicate** customer records using ROW_NUMBER() window function
- Fixed invalid credit scores (999 replaced with NULL)
- Removed negative balance values using ABS() function
- Standardised text columns (gender, country, active member)
- Set invalid ages (under 18) to NULL
- Created label columns for age group, salary, credit score, credit limit and product number

---

## 📊 Key Findings

### Overall Churn
Out of **10,000 customers**, **2,000 churned** — a **20% churn rate**.

---

### Finding 1 — Product Number is the strongest churn driver

| Products Held | Total Customers | Churned | Churn Rate |
|--------------|----------------|---------|------------|
| 1 Product | 5,059 | 1,402 | 28% ⚠️ |
| 2 Products | 4,565 | 347 | 8% ✅ |
| 3 Products | 264 | 219 | 83% 🔴 |
| 4 Products | 60 | 60 | **100%** 🔴 |

**Key insight:** Churn drops dramatically from 28% to 8% when a customer holds two products instead of one. Customers with four products churned at a 100% rate — a major red flag requiring urgent investigation.

---

### Finding 2 — Age Group is the second major driver

| Age Group | Churn Rate |
|-----------|-----------|
| 18-25 | 7% ✅ |
| 26-35 | 8% ✅ |
| 36-45 | 19% 🟡 |
| 46-55 | 50% 🔴 |
| 56-65 | 48% 🔴 |

**Key insight:** Customers aged 46 and above are churning at nearly 50% — the most at-risk segment. Younger customers (18-35) show strong loyalty with churn rates below 10%.

---

## 💡 Recommendations

To reduce overall churn below 20%, the bank should:

**1. Focus retention efforts on customers aged 18-45**
This group has the lowest churn rates and the highest long-term value potential. Targeted engagement campaigns, personalised offers, and loyalty programmes for this segment would have the greatest impact.

**2. Incentivise single-product customers to take a second product**
Churn drops from 28% to 8% when a customer holds two products. A cross-selling strategy — offering a credit card, savings account, or loan to single-product customers — could significantly reduce churn at scale.

**3. Urgently investigate 4-product customers**
A 100% churn rate among this group is a serious red flag that suggests deep dissatisfaction with premium or bundled services. Qualitative research (surveys, interviews) is needed immediately.

---

## 📁 Project Files
| File | Description |
|------|-------------|
| `bank_churn_cleaning.sql` | All SQL data cleaning queries |
| `bank_churn_analysis.sql` | Analysis and exploration queries |
| `bank_churn_dashboard.pbix` | Power BI dashboard file |
| `dashboard_screenshot.png` | Screenshot of final dashboard |

---

## 🔗 Connect With Me
- LinkedIn: [Your LinkedIn URL]
- Email: [Your Email]
