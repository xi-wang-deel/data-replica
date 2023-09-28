-- fact_gp_employments_activity.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'global_payroll',
    tags = ['hourly']
) }}

with dim_date as (
    select distinct date as date
    from {{ ref('dim_date') }}
    where date <= current_date()
),

gp_employments as (
    select
        employment_id,
        contract_oid,
        payroll_legal_entity_id,
        gp_contract_id,
        payroll_start_date_no_offcycle,
        payroll_end_date_no_offcycle
    from {{ ref('int_deel_employment_enriched') }}
    where gp_contract_id is not null
),

gp_contracts as (
    select
        contract_oid,
        organization_id,
        contractor_profile_id,
        effective_date
    from {{ ref('fact_contracts') }}
    where contract_type = 'global_payroll'
),

final as (
    select
        -- IDs
        {{ dbt_utils.surrogate_key(['dim_date.date', 'gp_employments.contract_oid']) }} as _surrogate_key,
        gp_employments.employment_id,
        gp_employments.contract_oid,
        gp_employments.payroll_legal_entity_id,
        gp_employments.gp_contract_id,
        gp_contracts.organization_id,
        gp_contracts.contractor_profile_id,

        -- Strings
        -- Numerics
        -- Booleans
        -- Dates
        dim_date.date as activity_date,

        -- Timestamps
        gp_contracts.effective_date as start_effective_date

    from dim_date
    inner join gp_employments
        on dim_date.date >= gp_employments.payroll_start_date_no_offcycle
            and dim_date.date <= gp_employments.payroll_end_date_no_offcycle
    left join gp_contracts
        on gp_employments.contract_oid = gp_contracts.contract_oid
)

select *
from final
