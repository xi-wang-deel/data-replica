-- fact_deel_it_new_user_equip_rate.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'deel_it',
    tags = ['bi_daily'],
) }}

with hris_data as (
    /* HRIS employee data with start dates for new user tracking */
    select
        id,
        organization_id,
        organization_country_name,
        organization_country_is_core,
        date_trunc('day', employee_latest_start_date) as employee_start_day,
        date_trunc('month', employee_latest_start_date) as employee_start_month
    from {{ ref('int_deel_it_hris_employees') }}
),

orgs as (
    /* Distinct organizations from HRIS data for calendar spine */
    select distinct organization_id
    from hris_data
),

calendar_spine as (
    /* Daily calendar spine for all organizations */
    select distinct
        cal.date_day,
        cal.date_month,
        orgs.organization_id
    from {{ ref('int_deel_it_calender') }} as cal
        cross join orgs
    where cal.date_day <= current_date()
),

user_laptops as (
    /* User laptop order data for equipment tracking */
    select
        user_id,
        organization_id,
        user_first_laptop_contract_date as first_laptop_order_day,
        date_trunc('month', user_first_laptop_contract_date) as first_laptop_order_month
    from {{ ref('int_deel_it_users') }}
),

new_user_equip_rate as (
    /* Daily view of new employees and their laptop equipment status */
    select
        spine.date_day,
        spine.organization_id,
        hris.organization_country_name,
        hris.organization_country_is_core,
        hris.id as employee_id,
        laptops.user_id as laptop_user_id
    from calendar_spine as spine
        left join hris_data as hris
            on
                spine.organization_id = hris.organization_id
                and spine.date_day = hris.employee_start_day
        left join user_laptops as laptops
            on
                spine.organization_id = laptops.organization_id
                and spine.date_day = laptops.first_laptop_order_day
),

final as (
    select
        -- ids
        {{ dbt_utils.generate_surrogate_key(['organization_id', 'date_day', 'employee_id', 'laptop_user_id']) }} as unique_key,
        organization_id as hofy_organization_id,
        employee_id,
        laptop_user_id,

        -- strings
        organization_country_name,

        -- numerics
        -- (none in this model)

        -- booleans
        organization_country_is_core,

        -- dates
        date_day

    from new_user_equip_rate
)

select * from final
