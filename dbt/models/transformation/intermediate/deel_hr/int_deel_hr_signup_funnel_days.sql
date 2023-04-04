{{ config(
    materialized = 'table',
    schema = 'deel_hr',
    tags = ['deel_hr','daily']
) }}

with enabled_orgs as (
    select
        organization_id
    from {{ ref('dim_organization') }} as org
    where
        deel_hr_enabled = true
        and (account_id is not null or total_contracts_ever > 0)
),

demos as (
    select
        org.organization_id,
        date_trunc(day,demo.created_date) as demo_booked_date,
        case when demo.end_date_time < current_date then date_trunc(day,demo.end_date_time) end as demo_completed_date
    from {{ ref('deel_hr_demos_w_mkt_touchpoints') }} as demo
    left join {{ ref('dim_organization') }} as org
        on org.account_id = demo.account_id
    where
        demo.inbound_product_interest = 'HRIS'
        and demo.response_status_cp = 'Accepted'
),

orgs_first_employee_added_date as (
     select
        organization_id,
        date_trunc(day, created_at) as first_employee_added_date
     from {{ ref('fact_contracts') }}
     where
        contract_type = 'hris_direct_employee'
     qualify row_number() over (partition by organization_id order by created_at asc) = 1
),

 orgs_second_employee_added_date as (
     select
        organization_id,
        date_trunc(day, created_at) as second_employee_added_date
     from {{ ref('fact_contracts') }}
     where
        contract_type = 'hris_direct_employee'
     qualify row_number() over (partition by organization_id order by created_at asc) = 2
 ),

opportunities as (
     select
        org.organization_id,
        case when model.is_won = true then date_trunc(day,model.close_date) end as opportunity_won_date,
        case when model.is_won = false then date_trunc(day,model.close_date) end as opportunity_lost_date
     from {{ ref('salesforce_model') }} as model
     left join {{ ref('dim_organization') }} as org
        on org.account_id = model.account_id
     where
        model.has_ever_hr_product = 1
        and model.is_closed = true
),

deel_hr_enabled as (
     select
        org.organization_id,
        date_trunc(day,org.deel_hr_access_status_changed_at) as deel_hr_enabled_date
     from {{ ref('dim_organization') }} as org
     where
        org.deel_hr_enabled = true
),

merged_data as (
    select
        enabled_orgs.organization_id,
        demos.demo_booked_date,
        demos.demo_completed_date,
        o1.first_employee_added_date,
        o2.second_employee_added_date,
        op.opportunity_lost_date,
        op.opportunity_won_date,
        dhr.deel_hr_enabled_date

    from enabled_orgs
    left join demos
        on enabled_orgs.organization_id = demos.organization_id
    left join orgs_first_employee_added_date o1
        on enabled_orgs.organization_id = o1.organization_id
    left join orgs_second_employee_added_date o2
        on enabled_orgs.organization_id = o2.organization_id
    left join opportunities op
        on enabled_orgs.organization_id = op.organization_id
    left join deel_hr_enabled dhr
        on enabled_orgs.organization_id = dhr.organization_id
)

select *
from merged_data
