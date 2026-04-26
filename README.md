# Credit Card Fraud Analysis
### Consumer Banking Analytics | Python · PostgreSQL · scikit-learn · SQL

## Business Context
This project simulates a fraud analytics pipeline for a consumer banking use case,
mirroring the work done by Data Analytics teams in Consumer & Community Banking divisions.
The goal is to identify high-risk transactions and surface KPIs for a fraud reporting dashboard.

## Key Findings
- Analyzed **284K+ credit card transactions** with a fraud rate of **0.167%**
- Peak fraud occurs at **11:00** — highest risk monitoring window
- Fraud transactions average **£123.87** vs legitimate **£88.41** (1.4x higher)
- Transactions in **£0-10 bucket** have the highest fraud frequency
- Logistic Regression model achieves **87.4% recall** and **ROC-AUC of 0.9627**
- Only **12 fraud cases missed** out of 473 in test set

## Project Structure
credit-card-fraud-analysis/
├── notebooks/
│   ├── 01_data_cleaning.ipynb     # Data cleaning, feature engineering, PostgreSQL load
│   ├── 02_eda.ipynb               # EDA, fraud patterns, business insights
│   └── 03_fraud_model.ipynb       # SMOTE, Logistic Regression, model evaluation
├── sql/
│   └── fraud_queries.sql          # 8 analytical SQL queries with CTEs & window functions
├── dashboard/
│   ├── 01_class_distribution.png  # Fraud vs legitimate distribution
│   ├── 02_fraud_by_hour.png       # Peak fraud time windows
│   ├── 03_fraud_by_amount.png     # Fraud rate by transaction size
│   ├── 04_amount_distribution.png # Amount comparison fraud vs legitimate
│   └── 05_model_evaluation.png    # Confusion matrix and precision-recall curve
└── data/
    └── README.md                  # Dataset source link

## Dashboard Preview

### Fraud Distribution
![Class Distribution](dashboard/01_class_distribution.png)

### Peak Fraud Hours
![Fraud by Hour](dashboard/02_fraud_by_hour.png)

### Fraud by Amount Bucket
![Fraud by Amount](dashboard/03_fraud_by_amount.png)

### Model Evaluation
![Model Evaluation](dashboard/05_model_evaluation.png)

## Tech Stack
| Tool | Usage |
|------|-------|
| Python (Pandas, NumPy) | Data cleaning, feature engineering |
| PostgreSQL | Data storage, 8 analytical SQL queries |
| scikit-learn | Logistic Regression, SMOTE, model evaluation |
| imbalanced-learn | SMOTE oversampling for class imbalance |
| Matplotlib, Seaborn | EDA and model visualizations |
| SQL (CTEs, Window Functions) | Fraud pattern queries |

## Model Performance
| Metric | Score |
|--------|-------|
| Recall (Fraud) | 87.4% |
| ROC-AUC | 0.9627 |
| Precision | 5.2% |
| True Positives | 83 |
| False Negatives | 12 |
| True Negatives | 55,149 |

## Key SQL Queries
- Fraud rate by hour of day
- Fraud rate by amount bucket
- Rolling 7-hour fraud trend (window function)
- Cumulative fraud exposure by segment (CTE)
- Top 10 highest risk transactions

## Dataset
Source: Kaggle — Credit Card Fraud Detection
https://www.kaggle.com/datasets/mlg-ulb/creditcardfraud
284,807 transactions · 492 fraud cases · September 2013 · European cardholders
Place creditcard.csv in the data/ folder before running notebooks.