/*
 select *
from ANALYTICS.DBT_POSTGRES_RDS.DIM_ORGANIZATION
where name ilike '%Conek%';

 */

select org.NAME org_name, fr.ACCOUNT_ID, to_char(fr.REVENUE_DATE, 'YYYY-MM') revenue_month,
       su.USER_NAME account_owner,
       fr.ACCOUNT_OWNER_ID,
       su.TEAM, round(sum(REVENUE_IN_USD)) as REVENUE_IN_USD
from ANALYTICS.DBT_REVENUE.FACT_REVENUES fr
join ANALYTICS.DBT_SALES.DIM_SALESFORCE_USER su on su.USER_ID = fr.ACCOUNT_OWNER_ID
join ANALYTICS.DBT_POSTGRES_RDS.DIM_ORGANIZATION org on org.ORGANIZATION_ID = fr.ORGANIZATION_ID
where fr.ORGANIZATION_ID in (29678, 7594)
and to_char(fr.REVENUE_DATE, 'YYYY-MM') in ('2022-08', '2022-09', '2022-10')
group by 1,2,3,4,5,6
order by 1 desc, 3 desc, 4 desc;

-- UTEL
-- account id: 0014P00003Ciqs0QAB
-- account owner id: 0054P00000DkyicQAB (matias), not natalia (0054P00000CWrjuQAD)

-- conekta
-- account id: 0014P00003Cl7q8QAB
-- account owner id: 0054P00000DrOZ1QAN (christian), not natalia (0054P00000CWrjuQAD)

select ah.id, ACCOUNT_ID, ah.CREATED_DATE, OLD_VALUE, NEW_VALUE, _fivetran_synced, old.USER_NAME, new.USER_NAME, ah.IS_DELETED
from raw.SALESFORCE.ACCOUNT_HISTORY ah
join ANALYTICS.DBT_SALES.DIM_SALESFORCE_USER old on old.USER_ID = ah.OLD_VALUE
join ANALYTICS.DBT_SALES.DIM_SALESFORCE_USER new on new.USER_ID = ah.NEW_VALUE
where field = 'Owner'
and data_type = 'EntityId'
and ACCOUNT_ID = '0014P00003Ciqs0QAB'
order by CREATED_DATE;


select * from raw.SALESFORCE.ACCOUNT_HISTORY where id in ('0176Q00017cTkFZQA0') and ACCOUNT_ID = '0014P00003Ciqs0QAB';
select * from raw.SALESFORCE.ACCOUNT_HISTORY where id in ('0176Q00017cSeEAQA0') and ACCOUNT_ID = '0014P00003Cl7q8QAB';

delete from  raw.SALESFORCE.ACCOUNT_HISTORY where id in ('0176Q00017cTkFZQA0') and ACCOUNT_ID = '0014P00003Ciqs0QAB';
delete from  raw.SALESFORCE.ACCOUNT_HISTORY where id in ('0176Q00017cSeEAQA0') and ACCOUNT_ID = '0014P00003Cl7q8QAB';