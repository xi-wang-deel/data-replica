-- rpt_prm_country_assignment_by_month.sql

{{ config(
   materialized = 'table',
   database = env_var('SNOWFLAKE_ANALYTICS_DB'),
   schema = 'payroll',
   tags = ['daily']
) }}

with prm_capacity as (
    select
        date_trunc(month, date) as month_of,
        admin_profile_id,
        assigned_email,
        assigned_role,
        assigned_full_name,
        count(distinct country) as count_country_assigned,
        1 / count(distinct country) as prm_capacity_per_country


    from {{ ref('fact_prm_capacity') }}
    where
        assignment_type = 'Country Assignment'
        and date <= current_date()
    group by all
),

final as (
    select distinct
        {{ dbt_utils.generate_surrogate_key(['pc.month_of','pc.admin_profile_id','pc.assigned_role','ca.country']) }} as unique_key,
        pc.month_of,
        pc.admin_profile_id,
        pc.assigned_email,
        pc.assigned_role,
        pc.assigned_full_name,
        pc.count_country_assigned,
        pc.prm_capacity_per_country,
        ca.country

    from prm_capacity as pc
        left join {{ ref('fact_prm_capacity') }} as ca
            on
                pc.admin_profile_id = ca.admin_profile_id
                and pc.month_of = date_trunc(month, ca.date)
    where ca.country is not null
)

select
    unique_key,
    month_of,
    admin_profile_id,
    assigned_email,
    assigned_role,
    assigned_full_name,
    count_country_assigned,
    prm_capacity_per_country,
    country

from final
