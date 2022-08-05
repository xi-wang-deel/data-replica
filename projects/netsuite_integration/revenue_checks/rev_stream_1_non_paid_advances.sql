/*
 issue 2:
Example 1:
- AdvanceId: 50471
- Journal Entries: JEINC1638813

 */
select *
from DEV_TRANSFORMATION.DBT_REVENUE.REV_ADVANCE_FEE rev
join ANALYTICS.DBT_FINTECH.FACT_ADVANCES adv on adv.ADVANCE_ID = rev.advance_id
where rev.advance_id = 50471;


select
   case
       when adv.REPAYMENT_AMOUNT > adv.PURCHASED_AMOUNT then 're > pur'
       when adv.REPAYMENT_AMOUNT = adv.PURCHASED_AMOUNT then 're = pur'
       when adv.REPAYMENT_AMOUNT < adv.PURCHASED_AMOUNT then 're < pur'
       else 'Not repaid'
   end as cat, round(sum(rev.AMOUNT_USD)) revenue,
    sum(rev.AMOUNT_USD) / sum(sum(rev.AMOUNT_USD)) over() pct
from DEV_TRANSFORMATION.DBT_REVENUE.REV_ADVANCE_FEE rev
join ANALYTICS.DBT_FINTECH.FACT_ADVANCES adv on adv.ADVANCE_ID = rev.advance_id
group by 1;

select *
from ANALYTICS.DBT_NETSUITE.ns_revenues
where jOURNAL_ENTRY_ID = 'JEINC1638813'
or ENTITY_ID = 50471;


select ADVANCE_ID, STATUS, ADVANCE_AMOUNT, PURCHASED_AMOUNT, REPAYMENT_AMOUNT
from ANALYTICS.DBT_FINTECH.FACT_ADVANCES
where ADVANCE_ID = 50471;