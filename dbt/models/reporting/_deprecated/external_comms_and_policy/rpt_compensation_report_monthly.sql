-- rpt_compensation_report_monthly.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'external_comms_and_policy',
    tags = ['daily'],
    enabled = false
) }}

-- Date spine
with date_base as (
    select date_trunc('month', date) as month
    from {{ ref('dim_date') }}
    where date <= current_date()
),

-- Monthly aggregations for compensation metrics
final as (
    select
        d.month,
        e.job_title,
        c.contract_type_group,
        c.contract_country,
        c.contract_state,
        c.worker_citizen_country,
        c.worker_residential_country,
        c.industry,
        c.organization_country_code,
        count(distinct e.contract_id) as distinct_contract_count,
        count(distinct e.organization_id) as distinct_organization_count,
        round(avg(e.compensation_rate_usd), 1) as avg_compensation_rate_usd,
        round(avg(e.annualized_compensation_estimated_usd), 1) as avg_annualized_compensation_estimated_usd

    from date_base as d
        inner join {{ ref('int_employment_terms_scd') }} as e
            on d.month between date_trunc('month', e.effective_from) and coalesce(date_trunc('month', e.effective_to), current_date)
        left join {{ ref('int_contracts') }} as c
            on e.contract_id = c.contract_id
    group by 1, 2, 3, 4, 5, 6, 7, 8, 9

)

select *
from final
