-- fact_workers_monthly_activity.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_PEOPLE_ANALYTICS_DB'),
    schema = 'employees',
    tags = ['people'],
    unique_key = 'unique_key'
) }}

with base as (
    select
        base_month,
        legal_entity_name,
        contract_type_main,
        contract_country_code,
        contract_country,
        nationality,
        is_manager,
        job_title,
        simplified_job_title,
        department_top_level,
        business_control,
        parent_department,
        department,
        finance_department,
        ops_department,
        department_tier_2,
        department_tier_3,
        department_tier_4,
        department_tier_5,
        department_tier_6,
        hr_business_partner,
        dept_head,
        acquired_org,
        -- base_date = base_month so we always just consider the first day of the month
        round(sum(case when base_date = base_month and was_active_first_day_of_month then monthly_compensation_estimated_usd else 0 end), 2)
            as total_monthly_compensation_estimated_usd,
        round(sum(case when base_date = base_month and was_active_first_day_of_month then on_target_bonus_monthly_usd else 0 end), 2)
            as total_on_target_bonus_monthly_usd,
        round(sum(case when base_date = base_month and was_active_first_day_of_month then on_target_commission_monthly_usd else 0 end), 2)
            as total_on_target_commission_monthly_usd,
        round(sum(case when base_date = base_month and was_active_first_day_of_month then ote_usd else 0 end), 2) as total_ote_usd,
        round(sum(case when base_date = base_month and was_active_first_day_of_month then monthly_benefits_plan_cost_usd else 0 end), 2)
            as total_benefits_plan_cost_usd,
        round(sum(case when base_date = base_month and was_active_first_day_of_month then worker_cost_usd_estimated else 0 end), 2)
            as total_worker_cost_usd_estimated,
        count(distinct case when base_date = base_month and was_active_first_day_of_month then worker_id end) as total_active_workers,
        -- Using was_*_this_day instead of was_*_this_month will prevent the metric being counted twice if a worker changes department within the month
        count(distinct case when was_hired_this_day then worker_id end) as total_hired_workers,
        count(distinct case when was_terminated_this_day then worker_id end) as total_terminated_workers,
        count(distinct case when was_job_title_changed_this_day then worker_id end) as total_changed_job_titles,
        count(distinct case when base_date = base_month and is_key_hire then worker_id end) as total_key_hires
    from {{ ref('fact_workers_daily_activity') }}
    group by all

),

final as (
    select
        {{ dbt_utils.generate_surrogate_key(['base_month', 'legal_entity_name', 'contract_type_main', 'contract_country_code', 
        'nationality', 'is_manager', 'department_top_level', 'business_control', 'parent_department', 'department', 'department_tier_2', 'department_tier_3',
         'department_tier_4', 'department_tier_5', 'department_tier_6','finance_department', 'acquired_org','job_title','dept_head','hr_business_partner']) }}
            as unique_key,
        *
    from base
)

select *
from final
