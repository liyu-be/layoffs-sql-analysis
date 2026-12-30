-- Exploratory Data Analysis
SELECT MAX(total_laid_off),MAX(percentage_laid_off)
from layoffs_staging2 LIMIT 100;
SELECT *
from layoffs_staging2
WHERE percentage_laid_off = 1
ORDER BY funds_raised_millions DESC LIMIT 100;
-- what are the company that loss a lot of empoloyees during the pandemic
SELECT country,SUM(total_laid_off)
from layoffs_staging2
GROUP BY country
ORDER BY 2 DESC LIMIT 100;
-- with this you will see when is the laid off happen and from that what we understand is that the time line was when covid 19 start and thee laid off is over right after 3 year of that.
SELECT MIN(`date`),MAX(`date`)
from layoffs_staging2 LIMIT 100;
-- what are industry is highly affected in this laid off time
SELECT industry,SUM(total_laid_off)
from layoffs_staging2
GROUP BY industry
ORDER BY 2 DESC LIMIT 100;
-- what are the date that loss a lot of empoloyees during the pandemic
SELECT YEAR(`date`),SUM(total_laid_off)
from layoffs_staging2
GROUP BY YEAR(`date`)
ORDER BY 2 DESC LIMIT 100;
SELECT SUBSTRING(`date`,1,7) AS `MONTH`, SUM(total_laid_off)
from layoffs_staging2 
WHERE SUBSTRING(`date`,1,7) IS NOT NULL
GROUP BY `MONTH`
ORDER BY 1 ASC LIMIT 100;
with Rolling_Total AS
(
SELECT SUBSTRING(`date`,1,7) AS `MONTH`, SUM(total_laid_off) AS total_off
from layoffs_staging2 
WHERE SUBSTRING(`date`,1,7) IS NOT NULL
GROUP BY `MONTH`
ORDER BY 1 ASC
)
SELECT `MONTH`, total_off, SUM(total_off) OVER(ORDER BY `MONTH`) AS rolling_total
FROM Rolling_Total;
SELECT company,YEAR(`date`),SUM(total_laid_off)
from layoffs_staging2
GROUP BY company,YEAR(`date`)
ORDER by 3 DESC LIMIT 100;
-- use the cte to prepare a temporary storage and work with that 
with company_year(company,years,total_laid_off) AS
(
SELECT company,YEAR(`date`),SUM(total_laid_off)
from layoffs_staging2
GROUP BY company,YEAR(`date`)
), company_year_rank as -- creating the second cte query
(SELECT *,
DENSE_RANK () OVER(PARTITION BY years ORDER BY total_laid_off DESC) as ranking
FROM company_year -- now we creat a partition to know who laid of the most in that year which company
WHERE years IS NOT NULL  -- taking out the null values
ORDER BY ranking 
)
SELECT *
FROM company_year_rank
WHERE ranking <= 5
ORDER BY years,ranking
;
