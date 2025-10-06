{{ config(
    materialized = "table",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "onboarding",
    tags = ["hourly", "product"]
) }}

-- Getting all contracts
with contracts_data as (
    select
        organization_id,
        contract_id,
        eor_employee_contract_id,
        contract_type,
        created_at,
        status,
        eor_has_work_visa as has_work_visa,
        msa_type
    from
        {{ ref('int_contracts') }}
),

--Getting when Deel HR has been switched
-- The data in deel_hr_access_status_changed_at gives us only the last change of the status, meaning if the user switches HR off then we will miss the date on which they switched in on
-- and count it only from the switiched off date. This is currently we have as dates.
deel_hr_enabled as (
    select distinct
        organization_id,
        date_trunc(month, deel_hr_access_status_changed_at)::date as deel_hr_enabled_date,
        case when deel_hr_access_status_changed_at is not null then 1 else 0 end as deel_hr_enabled
    from {{ ref('dim_organization') }}
    where deel_hr_access_status_changed_at is not null
),

-- counting total contracts per organization, no matter the status of the contract and counterparties - Deel - Client and Deel - End Client : both contracts are counted
-- for GP we count the end contract
-- for Shield we count the MSA as it is the original agreement and permission to use Shield
grouping_data as (
    select
        coalesce(fc.organization_id, dhe.organization_id) as organization_id,
        coalesce(date_trunc(month, fc.created_at)::date, dhe.deel_hr_enabled_date) as contract_date,
        count_if(fc.contract_type = 'eor') + count(distinct fc.eor_employee_contract_id) as total_eor_contracts, -- Sum Client and Employee agreements
        count_if(fc.contract_type in ('ongoing_time_based', 'time_based')) as total_fixed_contracts,
        count_if(fc.contract_type in ('payg_tasks', 'pay_as_you_go_time_based')) as total_payg_contracts,
        count_if(fc.contract_type in ('milestones', 'payg_milestones')) as total_milestone_contracts,
        count_if(
            fc.contract_type in ('payg_tasks', 'pay_as_you_go_time_based', 'ongoing_time_based', 'time_based', 'milestones', 'payg_milestones')
        ) as total_contractor_contracts,
        count_if(fc.contract_type = 'global_payroll') as total_gp_contracts,
        count(distinct case when fc.msa_type = 'shield_msa' then fc.contract_id end) as total_shield_msa_contracts,
        count_if(fc.has_work_visa = true) as total_mobility_contracts,
        count_if(dhe.deel_hr_enabled = 1) as deel_hr_enabled
    from contracts_data as fc
        full outer join deel_hr_enabled as dhe
            on
                fc.organization_id = dhe.organization_id
                and fc.created_at = dhe.deel_hr_enabled_date
    group by 1, 2
    order by 1, 2
),

-- Getting all contracts commulatively for the dates on which they had some kind of a contract
-- Here, per organization we are getting only the dates where a contract has been made (we have missing dates, which we fill in the next CTEs)
total_contracts_per_org_historically as (
    select
        gd.organization_id,
        gd.contract_date as date,
        gd.total_eor_contracts,
        sum(gd.total_eor_contracts) over (partition by gd.organization_id order by gd.contract_date) as cumulative_eor_contracts,
        gd.total_contractor_contracts,
        sum(gd.total_contractor_contracts) over (partition by gd.organization_id order by gd.contract_date) as cumulative_contractor_contracts,
        gd.total_gp_contracts,
        sum(gd.total_gp_contracts) over (partition by gd.organization_id order by gd.contract_date) as cumulative_gp_contracts,
        gd.total_shield_msa_contracts,
        sum(gd.total_shield_msa_contracts) over (partition by gd.organization_id order by gd.contract_date) as cumulative_shield_msa_contracts,
        gd.total_mobility_contracts,
        sum(gd.total_mobility_contracts) over (partition by gd.organization_id order by gd.contract_date) as cumulative_mobility_contracts,
        gd.deel_hr_enabled,
        sum(gd.deel_hr_enabled) over (partition by gd.organization_id order by gd.contract_date) as cumulative_deel_hr
    from grouping_data as gd
    order by 1, 2
),

-- Switching the logic to get a marker (1 or 0) if the org had each specific kind of contract per every date and the total products per date
org_has_specific_contract_logic as (
    select
        organization_id,
        date,
        case when cumulative_eor_contracts > 0 then 1 else 0 end as total_eor_enabled,
        case when cumulative_contractor_contracts > 0 then 1 else 0 end as total_contractor_enabled,
        case when cumulative_shield_msa_contracts > 0 then 1 else 0 end as total_shield_enabled,
        case when cumulative_gp_contracts > 0 then 1 else 0 end as total_gp_enabled,
        case when cumulative_mobility_contracts > 0 then 1 else 0 end as total_mobility_enabled,
        case when cumulative_deel_hr > 0 then 1 else 0 end as total_deel_hr_enabled,
        total_eor_enabled
        + total_contractor_enabled
        + total_shield_enabled
        + total_gp_enabled
        + total_mobility_enabled
        + total_deel_hr_enabled as total_products_per_org
    from total_contracts_per_org_historically
),

-- FROM THIS POINT ON - getting all the orgs with their respective creation dates, setting per org every following month after the creation and joining with contracts data
-- Getting all orgs and their respective creation date
org_created_date as (
    select
        date_trunc(month, created_date)::date as created_date,
        organization_id
    from {{ ref('dim_organization') }}
    order by 2
),

--Getting all dates in general - from the creation date of the first org till now
all_dates as (
    select date_trunc(month, date)::date as date
    from {{ ref('dim_date') }}
    where date >= '2019-01-14' and date <= current_date
),

-- Joining all dates with the creation dates of the orgs and leaving only the dates after the creation of the org
final_orgs_dates as (
    select distinct
        ad.date,
        od.organization_id
    from all_dates as ad
        left join org_created_date as od on ad.date >= od.created_date
    order by 2, 1
),

-- Joining with contracts data, by leaving only the dates after the creation of the org per org (if an org has been created on 2023-01-01 then we do not need the previous dates for this org)
cleaning_dates as (
    select distinct
        fod.date as org_created_at_date,
        tppo.*
    from org_has_specific_contract_logic as tppo
        full outer join final_orgs_dates as fod
            on
                tppo.organization_id = fod.organization_id
                and tppo.date <= fod.date
    order by 1, 3
),

-- Ranking all the org and contracts data so we can get the last contracts data per date per org
ranks as (
    select
        *,
        row_number() over (partition by organization_id, org_created_at_date order by org_created_at_date, date) as rank
    from cleaning_dates
),

-- Getting the last rank per date per org
last_rank as (
    select
        *,
        last_value(rank) over (partition by organization_id, org_created_at_date order by organization_id, date) as last_rank
    from ranks
)

-- Actually getting only the dates with contracts data for all dates from the creation of the org till now
-- All dates on which the org did not have a newly created contract, will get the values from the previous month on which they did have a value on
select
    organization_id,
    org_created_at_date,
    total_eor_enabled,
    total_contractor_enabled,
    total_shield_enabled,
    total_gp_enabled,
    total_mobility_enabled,
    total_deel_hr_enabled,
    total_products_per_org
from last_rank
where rank = last_rank
order by 1, 2
