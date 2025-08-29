/*Project 1*/
/*---------------------------------------------------------------------------------------------------------------------------------------*/

/*1. create staging table to work on*/
create table layoffs_staging           /*2.------inserts columns only*/
like layoffs;

select * from layoffs_staging;

/*3. removing duplicates from layoffs_staging*/
/*3a. creates row_num column, to see instance of each row*/
select *,
row_number() over(
partition by company, location, industry, total_laid_off, percentage_laid_off, 'date', stage, country, funds_raised_millions) as row_num
from layoffs_staging;

/*3b.select the other instance of the row/ select the duplicates*/
with duplicate_cte as
(
select *,
row_number() over(
partition by company, location, industry, total_laid_off, percentage_laid_off, 'date', stage, country, funds_raised_millions) as row_num
from layoffs_staging
)
select *
from duplicate_cte
where row_num > 1;

/*3c. deleting the duplicates by creating new table that doesn't include the duplicates.. since you cant delete on mysql */

CREATE TABLE `layoffs_staging2` (
  `company` text,
  `location` text,
  `industry` text,
  `total_laid_off` int DEFAULT NULL,
  `percentage_laid_off` text,
  `date` text,
  `stage` text,
  `country` text,
  `funds_raised_millions` int DEFAULT NULL,
  `row_num` int
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;


insert into layoffs_staging2
select *,
row_number() over(
partition by company, location, industry, total_laid_off, percentage_laid_off, 'date', stage, country, funds_raised_millions) as row_num
from layoffs_staging;

delete from layoffs_staging2  /*deletes from newly created table*/ 
where row_num > 1;

select * from layoffs_staging2;

/*4. Standardizig data (fixing problem in your data)*/
-- 4a. Removing the space before the company
select company, (trim(company))
from layoffs_staging2;
 
update layoffs_staging2
set company = trim(company);

-- 4b. update the similar industries to be 1 thing i.e Crypto
update layoffs_staging2
set industry = 'Crypto'
where industry like 'Crypto%';

-- 4c. Fix United States. remove the full stop
select distinct country, trim(trailing '.' from country)
from layoffs_staging2
where country like 'United State%'

-- 4d. fix date format from text to date format
select `date`,
str_to_date (`date`, '%m/%m/%Y')
from layoffs_staging2; 

-- 5. Remove NULL values/ populate values
-- 5a. insert industry  for similar company. 1st input null on the blank industries
 
 update layoffs_staging2 t1
 set industry = null
 where industry = '';
 
   update layoffs_staging2 t1
  join layoffs_staging2 t2
     on t1.company = t2.company
	 set t1.industry = t2.industry
     where t1.industry is null
     and t2.industry is not null;
 
 -- 6. Drop column for row number.
 
 alter table layoffs_staging2
 drop column row_num;
 
 select * from layoffs_staging2;
 
