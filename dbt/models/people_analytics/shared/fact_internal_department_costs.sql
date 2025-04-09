-- fact_internal_department_costs.sql

{{
    config(
        materialized = 'table',
        database = env_var('SNOWFLAKE_PEOPLE_ANALYTICS_DB'),
        schema = 'shared',
        tags = ['daily']
    )
}}

with base as (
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
    from {{ ref('fact_workers_monthly_activity') }}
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
)

select * from final
