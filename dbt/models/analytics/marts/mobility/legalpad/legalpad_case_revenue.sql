-- legalpad_case_revenue.sql

{{
  config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'mobility',
    unique_key = 'case_rev_surrogate_key',
    tags = ['legalpad']
  )
}}

with case_revenue as (
    select
        case_rev_surrogate_key,
        sf_case_id,
        case_type,
        product_name,
        case_owner_id,
        case_owner,
        job_title,
        case_subject,
        case_status,
        case_stage,
        case_substage,
        case_create_date,
        contribution_date,
        service_price_contribution
    from {{ ref("int_salesforce_legalpad_revenue_per_case") }}
)

select *
from case_revenue
