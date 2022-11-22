select company_segment, company_size_segment, company_size_c, count(1)
from DEV_TRANSFORMATION.DBT_SALESFORCE.ACTIVE_SALESFORCE_ACCOUNTS
where COMPANY_SEGMENT = 'N/A'
group by 1,2,3
order by 1 asc, 4 desc;


select company_size, count(1)
from DEV_TRANSFORMATION.DBT_SALESFORCE.ACTIVE_SALESFORCE_ACCOUNTS
where COMPANY_SEGMENT = 'MM'
group by 1
order by 2 desc;

select prod.ACCOUNT_ID,
       prod.COMPANY_SIZE_C, prod.COMPANY_SIZE_SEGMENT, prod.COMPANY_SEGMENT,
       dev.COMPANY_SIZE, dev.COMPANY_SIZE_SEGMENT, dev.COMPANY_SEGMENT
from TRANSFORMATION.DBT_SALESFORCE.ACTIVE_SALESFORCE_ACCOUNTS prod
join DEV_TRANSFORMATION.DBT_SALESFORCE.ACTIVE_SALESFORCE_ACCOUNTS dev on dev.ACCOUNT_ID = prod.ACCOUNT_ID
where prod.company_size_segment <> dev.company_size_segment
and not (prod.COMPANY_SEGMENT = 'MM' and dev.COMPANY_SEGMENT = 'ENT')
;