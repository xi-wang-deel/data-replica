{{ config(
    materialized = 'table',
    schema = 'deel_hr',
    tags = ['deel_hr','daily']
) }}


with demo_calls_booked as (
    select
        e.created_at::date as date,
        coalesce(count(e.activity_id), 0) as ct_demos_booked
    from
        {{ ref('dim_date') }} as dt
        left join
            {{ ref('stg_salesforce_deel__events') }} as e
            on dt.date = date_trunc(day, e.created_at)
    where
        e.inbound_product_interest = 'HRIS'
        and e.activity_at::date >= '2023-01-22'
    group by 1
),

demos_taken_place as (
    select
        date_trunc(day, act.created_at) as date,
        coalesce(count(distinct org.organization_id), 0) as ct_orgs_demos_taken_place
    from
        {{ ref('tmp_salesforce_activities') }} as act
        left join {{ ref('dim_organization') }} as org
            on act.account_id = org.account_id
    where
        act.inbound_product_interest = 'HRIS'
        and act.response_status = 'Accepted'
    group by 1
),

orgs_first_employee_added_date as (
    select
        con.organization_id,
        org.is_tfour_release,
        date_trunc(day, con.created_at) as date
    from
        {{ ref('fact_contracts') }} as con
        left join {{ ref('dim_organization') }} as org
            on con.organization_id = org.organization_id
    where
        con.contract_type = 'hris_direct_employee'
    qualify row_number() over (partition by con.organization_id order by con.created_at asc) = 1
),

orgs_second_employee_added_date as (
    select
        con.organization_id,
        org.is_tfour_release,
        date_trunc(day, con.created_at) as date
    from
        {{ ref('fact_contracts') }} as con
        left join
            {{ ref('dim_organization') }} as org
            on con.organization_id = org.organization_id
    where
        con.contract_type = 'hris_direct_employee'
    qualify row_number() over (partition by con.organization_id order by con.created_at asc) = 2
),

count_orgs_first_employee as (
    select
        date,
        count(distinct organization_id) as ct_orgs_first_employee,
        count(distinct case when is_tfour_release then organization_id end) as ct_tfour_orgs_first_employee
    from orgs_first_employee_added_date
    group by 1
),

count_orgs_second_employee as (
    select
        date,
        count(distinct organization_id) as ct_orgs_second_employee,
        count(distinct case when is_tfour_release then organization_id end) as ct_tfour_orgs_second_employee
    from orgs_second_employee_added_date
    group by 1
),

closed_loss_opportunities as (
    select
        date_trunc(day, opportunities.opportunity_created_at) as date,
        coalesce(count(distinct accounts.organization_id), 0) as ct_orgs_opportunities_lost
    from
        {{ ref('int_salesforce_opportunities') }} as opportunities
        left join {{ ref('salesforce_accounts') }} as accounts
            on opportunities.account_id = accounts.account_id
    where
        opportunities.product_code_list like '%DHR%'
        and opportunities.stage_name = 'Closed Lost'
    group by 1
),

closed_won_opportunities as (
    select
        date_trunc(day, opportunities.opportunity_created_at) as date,
        coalesce(count(distinct accounts.organization_id), 0) as ct_orgs_opportunities_won
    from
        {{ ref('int_salesforce_opportunities') }} as opportunities
        left join {{ ref('salesforce_accounts') }} as accounts
            on opportunities.account_id = accounts.account_id
    where
        opportunities.product_code_list like '%DHR%'
        and opportunities.stage_name = 'Closed Won'
    group by 1
),

deel_hr_enabled_orgs as (
    select
        date_trunc(day, deel_hr_access_status_changed_at) as date,
        count(distinct organization_id) as ct_deel_hr_enabled_orgs,
        count(distinct case when is_tfour_release then organization_id end) as ct_deel_hr_enabled_tfour_orgs
    from {{ ref('dim_organization') }}
    where deel_hr_enabled = true
    group by 1
),

merged_data as (
    select
        dcb.date as date,
        coalesce(dcb.ct_demos_booked, 0) as ct_demos_booked,
        coalesce(dtp.ct_orgs_demos_taken_place, 0) as ct_orgs_demos_taken_place,
        coalesce(co1.ct_orgs_first_employee, 0) as ct_orgs_first_employee,
        coalesce(co1.ct_tfour_orgs_first_employee, 0) as ct_tfour_orgs_first_employee,
        coalesce(co2.ct_orgs_second_employee, 0) as ct_orgs_second_employee,
        coalesce(co2.ct_tfour_orgs_second_employee, 0) as ct_tfour_orgs_second_employee,
        coalesce(clo.ct_orgs_opportunities_lost, 0) as ct_orgs_opportunities_lost,
        coalesce(cwo.ct_orgs_opportunities_won, 0) as ct_orgs_opportunities_won,
        coalesce(dhr.ct_deel_hr_enabled_orgs, 0) as ct_deel_hr_enabled_orgs,
        coalesce(dhr.ct_deel_hr_enabled_tfour_orgs, 0) as ct_deel_hr_enabled_tfour_orgs

    from
        demo_calls_booked as dcb
        left join demos_taken_place as dtp
            on dcb.date = dtp.date
        left join count_orgs_first_employee as co1
            on dcb.date = co1.date
        left join count_orgs_second_employee as co2
            on dcb.date = co2.date
        left join closed_loss_opportunities as clo
            on dcb.date = clo.date
        left join closed_won_opportunities as cwo
            on dcb.date = cwo.date
        left join deel_hr_enabled_orgs as dhr
            on dcb.date = dhr.date
)

select *
from merged_data
