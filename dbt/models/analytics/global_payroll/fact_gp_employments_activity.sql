{{ config(
    materialized = 'table"',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'product',
    tags = ['hourly', 'product']
) }}

with dim_month as (
    select distinct date_trunc('month', date) as month
    from {{ ref('dim_date') }}
    where date <= current_date()
),

gp_employments as (
    select *
    from {{ ref('int_gp_employments_enriched') }}
),

gp_contracts as (
    select *
    from {{ ref('fact_contracts') }}
    where contract_type = 'global_payroll'
),

final as (
    select
        -- IDs
        gp_employments.employment_id,
        gp_employments.contract_oid,
        gp_employments.payroll_legal_entity_id,
        gp_employments.gp_contract_id,
        gp_contracts.organization_id,

        -- Strings
        -- Numerics
        -- Booleans
        -- Dates
        dim_month.month as activity_month

    from dim_month
    inner join gp_employments
        on dim_month.month >= gp_employments.activity_start_month
            and dim_month.month <= gp_employments.activity_end_month
    left join gp_contracts
        on gp_employments.contract_oid = gp_contracts.contract_oid
)

select *
from final
