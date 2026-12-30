SET SQL_SAFE_UPDATES = 0;
DROP TABLE IF EXISTS layoffs_staging, layoffs_staging2;

SELECT *
FROM layoffs;

CREATE TABLE layoffs_staging
like layoffs;

SELECT *
FROM layoffs_staging;

INSERT INTO layoffs_staging
SELECT *
FROM layoffs;

SELECT *
FROM layoffs_staging
LIMIT 10 ;

SELECT *,
ROW_NUMBER () OVER (PARTITION BY country,location,industry,total_laid_off,percentage_laid_off,`date`, stage,funds_raised_millions) as row_num
FROM layoffs_staging;

SELECT *
FROM layoffs_staging
WHERE company LIKE 'casper';

CREATE TABLE `layoffs_staging2` (
  `company` text,
  `location` text,
  `industry` text,
  `total_laid_off` int DEFAULT NULL,
  `percentage_laid_off` float DEFAULT NULL,
  `date` text,
  `stage` text,
  `country` text,
  `funds_raised_millions` int DEFAULT NULL,
  `row_num` int
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

SELECT *
FROM layoffs_staging2;

INSERT INTO layoffs_staging2
SELECT *,
ROW_NUMBER () OVER (PARTITION BY country,company,location,industry,total_laid_off,percentage_laid_off,`date`, stage,funds_raised_millions) as row_num
FROM layoffs_staging;

DELETE
FROM layoffs_staging2
WHERE row_num > 1;

SELECT *
FROM layoffs_staging2
WHERE row_num > 1;

 -- standarize the data which is finding error and fixing it 
 SELECT company,TRIM(company)
FROM layoffs_staging2;

UPDATE layoffs_staging2
SET company = TRIM(company);

-- to see what will be trimmed we did this 
SELECT company, TRIM(company)
FROM layoffs_staging2
WHERE company <> TRIM(company)
   OR CHAR_LENGTH(company) <> CHAR_LENGTH(TRIM(company));

SELECT DISTINCT country,TRIM(TRAILING '.'  from country)
FROM layoffs_staging2
ORDER BY 1;

-- we use this for standarsizing which means if there is redundency in the same and we spot it we will remove that
SELECT *
FROM layoffs_staging2
WHERE industry LIKE 'crypto%'
;

-- this is to work with if some thing there the samw name but place different like crypto, crypto currency and cryptocurrency we have to remove the unnessary writing so for that what we did is 
UPDATE layoffs_staging2
SET industry = 'Crypto'
WHERE industry LIKE 'crypto%';

UPDATE layoffs_staging2
SET location = 'Fredericton'
WHERE location = 'Ferdericton';

UPDATE layoffs_staging2
SET country = TRIM(TRAILING '.'  from country)
WHERE country LIKE 'United States%';

SELECT `date`,
STR_TO_DATE(`date`,'%m/%d/%Y')
FROM layoffs_staging2;

UPDATE layoffs_staging2
SET `date` = STR_TO_DATE(`date`,'%m/%d/%Y');

ALTER TABLE layoffs_staging2
MODIFY COLUMN `date` DATE;

SELECT *
FROM layoffs_staging2
WHERE total_laid_off IS NULL
AND percentage_laid_off IS NULL;

-- turn blanks into NULL first
UPDATE layoffs_staging2
SET industry = NULL
WHERE industry = '';

SELECT *
FROM layoffs_staging2
WHERE industry IS NULL
OR industry = '';

SELECT t1.industry, t2.industry
FROM layoffs_staging2 t1
JOIN layoffs_staging2 t2
  ON t1.company = t2.company
  AND t1.location = t2.location
WHERE (t1.industry IS NULL OR t1.industry = '')
AND t2.industry IS NOT NULL;

-- now after we find what is missing we can update and make the not null to be populated to the null side of the industry 
UPDATE layoffs_staging2 t1
join layoffs_staging2 t2
  ON t1.company=t2.company
  AND t1.location=t2.location
SET t1.industry = t2.industry
WHERE (t1.industry IS NULL OR t1.industry ='')
AND t2.industry IS NOT NULL;

SELECT *
FROM layoffs_staging2
WHERE company LIKE 'Airb%';

-- delete
DELETE
FROM layoffs_staging2
WHERE total_laid_off IS NULL
AND percentage_laid_off IS NULL;

SELECT *
FROM layoffs_staging2;

-- when we want to remove a entire column
ALTER TABLE layoffs_staging2
DROP COLUMN row_num;
