use schema raw.api;
use role unloader;
use warehouse integrations;      
COPY INTO @s3_stage_looker_exports/ARR_customer.csv from 
(with cte_total as(
SELECT coalesce(organization_id::varchar,''NULL'') as "Organization ID",     
round(sum(ARR_IN_USD)) as "ARR in USD" FROM ANALYTICS.DBT_REVENUE.FACT_REVENUES 
WHERE to_char(revenue_date, ''YYYY-MM'') = to_char(current_date() - interval ''1 month'', ''YYYY-MM'') 
GROUP BY 1 order by 2 desc)

select "Organization ID", 
case 
    when "ARR in USD" > 1000000 then round("ARR in USD"/1000000,2) || ''M''
    when "ARR in USD" > 1000 then round("ARR in USD"/1000,2) || ''K''
    else "ARR in USD"::text
end as "ARR in USD"

from cte_total) 
SINGLE=true overwrite=true HEADER=TRUE;