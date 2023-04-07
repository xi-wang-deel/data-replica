-- MoM new added EORs vs terminated EORs, from Jun to Oct
with new_q as (
    select to_char(ee.ACTUAL_START_DATE, 'YYYY-MM') mth, count(distinct fc.CONTRACT_ID) new_starting_eors
    from ANALYTICS.DBT_POSTGRES_RDS.FACT_CONTRACTS fc
    join ANALYTICS.DBT_EOR.FACT_EOR_CONTRACTS ee on ee.CONTRACT_ID = fc.CONTRACT_ID
    where ee.ACTUAL_START_DATE between '2022-06-01' and '2022-10-31'
    and ee.is_fully_countersigned = true
    group by 1
    order by 1
), term_q as (
    select to_char(tt.CREATED_AT, 'YYYY-MM') mth, count(distinct fc.CONTRACT_ID) terminated_eors
    from ANALYTICS.DBT_POSTGRES_RDS.FACT_CONTRACTS fc
    join ANALYTICS.DBT_EOR.FACT_EOR_CONTRACTS ee on ee.CONTRACT_ID = fc.CONTRACT_ID
    join ANALYTICS.DBT_EOR.FACT_EOR_TERMINATIONS tt on tt.EOR_CONTRACT_ID = ee.EOR_CONTRACT_ID
    where tt.CREATED_AT between '2022-06-01' and '2022-10-31'
    and ee.is_fully_countersigned = true
    and tt.STATUS != 'CANCELLED'
    and tt.TERMINATION_TYPE in ('NORMAL', 'RESIGNATION')
    group by 1
    order by 1
)
select new_q.mth, new_q.new_starting_eors, term_q.terminated_eors, new_q.new_starting_eors - term_q.terminated_eors
from new_q
left join term_q on term_q.mth = new_q.mth
order by 1;

-- Same for contractors
with new_q as (
    select to_char(fc.effective_date, 'YYYY-MM') mth, count(distinct fc.CONTRACT_ID) new_starting_contractors
    from ANALYTICS.DBT_POSTGRES_RDS.FACT_CONTRACTS fc
    where fc.EFFECTIVE_DATE between '2022-06-01' and '2022-10-31'
    and fc.CLIENT_SIGNED_AT is not null and fc.CONTRACTOR_SIGNED_AT is not null
    and fc.contract_type not in ('eor', 'employee')
    group by 1
    order by 1
), end_q as (
    select to_char(fc.completed_at, 'YYYY-MM') mth, count(distinct fc.CONTRACT_ID) ending_contractors
    from ANALYTICS.DBT_POSTGRES_RDS.FACT_CONTRACTS fc
    where fc.COMPLETED_AT between '2022-06-01' and '2022-10-31'
    and fc.CLIENT_SIGNED_AT is not null and fc.CONTRACTOR_SIGNED_AT is not null
    and fc.contract_type not in ('eor', 'employee')
    group by 1
    order by 1
)
select new_q.mth, new_q.new_starting_contractors, end_q.ending_contractors, new_q.new_starting_contractors - end_q.ending_contractors
from new_q
join end_q on end_q.mth = new_q.mth
order by 1;

-- new / churned payable
with new_payable as (
    select to_char(foa.DATE, 'YYYY-MM-01') mth, sum(NEW_CONTRACTOR_CONTRACTS_PAYABLE) new_contractor_contracts_payable
    from ANALYTICS.DBT_SALES.FACT_ORGANIZATION_ACTIVITY foa
    where foa.DATE between '2022-02-01' and '2022-10-31'
    group by 1
    order by 1
), term as (
    select ANALYSED_MONTH as mth, count(distinct CONTRACT_ID) churned_contracts
    from ANALYTICS.DBT_SUCCESS.CHURN_CONTRACTS
    where ANALYSED_MONTH between '2022-02-01' and '2022-10-31'
    and CONTRACT_ACTIVITY_TYPE in ('at risk')
    and CONTRACT_TYPE not in ('eor', 'pay_as_you_go_time_based', 'shield_msa')
    group by 1
    order by 1
)
select new_payable.mth, new_payable.new_contractor_contracts_payable, term.churned_contracts, new_payable.new_contractor_contracts_payable - term.churned_contracts
from new_payable
join term on term.mth = new_payable.mth
order by 1;

select CONTRACT_ACTIVITY_TYPE, count(distinct CONTRACT_ID)
from ANALYTICS.DBT_SUCCESS.CHURN_CONTRACTS
where ANALYSED_MONTH between '2022-06-01' and '2022-10-31'
and CONTRACT_TYPE not in ('eor')
group by 1
order by 1;

-- average nb of EOR & contractors per SMB/MM customer, MoM since Jan 22
select to_char(foa.DATE, 'YYYY-MM') mth, org.COMPANY_SEGMENT,
       avg(coalesce(TOTAL_EOR_CONTRACTS_ACTIVE,0)) avg_eor_contracts_active, avg(coalesce(CONTRACTOR_CONTRACTS_ACTIVE,0)) avg_contractor_contracts_active,
       avg(coalesce(TOTAL_EOR_CONTRACTS_PAYABLE,0)) avg_eor_contracts_payable, avg(coalesce(CONTRACTOR_CONTRACTS_PAYABLE,0)) avg_contractor_contracts_payable
from ANALYTICS.DBT_SALES.FACT_ORGANIZATION_ACTIVITY foa
join ANALYTICS.DBT_POSTGRES_RDS.DIM_ORGANIZATION org on org.ORGANIZATION_ID = foa.ORGANIZATION_ID
where org.COMPANY_SEGMENT in ('SMB', 'MM')
and foa.DATE between '2022-01-01' and '2022-10-31'
group by 1,2
order by 2,1;
