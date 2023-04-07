select EOR_ACTIVE_TYPE, date, count(1)
from DEV_ANALYTICS.DBT_POSTGRES_RDS.FACT_CONTRACTS_ACTIVITY fca
where fca.IS_MONTH_LAST_DAY_OR_NOW = 1
and date in ('2022-08-29', '2022-07-31', '2022-06-30')
and fca.CONTRACT_TYPE = 'eor'
group by 1,2
order by 1,2;

select EOR_ACTIVE_TYPE, CONTRACT_STATUS, count(1)
from DEV_ANALYTICS.DBT_POSTGRES_RDS.FACT_CONTRACTS_ACTIVITY fca
where fca.IS_MONTH_LAST_DAY_OR_NOW = 1
and date in ('2022-07-31')
and fca.CONTRACT_TYPE = 'eor'
group by 1,2
order by 1,2;


select fca.CONTRACT_ID, fca.EOR_ACTIVE_TYPE, fca.START_DATE, eor.REVENUE_AMOUNT_USD
from DEV_ANALYTICS.DBT_POSTGRES_RDS.FACT_CONTRACTS_ACTIVITY fca
left join ANALYTICS.DBT_REVENUE.FACT_EOR_REVENUES eor on eor.CONTRACT_ID = fca.CONTRACT_ID
    and to_char(eor.INVOICE_ISSUED_AT, 'YYYY-MM') = '2022-08'
where fca.IS_MONTH_LAST_DAY_OR_NOW = 1
and date in ('2022-08-29')
and fca.CONTRACT_TYPE = 'eor'
--and fca.EOR_ACTIVE_TYPE = 'live_employee'
order by fca.EOR_ACTIVE_TYPE;


select EOR_TYPE, count(distinct CONTRACT_ID), sum(count(distinct CONTRACT_ID)) over()
from ANALYTICS.DBT_REVENUE.FACT_EOR_REVENUES
where to_char(INVOICE_ISSUED_AT, 'YYYY-MM') = '2022-08'
group by 1

