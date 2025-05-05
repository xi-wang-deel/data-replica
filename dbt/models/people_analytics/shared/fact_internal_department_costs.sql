-- fact_internal_department_costs.sql

{{
    config(
        materialized = 'table',
        database = env_var('SNOWFLAKE_PEOPLE_ANALYTICS_DB'),
        schema = 'shared',
        tags = ['daily', 'people']
    )
}}

with monthly_base as (
    select
        base_month,
        legal_entity_name,
        contract_type_main,
        contract_country_code,
        contract_country,
        nationality,
        is_manager,
        job_title,
        department_top_level,
        business_control,
        parent_department,
        department,
        finance_department,
        department_tier_2,
        department_tier_3,
        department_tier_4,
        department_tier_5,
        department_tier_6,
        hr_business_partner,
        dept_head,
        acquired_org,
        -- we will consider the last day of the month for past months and the previous day for the current month 
        round(
            sum(
                case
                    when base_month < date_trunc(month, current_date) and base_date = last_day(base_month) and was_active_last_day_of_month then worker_cost_usd_estimated -- if it is some previous month, we only consider the workers active on the last day of the month
                    when base_month = date_trunc(month, current_date) and base_date = dateadd(day, -1, current_date) and not (was_terminated_this_day) then worker_cost_usd_estimated -- if it is the current month, we get the previous day data
                    else 0
                end
            ), 2)
            as total_worker_cost_usd_estimated,
        count(
            distinct
            case
                when base_month < date_trunc(month, current_date) and base_date = last_day(base_month) and was_active_last_day_of_month then worker_id
                when
                    base_month = date_trunc(month, current_date) and base_date = dateadd(day, -1, current_date) and not (was_terminated_this_day)
                    then worker_id
            end
        ) as total_active_workers,
        count(distinct case when was_hired_this_day then worker_id end) as total_hired_workers,
        count(distinct case when was_terminated_this_day then worker_id end) as total_terminated_workers
    from {{ ref('fact_workers_daily_activity') }}
    group by all
),

base as (
    select
        base_month,
        department_top_level,
        department_tier_2,
        department_tier_3,
        department_tier_4,
        contract_country,
        job_title,
        initcap(lower(trim(
        /* 4) collapse multiple spaces to one */
            regexp_replace(
            /* 3) remove all commas */
                regexp_replace(
                /* 2) replace '&' with 'and' */
                    regexp_replace(
                    /* 1) remove unwanted tokens */
                        job_title,
                        '(\\b(Senior|Junior|I|II|lI|l|APAC|EMEA|Americas|NAM|US|MM|SMB|ENT|Ghostbuster|Associate|/|Enterprise)\\b)',
                        '',
                        1,
                        0,
                        'i'
                    ),
                    '&',
                    'and',
                    1,
                    0,
                    'i'
                ),
                ',',
                ''
            )
        ))) as simplified_job_title,
        sum(total_active_workers) as headcount,
        sum(total_worker_cost_usd_estimated) as worker_cost_usd,
        sum(total_hired_workers) as starters,
        sum(total_terminated_workers) as terminated_workers
    from monthly_base
    where base_month <= date_trunc(month, current_date)
    group by
        all
),

final as (
    select
        {{ dbt_utils.generate_surrogate_key(['base_month','department_top_level', 'department_tier_2', 
            'department_tier_3', 'department_tier_4', 'contract_country', 'job_title']) }} as unique_key,
        base_month,
        department_top_level,
        department_tier_2,
        department_tier_3,
        department_tier_4,
        contract_country,
        simplified_job_title,
        job_title,
        headcount,
        starters,
        terminated_workers,
        worker_cost_usd
    from base
    where headcount + starters + terminated_workers > 0 -- eliminate entries without useful info for the context
)

select * from final
