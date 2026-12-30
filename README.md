# Layoffs SQL Analysis

Data cleaning and exploratory analysis of company layoffs using MySQL.

## Data
Layoffs from March 2020 to March 2023.
Source: https://github.com/AlexTheAnalyst/MySQL-YouTube-Series

## Files
- `sql/data_cleaning.sql`: cleans the raw data
- `sql/exploratory_analysis.sql`: explores the cleaned data
- `results/`: query results as CSV files

## Data Cleaning
- Removed duplicates
- Standardized text and dates
- Filled missing industries where possible
- Removed rows with no layoff figures

## Key Findings
- The United States had the most layoffs (256,559)
- Consumer (45,182) and Retail (43,613) were the hardest-hit industries
- 2022 had the highest yearly total (160,661)
- 2023 reached 125,677 by early March
- January 2023 was the worst month (84,714)

## Tools
MySQL, MySQL Workbench
