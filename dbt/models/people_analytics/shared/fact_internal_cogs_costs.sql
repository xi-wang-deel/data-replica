-- fact_internal_cogs_costs.sql

{{
    config(
        materialized = 'table',
        database = env_var('SNOWFLAKE_PEOPLE_ANALYTICS_DB'),
        schema = 'shared',
        tags = ['daily']
    )
}}

with final as (
    select
        base_month,
        finance_department,
        job_title,
        trim(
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
        ) as simplified_job_title,
        sum(total_active_workers) as active_workers,
        sum(total_hired_workers) as new_workers,
        sum(total_terminated_workers) as termed_workers,
        div0(termed_workers * 12, active_workers) as annualized_attrition_rate,
        round(sum(total_worker_cost_usd_estimated), 2) as flc_usd
    from {{ ref('fact_workers_monthly_activity') }}
    where
        department_top_level = 'COGS'
        and base_month > '2024-01-01'
        and base_month <= date_trunc(month, current_date)
    group by all
    order by 5 desc
)

select
    {{ dbt_utils.generate_surrogate_key(['base_month', 'finance_department', 'job_title']) }} as unique_key,
    *
from final
