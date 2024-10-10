{% snapshot fact_contracts_activity_snapshot %} -- noqa

{{ config(
    tags = ['daily', 'deel_snapshot', 'snapshot'],
    target_schema = 'deel_public',
    unique_key = 'unique_key',
    strategy = 'check',
    check_cols = 'all',
  )
}}

-- note this will only be run for 1-2 days for an investigation
select
    unique_key,
    date,
    contract_id,
    contract_type_main,
    job_title,
    job_title_clean,
    job_title_clean_grouped,
    seniority_level_clean,
    is_job_title_extracted,
    is_seniority_level_reliable,
    is_seniority_level_extracted,
    is_hourly_compensation,
    compensation_currency,
    compensation_scale,
    compensation_rate,
    compensation_rate_usd,
    annualized_compensation_estimated,
    annualized_compensation_estimated_usd,
    annualized_earnings,
    annualized_earnings_usd,
    annualized_earnings_usd_365d_ago

from {{ ref('fact_contracts_activity') }}
where
    date in ('2023-01-01', '2023-04-01', '2023-07-01', '2023-10-01', '2024-10-08', '2024-10-09', '2024-10-10')
    or date >= current_date
{% endsnapshot %}
