-- fact_retention_worker_monthly.sql

{{
  config(
    materialized = 'view',
    schema = 'customer_success',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    tags = ['daily']
  )
}}

with worker_retention as (
    select *
    from {{ ref('int_retention_worker_monthly') }}
),

final as (
    select
        -- IDs
        unique_key,
        organization_id,
        hris_profile_id,

        -- Dates
        reporting_month,

        -- Strings
        saas_revenue_activity_type,
        product_activity_type,
        primary_product_code,
        prev_primary_product_code_1mth,

        -- Booleans
        is_churning_end_of_month,
        is_churned_end_of_month,
        is_active_start_of_month,
        is_active_end_of_month,

        -- Numerics
        -- Product Activity Type
        workers_active_start_of_month,
        workers_expected_mom,
        workers_retained_mom,
        workers_new_business_mom,
        workers_flat_mom,
        workers_upgrade_mom,
        workers_downgrade_mom,
        workers_at_risk_mom,
        workers_return_mom,
        workers_churn_mom,
        workers_win_back_mom,

        -- MRR
        mrr_expected_mom,
        mrr_retained_mom,
        mrr_new_mom,
        mrr_expanded_mom,
        mrr_contracted_mom,
        mrr_at_risk_mom,
        mrr_returned_mom,
        mrr_won_back_mom,
        mrr_churned_mom,

        -- Various
        revenue_usd,
        saas_revenue_usd,
        num_of_contracts
    from worker_retention
)

select *
from final
