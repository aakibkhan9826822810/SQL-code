-- for finding duplicates
with DT as (select *,
row_number()over(partition by company, location, industry,total_laid_off,
percentage_laid_off,date,stage,country,funds_raised_millions order by company ) as rn
from layoffs)
select * from DT where rn > 1 ;

-- for create new table like layoffs and add new column 
create table clean_layoffs like layoffs;
alter table clean_layoffs add column rn int;

-- for inserting data into new table with row number 
insert into clean_layoffs 
select *,
row_number()over(partition by company, location, industry,total_laid_off,
percentage_laid_off,date,stage,country,funds_raised_millions order by company ) as rn
from layoffs;

-- for deleating duplicates 
delete from clean_layoffs 
where rn > 1;

-- checking nulls and treating it in company 
select * from clean_layoffs
where company is null or company = '' or lower(company) = 'null';

-- checking nulls and treating it in location 
select * from clean_layoffs
where location is null or location = '' or lower(location) = 'null';

-- checking nulls and treating it in industry 
select * from clean_layoffs
where industry is null or industry = '' or lower(industry) = 'null';

update clean_layoffs
set  industry = null
where industry = '' or lower(industry) = 'null';

update clean_layoffs a 
join clean_layoffs b
on a.company = b.company and a.location = b.location 
set a.industry = b.industry
where a.industry is null and b.industry is not null;


update clean_layoffs
set  industry = 'Crypto Currency'
where lower(industry) like 'crypt%';

select distinct industry from clean_layoffs
order by industry asc;

-- checking nulls and treating it in date 
-- SELECT *
-- FROM clean_layoffs
-- WHERE STR_TO_DATE(date, '%c/%e/%Y') IS NULL;
-- 
-- DATE_FORMAT(STR_TO_DATE(date_column, '%c/%e/%Y'), '%d-%m-%Y')
-- 
-- select * from clean_layoffs
-- where lower(stage) = 'post-ipo' and lower(country)= 'united states' and lower(industry)='other'

-- checking nulls and treating it in country 
select * from clean_layoffs
where country is null or country = '' or lower(country) = 'null';

update clean_layoffs
set  country = 'United States'
where lower(country) like 'United Stat%';

select distinct country from clean_layoffs
order by country asc;

-- checking nulls and treating it in stage 
select * from clean_layoffs
where stage is null or stage = '' or lower(stage) = 'null';


select count(*) as p,
SUM(COALESCE(funds_raised_millions, 0)) AS t,
round(avg(COALESCE(funds_raised_millions, 0)),2)as g,
stage
from clean_layoffs
group by stage 
