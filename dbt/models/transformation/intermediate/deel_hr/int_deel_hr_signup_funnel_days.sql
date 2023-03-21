{{ config(
    materialized = 'table',
    schema = 'deel_hr',
    tags = ['deel_hr','daily']
) }}

with demos as (
    select
        organization_id,
        date_trunc(day,demo.CREATED_DATE) as demo_booked_date,
        case when demo.end_date_time < current_date then date_trunc(day,demo.END_DATE_TIME) end as demo_completed_date
    from {{ ref('deel_hr_demos_w_mkt_touchpoints') }} as demo
    left join {{ ref('dim_organization') }} as org
        on org.ACCOUNT_ID = demo.ACCOUNT_ID
    where
        INBOUND_PRODUCT_INTEREST = 'HRIS'
        and RESPONSE_STATUS_CP = 'Accepted'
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
            ORGANIZATION_ID,
            case when model.is_won = true then date_trunc(day,CLOSE_DATE) end as opportunity_won_date,
            case when model.is_won = false then date_trunc(day,CLOSE_DATE) end as opportunity_lost_date
         from {{ ref('salesforce_model') }} as model
         left join {{ ref('dim_organization') }} as org
            on org.ACCOUNT_ID = model.ACCOUNT_ID
         where
            model.has_ever_hr_product = 1
            and model.IS_CLOSED = true
     ),

     deel_hr_enabled as (
         select
            organization_id,
            date_trunc(day,DEEL_HR_ACCESS_STATUS_CHANGED_AT) as deel_hr_enabled_date
         from {{ ref('dim_organization') }} as org
         where
            DEEL_HR_ENABLED = true
     ),

    merged_data as (
        select demos.ORGANIZATION_ID,
               demos.demo_booked_date,
               demos.demo_completed_date,
               o1.first_employee_added_date,
               o2.second_employee_added_date,
               op.opportunity_lost_date,
               op.opportunity_won_date,
               dhr.deel_hr_enabled_date

        from demos
        left join orgs_first_employee_added_date o1 on demos.ORGANIZATION_ID = o1.ORGANIZATION_ID
        left join orgs_second_employee_added_date o2 on demos.ORGANIZATION_ID = o2.ORGANIZATION_ID
        left join opportunities op on demos.ORGANIZATION_ID = op.ORGANIZATION_ID
        left join deel_hr_enabled dhr on demos.ORGANIZATION_ID = dhr.ORGANIZATION_ID)

select *
from merged_data