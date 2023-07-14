-- VERSION 1 - current year, monthly view
with pending_last_month as (
    select
           to_char(inv.ISSUED_AT, 'YYYY-MM') as mth,
           trim(split_part(inv.description, 'for contract ', 2)) as contract_oid,
           inv.ORGANIZATION_ID,
           round(sum(inv.AMOUNT_USD)) as pending_rev_previous_month
    from ANALYTICS.DBT_POSTGRES_RDS.FACT_INVOICES inv
    where to_char(inv.ISSUED_AT, 'YYYY') = to_char(current_date(),'YYYY')
      and inv.CONTRACT_ID = -208
      and inv.STATUS in ('pending')
    group by 1,2,3
), paid_1_mth_ago as (
    select
           to_char(inv.ISSUED_AT, 'YYYY-MM') as mth,
           trim(split_part(inv.description, 'for contract ', 2)) as contract_oid,
           inv.ORGANIZATION_ID,
           round(sum(inv.AMOUNT_USD)) as paid_rev_1_month_ago
    from ANALYTICS.DBT_POSTGRES_RDS.FACT_INVOICES inv
    where to_char(inv.ISSUED_AT, 'YYYY') = to_char(current_date(),'YYYY')
      and inv.CONTRACT_ID = -208
      and inv.STATUS in ('paid')
    group by 1,2,3
), paid_2_mths_ago as (
    select
           to_char(inv.ISSUED_AT, 'YYYY-MM') as mth,
           trim(split_part(inv.description, 'for contract ', 2)) as contract_oid,
           inv.ORGANIZATION_ID,
           round(sum(inv.AMOUNT_USD)) as paid_rev_2_months_ago
    from ANALYTICS.DBT_POSTGRES_RDS.FACT_INVOICES inv
    where to_char(inv.ISSUED_AT, 'YYYY') = to_char(current_date(),'YYYY')
      and inv.CONTRACT_ID = -208
      and inv.STATUS in ('paid')
    group by 1,2,3
), final_q as (
    select
           ap.mth,
           ap.ORGANIZATION_ID,
           fc.CONTRACT_TYPE,
           case when to_char(fc.EFFECTIVE_DATE, 'YYYY-MM') = to_char(current_date()-interval '1 month','YYYY-MM') then 1 else 0 end is_new,
           sum(ap.pending_rev_previous_month) as pending_rev_previous_month,
           sum(mp.paid_rev_1_month_ago) as paid_rev_1_month_ago,
           sum(fp.paid_rev_2_months_ago) as paid_rev_2_months_ago
    from pending_last_month ap
    join ANALYTICS.DBT_POSTGRES_RDS.FACT_CONTRACTS fc on fc.CONTRACT_OID = ap.contract_oid
    left join paid_1_mth_ago mp on mp.contract_oid = ap.contract_oid and to_char((mp.mth||'-01')::date + interval '1 month', 'YYYY-MM') = ap.mth
    left join paid_2_mths_ago fp on fp.contract_oid = ap.contract_oid and to_char((fp.mth||'-01')::date + interval '2 month', 'YYYY-MM') = ap.mth
    group by 1,2,3,4
    order by 4 desc
)
select
    mth,
    case
        when is_new = 1 then 'New contract'
        when paid_rev_1_month_ago is null and paid_rev_2_months_ago is null then 'Not paid in the previous 2 months'
        when paid_rev_1_month_ago is null and paid_rev_2_months_ago is not null then 'Previous month not paid; 2 months ago paid'
        when paid_rev_1_month_ago is not null and paid_rev_2_months_ago is null then 'Previous month paid; 2 months ago not paid'
        when paid_rev_1_month_ago is not null and paid_rev_2_months_ago is not null then 'Previous month paid; 2 months ago paid'
        else 'no new'
    end as category,
    sum(pending_rev_previous_month) as pending_rev_previous_month,
    sum(sum(pending_rev_previous_month)) over(partition by mth) total_pending_from_previous_past_month
from final_q fq
join ANALYTICS.DBT_POSTGRES_RDS.DIM_ORGANIZATION org on org.ORGANIZATION_ID = fq.ORGANIZATION_ID
--where CONTRACT_TYPE != 'payg_milestones'
group by 1,2
order by 1,2
;

-- VERSION 2 - just last month
with pending_last_month as (
    select
           to_char(inv.ISSUED_AT, 'YYYY-MM') as mth,
           trim(split_part(inv.description, 'for contract ', 2)) as contract_oid,
           inv.ORGANIZATION_ID,
           round(sum(inv.AMOUNT_USD)) as pending_rev_previous_month
    from ANALYTICS.DBT_POSTGRES_RDS.FACT_INVOICES inv
    where to_char(inv.ISSUED_AT, 'YYYY-MM') = to_char(current_date()-interval '3 month','YYYY-MM')
      and inv.CONTRACT_ID = -208
      and inv.STATUS in ('pending')
    group by 1,2,3
), paid_1_mth_ago as (
    select
           to_char(inv.ISSUED_AT, 'YYYY-MM') as mth,
           trim(split_part(inv.description, 'for contract ', 2)) as contract_oid,
           inv.ORGANIZATION_ID,
           round(sum(inv.AMOUNT_USD)) as paid_rev_1_month_ago
    from ANALYTICS.DBT_POSTGRES_RDS.FACT_INVOICES inv
    where to_char(inv.ISSUED_AT, 'YYYY-MM') = to_char(current_date()-interval '4 months','YYYY-MM')
      and inv.CONTRACT_ID = -208
      and inv.STATUS in ('paid')
    group by 1,2,3
), paid_2_mths_ago as (
    select
           to_char(inv.ISSUED_AT, 'YYYY-MM') as mth,
           trim(split_part(inv.description, 'for contract ', 2)) as contract_oid,
           inv.ORGANIZATION_ID,
           round(sum(inv.AMOUNT_USD)) as paid_rev_2_months_ago
    from ANALYTICS.DBT_POSTGRES_RDS.FACT_INVOICES inv
    where to_char(inv.ISSUED_AT, 'YYYY-MM') = to_char(current_date()-interval '5 months','YYYY-MM')
      and inv.CONTRACT_ID = -208
      and inv.STATUS in ('paid')
    group by 1,2,3
), final_q as (
    select
           ap.mth,
           ap.ORGANIZATION_ID,
           fc.CONTRACT_TYPE,
           case when to_char(fc.EFFECTIVE_DATE, 'YYYY-MM') = to_char(current_date()-interval '1 month','YYYY-MM') then 1 else 0 end is_new,
           sum(ap.pending_rev_previous_month) as pending_rev_previous_month,
           sum(mp.paid_rev_1_month_ago) as paid_rev_1_month_ago,
           sum(fp.paid_rev_2_months_ago) as paid_rev_2_months_ago
    from pending_last_month ap
    join ANALYTICS.DBT_POSTGRES_RDS.FACT_CONTRACTS fc on fc.CONTRACT_OID = ap.contract_oid
    left join paid_1_mth_ago mp on mp.contract_oid = ap.contract_oid and to_char((mp.mth||'-01')::date + interval '1 month', 'YYYY-MM') = ap.mth
    left join paid_2_mths_ago fp on fp.contract_oid = ap.contract_oid and to_char((fp.mth||'-01')::date + interval '2 month', 'YYYY-MM') = ap.mth
    group by 1,2,3,4
    order by 4 desc
)
select
    mth,
    case
        when is_new = 1 then 'New contract'
        when paid_rev_1_month_ago is null and paid_rev_2_months_ago is null then 'Not paid in the previous 2 months'
        when paid_rev_1_month_ago is null and paid_rev_2_months_ago is not null then 'Previous month not paid; 2 months ago paid'
        when paid_rev_1_month_ago is not null and paid_rev_2_months_ago is null then 'Previous month paid; 2 months ago not paid'
        when paid_rev_1_month_ago is not null and paid_rev_2_months_ago is not null then 'Previous month paid; 2 months ago paid'
        else 'no new'
    end as category,
    sum(pending_rev_previous_month) as pending_rev_previous_month,
    sum(paid_rev_1_month_ago) as paid_rev_1_month_ago,
    sum(paid_rev_2_months_ago) as paid_rev_2_months_ago,
    sum(sum(pending_rev_previous_month)) over() total_pending_from_previous_past_month
from final_q fq
join ANALYTICS.DBT_POSTGRES_RDS.DIM_ORGANIZATION org on org.ORGANIZATION_ID = fq.ORGANIZATION_ID
--where CONTRACT_TYPE != 'payg_milestones'
group by 1,2
order by 1,2
;

