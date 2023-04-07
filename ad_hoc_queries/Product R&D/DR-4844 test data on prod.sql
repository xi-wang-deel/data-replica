select count(1), count(distinct test_profile_id) from dev_transformation.DBT_CLEANING_INPUTS.stg_test_profiles;
select count(1), count(distinct test_org_id) from dev_transformation.DBT_CLEANING_INPUTS.stg_test_organizations;
select count(1), count(distinct test_team_id) from dev_transformation.DBT_CLEANING_INPUTS.stg_test_teams;
select count(1), count(distinct test_legal_entity_id) from dev_transformation.DBT_CLEANING_INPUTS.stg_test_legal_entities;
select count(1), count(distinct test_contract_id) from dev_transformation.DBT_CLEANING_INPUTS.stg_test_contracts;

-- output before moving change to PROD when test invoices excluded from fact invoices
with inv_input as (
    select distinct inv.INVOICE_ID, inv.AMOUNT_USD, inv.TYPE, inv.IS_PARENT_INVOICE, inv.IS_PAID
    from ANALYTICS.DBT_POSTGRES_RDS.FACT_INVOICES inv
    left join dev_transformation.DBT_CLEANING_INPUTS.stg_test_profiles pr1 on pr1.test_profile_id = inv.CLIENT_PROFILE_ID
    left join dev_transformation.DBT_CLEANING_INPUTS.stg_test_profiles pr2 on pr2.test_profile_id = inv.CONTRACTOR_PROFILE_ID
    left join dev_transformation.DBT_CLEANING_INPUTS.stg_test_contracts cc on cc.test_contract_id = inv.CONTRACT_ID
    left join dev_transformation.DBT_CLEANING_INPUTS.stg_test_organizations org on org.test_org_id = inv.ORGANIZATION_ID
    left join dev_transformation.DBT_CLEANING_INPUTS.stg_test_teams tt on tt.test_team_id = inv.TEAM_ID
    where pr1.test_profile_id is not null or pr2.test_profile_id is not null or cc.test_contract_id is not null
    or org.test_org_id is not null or tt.test_team_id is not null
)
select count(distinct INVOICE_ID),
       round(sum(AMOUNT_USD)) amount_usd,
       round(sum(case when IS_PAID = true then AMOUNT_USD end)) paid_amount_usd,
       round(sum(case when IS_PAID = true and TYPE = 'PAYMENT' and IS_PARENT_INVOICE = true then AMOUNT_USD end)) gmv_usd
from inv_input;


-- 21k revenue
with test_profiles_input as (
    select distinct test_profile_id
    from dev_transformation.DBT_CLEANING_INPUTS.stg_test_profiles
), test_contracts_input as (
    select distinct test_contract_id
    from dev_transformation.DBT_CLEANING_INPUTS.stg_test_contracts
), test_teams_input as (
    select distinct test_team_id
    from dev_transformation.DBT_CLEANING_INPUTS.stg_test_teams
), test_orgs_input as (
    select distinct test_org_id
    from dev_transformation.DBT_CLEANING_INPUTS.stg_test_organizations
)
select dr.REVENUE_CATEGORY, round(sum(REVENUE_IN_USD)) REVENUE_IN_USD, round(sum(sum(REVENUE_IN_USD)) over()) total_revenue
from ANALYTICS.DBT_REVENUE.FACT_REVENUES fr
join ANALYTICS.DBT_REVENUE.DIM_REVENUE_STREAM dr on dr.REVENUE_STREAM_ID = fr.REVENUE_STREAM_ID
left join test_profiles_input pr on pr.test_profile_id::text = fr.PROFILE_ID::text
left join test_contracts_input cn on cn.test_contract_id::text = fr.contract_id::text
left join test_teams_input tt on tt.test_team_id::text = fr.team_id::text
left join test_orgs_input tto on tto.test_org_id::text = fr.organization_id::text
where (pr.test_profile_id is not null or cn.test_contract_id is not null or tt.test_team_id is not null or tto.test_org_id is not null)
group by 1
order by 2 desc
;

-- 21k revenue
with test_profiles_input as (
    select distinct test_profile_id
    from dev_transformation.DBT_CLEANING_INPUTS.stg_test_profiles
), test_contracts_input as (
    select distinct test_contract_id
    from dev_transformation.DBT_CLEANING_INPUTS.stg_test_contracts
), test_teams_input as (
    select distinct test_team_id
    from dev_transformation.DBT_CLEANING_INPUTS.stg_test_teams
), test_orgs_input as (
    select distinct test_org_id
    from dev_transformation.DBT_CLEANING_INPUTS.stg_test_organizations
)
select to_char(fr.REVENUE_DATE, 'YYYY-MM'), round(sum(REVENUE_IN_USD)) REVENUE_IN_USD, round(sum(sum(REVENUE_IN_USD)) over()) total_revenue
from ANALYTICS.DBT_REVENUE.FACT_REVENUES fr
join ANALYTICS.DBT_REVENUE.DIM_REVENUE_STREAM dr on dr.REVENUE_STREAM_ID = fr.REVENUE_STREAM_ID
left join test_profiles_input pr on pr.test_profile_id::text = fr.PROFILE_ID::text
left join test_contracts_input cn on cn.test_contract_id::text = fr.contract_id::text
left join test_teams_input tt on tt.test_team_id::text = fr.team_id::text
left join test_orgs_input tto on tto.test_org_id::text = fr.organization_id::text
where (pr.test_profile_id is not null or cn.test_contract_id is not null or tt.test_team_id is not null or tto.test_org_id is not null)
group by 1
order by 2 desc;

with test_profiles_input as (
    select distinct test_profile_id
    from dev_transformation.DBT_CLEANING_INPUTS.stg_test_profiles
), test_contracts_input as (
    select distinct test_contract_id
    from dev_transformation.DBT_CLEANING_INPUTS.stg_test_contracts
), test_teams_input as (
    select distinct test_team_id
    from dev_transformation.DBT_CLEANING_INPUTS.stg_test_teams
), test_orgs_input as (
    select distinct test_org_id
    from dev_transformation.DBT_CLEANING_INPUTS.stg_test_organizations
)
select fr.CONTRACT_ID, pr.test_profile_id, cn.test_contract_id, tt.test_team_id, tto.test_org_id,
       round(sum(REVENUE_IN_USD)) REVENUE_IN_USD, round(sum(sum(REVENUE_IN_USD)) over()) total_revenue
from ANALYTICS.DBT_REVENUE.FACT_REVENUES fr
join ANALYTICS.DBT_REVENUE.DIM_REVENUE_STREAM dr on dr.REVENUE_STREAM_ID = fr.REVENUE_STREAM_ID
left join test_profiles_input pr on pr.test_profile_id::text = fr.PROFILE_ID::text
left join test_contracts_input cn on cn.test_contract_id::text = fr.contract_id::text
left join test_teams_input tt on tt.test_team_id::text = fr.team_id::text
left join test_orgs_input tto on tto.test_org_id::text = fr.organization_id::text
where (pr.test_profile_id is not null or cn.test_contract_id is not null or tt.test_team_id is not null or tto.test_org_id is not null)
and fr.PROFILE_ID in (94791, 103031)
group by 1,2,3,4,5
order by 6 desc;

select *
from dev_transformation.DBT_CLEANING_INPUTS.stg_test_contracts
where test_contract_id in (128623, 316378, 282088);


select *
from raw.DEEL_PUBLIC.CONTRACT;

with profiles_input as (
    select distinct tt.test_profile_id, tt.source, pr.name, pr.EMAIL
    from dev_transformation.DBT_CLEANING_INPUTS.stg_test_profiles tt
    join raw.DEEL_PUBLIC.PROFILE pr on pr.ID = tt.test_profile_id
    qualify row_number() over (partition by test_profile_id order by source desc) = 1
), contracts_input as (
    select distinct tt.test_contract_id
    from dev_transformation.DBT_CLEANING_INPUTS.stg_test_contracts tt
), reve as (
    select PROFILE_ID, sum(REVENUE_IN_USD) REVENUE_IN_USD
    from ANALYTICS.DBT_REVENUE.FACT_REVENUES fr
    left join profiles_input pr on pr.test_profile_id::text = fr.PROFILE_ID::text
    left join contracts_input cn on cn.test_contract_id::text = fr.contract_id::text
    where (pr.test_profile_id is not null or cn.test_contract_id is not null)
    group by 1
)
select pr.test_profile_id, pr.source, pr.NAME, pr.EMAIL,
       count(distinct con.ID) + count(distinct cl.ID) contracts,
       count(distinct inv.ID) invoices,
       round(max(REVENUE_IN_USD)) as REVENUE_IN_USD
from profiles_input pr
left join raw.DEEL_PUBLIC.CONTRACT con on con.CONTRACTOR_ID = pr.test_profile_id
left join raw.DEEL_PUBLIC.CONTRACT cl on cl.CLIENT_ID = pr.test_profile_id
left join raw.DEEL_PUBLIC.INVOICE inv on inv.USER_ID = pr.test_profile_id
left join reve on reve.PROFILE_ID = pr.test_profile_id
group by 1,2,3,4
order by 7 desc nulls last;


select client_legal_entity_id from raw.DEEL_PUBLIC.CONTRACT
