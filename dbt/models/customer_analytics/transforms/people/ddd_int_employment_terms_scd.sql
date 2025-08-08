-- ddd_int_employment_terms_scd.sql

{{
 config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_CUSTOMER_ANALYTICS_REPORTING_DB'),
    schema = 'int_ddd_people',
    tags = ['ddd', 'ddd_source'],
    enabled = False
 )
}}

with employment_term_base as (
    select
        contract_id,
        contract_oid,
        organization_id,
        job_title,
        job_title_clean,
        job_title_clean_grouped,
        seniority_level_clean,
        is_seniority_level_reliable,
        is_seniority_level_extracted,
        is_job_title_extracted,
        is_active_employment_term,
        is_hourly_compensation,
        compensation_currency,
        compensation_scale,
        compensation_rate,
        compensation_rate_usd,
        annualized_compensation_estimated,
        annualized_compensation_estimated_usd,
        annualized_earnings,
        annualized_earnings_usd,
        min(employment_term_effective_date) as effective_from
    from {{ ref('int_employment_terms') }}
    where employment_term_effective_date <= current_date
    group by all
    qualify row_number() over (partition by contract_id, effective_from order by is_active_employment_term desc) = 1
),

active_effective_from as (
    select
        contract_id,
        max(effective_from) as max_effective_from
    from employment_term_base
    where is_active_employment_term = true
    group by all
),

final as (
    select
        {{ dbt_utils.generate_surrogate_key(['base.contract_id', 'base.effective_from']) }} as unique_key,
        base.contract_id,
        base.contract_oid,
        base.organization_id,
        base.job_title,
        base.job_title_clean,
        base.job_title_clean_grouped,
        base.seniority_level_clean,
        base.is_seniority_level_reliable,
        base.is_job_title_extracted,
        base.is_seniority_level_extracted,
        base.is_active_employment_term,
        base.is_hourly_compensation,
        base.compensation_currency,
        base.compensation_scale,
        base.compensation_rate,
        base.compensation_rate_usd,
        base.annualized_compensation_estimated,
        base.annualized_compensation_estimated_usd,
        base.effective_from,
        base.annualized_earnings,
        base.annualized_earnings_usd,
        case
            when base.is_active_employment_term then current_date
            else
                coalesce(lag(base.effective_from) over (partition by base.contract_id order by base.effective_from desc), current_date)
                - interval '1 day'
        end as effective_to
    from employment_term_base as base
        left join active_effective_from as aef
            on base.contract_id = aef.contract_id
    where base.effective_from <= aef.max_effective_from
)

select *
from final
