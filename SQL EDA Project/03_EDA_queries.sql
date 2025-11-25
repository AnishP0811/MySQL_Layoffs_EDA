SELECT count(*) FROM layoffs_staging2;

-- Date range
SELECT
    MIN(`date`),
    MAX(`date`)
FROM layoffs_staging2;

-- Which company has layed off most employees on 1 particular day
SELECT company, MAX(total_laid_off) AS max_layoff
FROM layoffs
group by company
order by max_layoff DESC
LIMIT 1;
-- Exact date of layoff by Google
SELECT company, date, total_laid_off
FROM layoffs_staging2
WHERE total_laid_off = 12000;

-- Companies that layed off the entire employees
SELECT *
FROM layoffs_staging2
WHERE percentage_laid_off = 1
ORDER BY total_laid_off DESC;

-- Industry wise layoffs
SELECT DISTINCT industry, SUM(total_laid_off) AS total
FROM layoffs_staging2
WHERE industry IS NOT NULL
GROUP BY industry
ORDER BY total DESC;

-- SUM of total layoffs by each company
SELECT company, SUM(total_laid_off)
FROM layoffs_staging2
GROUP BY company
ORDER BY 2 DESC;

-- Country wise layoffs
SELECT country, SUM(total_laid_off)
FROM layoffs_staging2
GROUP BY country
ORDER BY 2 DESC; 

-- Date wise layoffs
SELECT YEAR(`date`) AS yr, SUM(total_laid_off)
FROM layoffs_staging2
GROUP BY yr 
ORDER BY 1 DESC; 

-- Monthly rolling layoffs
SELECT SUBSTRING(`date`, 1, 7) AS months, SUM(total_laid_off)
FROM layoffs_staging2
WHERE SUBSTRING(`date`, 1, 7) IS NOT NULL
GROUP BY months
ORDER BY 1;

WITH rolling_total AS (
SELECT SUBSTRING(`date`, 1, 7) AS `MONTH`, SUM(total_laid_off) AS stl
FROM layoffs_staging2
WHERE SUBSTRING(`date`, 1, 7) IS NOT NULL
GROUP BY `MONTH`
ORDER BY 1
)
SELECT `MONTH`, stl, SUM(stl) OVER(ORDER BY `MONTH`) AS rolling_total
FROM rolling_total;


SELECT 
    company, YEAR(`date`) AS yr, SUM(total_laid_off)
FROM
    layoffs_staging2
GROUP BY company , yr
ORDER BY 3 DESC;

-- Top 5 companies based on total layoffs in each year
WITH company_year(company, years, total_laid_off) AS (
SELECT company, YEAR(`date`) AS yr, SUM(total_laid_off)
FROM layoffs_staging2
GROUP BY company, yr
), company_year_rank AS (
SELECT *, 
	DENSE_RANK() OVER(PARTITION BY years ORDER BY total_laid_off DESC) AS Ranking
FROM company_year
WHERE years IS NOT NULL
)
SELECT *
FROM company_year_rank
WHERE Ranking <= 5;










