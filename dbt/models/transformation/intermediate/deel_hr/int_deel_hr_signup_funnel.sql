{{ config(
    materialized = 'view',
    schema = 'deel_hr',
    tags = ['deel_hr','daily']
) }}


with demo_calls_booked as (
    select
        dt.date as date,
        coalesce(count(demo.event_id),0) as ct_demos_booked
    from {{ ref('dim_date') }} as dt
    left join {{ ref('deel_hr_demos_w_mkt_touchpoints') }} demo
        on dt.date = date_trunc(day, demo.created_date)
    where
        dt.date <= current_date
        and dt.date >= '2023-01-22'
    group by 1
),

demos_taken_place as (
    select
        date_trunc(day, act.created_date) as date,
        coalesce(count(distinct org.organization_id),0) as ct_orgs_demos_taken_place
    from {{ ref('salesforce_activities') }} as act
    left join {{ ref('dim_organization') }} as org
        on act.account_id = org.account_id
    where
        act.inbound_product_interest = 'HRIS'
        and act.response_status_cp = 'Accepted'
    group by 1
),

    orgs_first_employee_added_date as (
    select
        organization_id,
        date_trunc(day, created_at) as date
    from {{ ref('fact_contracts') }}
    where
        contract_type = 'hris_direct_employee'
    qualify row_number() over (partition by organization_id order by created_at asc) = 1
    ),

    orgs_second_employee_added_date as (
    select
        organization_id,
        date_trunc(day, created_at) as date
    from {{ ref('fact_contracts') }}
    where
        contract_type = 'hris_direct_employee'
    qualify row_number() over (partition by organization_id order by created_at asc) = 2
    ),

    count_orgs_first_employee as (
    select
        date,
        count(distinct organization_id) as ct_orgs_first_employee
    from orgs_first_employee_added_date
    group by 1
    ),

    count_orgs_second_employee as (
    select
        date,
        count(distinct organization_id) as ct_orgs_second_employee
    from orgs_second_employee_added_date
    group by 1
    ),

    closed_loss_opportunities as (
    select
        date_trunc(day, model.opportunity_created_date) as date,
        coalesce(count(distinct org.organization_id),0) as ct_orgs_opportunities_lost
    from {{ ref('salesforce_model') }} as model
    left join {{ ref('dim_organization') }} as org
        on org.account_id = model.account_id
    where model.product_code = 'DHR'
         and model.is_won = false
         and model.is_closed = true
    group by 1
    ),

    closed_won_opportunities as (
    select
        date_trunc(day, model.opportunity_created_date) as date,
        coalesce(count(distinct org.organization_id),0) as ct_orgs_opportunities_won
    from {{ ref('salesforce_model') }} as model
    left join {{ ref('dim_organization') }} as org
        on org.account_id = model.account_id
    where model.product_code = 'DHR'
         and model.is_won = true
         and model.is_closed = true
    group by 1
    ),

    deel_hr_enabled_orgs as (
    select
        date_trunc(day,deel_hr_access_status_changed_at) as date,
        count(distinct organization_id) as ct_deel_hr_enabled_orgs
    from {{ ref('dim_organization') }}
    where deel_hr_enabled = true
    group by 1
    ),

    organization_contract_commitments as (
    select
        hr.snapshot_date as date,
        hr.organization_id,
        ifnull(pts.pts_target_active_contracts, 0) as target_contracts,
        hr.active_count,
        hr.active_count / target_contracts as ratio,
        case when (target_contracts = hr.active_count and lead(ratio,1) over (partition by hr.organization_id order by hr.snapshot_date) >= 1.0
                        and lag(ratio, 1) over (partition by hr.organization_id order by hr.snapshot_date) < 1.0) or
                    (lag(ratio, 1) over (partition by hr.organization_id order by hr.snapshot_date) is null and ratio >= 1.0)
        then 1 else 0 end as onboarded_date
    from {{ ref('pts_contracts') }} pts
    join {{ ref('deel_hr_usage') }} hr
        on hr.organization_id = pts.organization_id
    where target_contracts != 0
    group by 1,2,3,4,5
    ),

    onboarded_orgs as (
    select
        date,
        count(distinct organization_id) as ct_onboarded_orgs
    from organization_contract_commitments
    where onboarded_date = 1
    group by 1
    ),

    merged_data as (
    select
       dcb.date,
       coalesce(dcb.ct_demos_booked,0) as ct_demos_booked,
       coalesce(dtp.ct_orgs_demos_taken_place,0) as ct_orgs_demos_taken_place,
       coalesce(co1.ct_orgs_first_employee,0) as ct_orgs_first_employee,
       coalesce(co2.ct_orgs_second_employee,0) as ct_orgs_second_employee,
       coalesce(clo.ct_orgs_opportunities_lost,0) as ct_orgs_opportunities_lost,
       coalesce(cwo.ct_orgs_opportunities_won,0) as ct_orgs_opportunities_won,
       coalesce(dhr.ct_deel_hr_enabled_orgs,0) as ct_deel_hr_enabled_orgs,
       coalesce(oo.ct_onboarded_orgs,0) as ct_onboarded_orgs

    from demo_calls_booked dcb
    left join demos_taken_place dtp
        on dcb.date = dtp.date
    left join count_orgs_first_employee co1
        on dcb.date = co1.date
    left join count_orgs_second_employee co2
        on dcb.date = co2.date
    left join closed_loss_opportunities clo
        on dcb.date = clo.date
    left join closed_won_opportunities cwo
        on dcb.date = cwo.date
    left join deel_hr_enabled_orgs dhr
        on dcb.date = dhr.date
    left join organization_contract_commitments occ
        on dcb.date = occ.date
    left join onboarded_orgs oo on dcb.date = oo.date
    )

select *
from merged_data

