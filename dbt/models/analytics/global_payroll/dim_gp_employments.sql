{{ config(
    materialized = "table",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "product",
    tags = ["hourly", "product"]
) }}

with gp_employments as (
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
        gp_employments.client_team_id,
        gp_contracts.organization_id,

        -- Strings
        gp_contracts.status as contract_status,
        /* custom logic in upstream model to reflect gp contract status in reality based on payroll events
           to be replaced by original contract status in contracts table after product fixes the gap */
        gp_employments.actual_contract_status,
        gp_contracts.name as name,
        gp_employments.employee_number,

        -- Booleans
        gp_employments.is_payroll_entity_setting_active,
        gp_employments.is_migrated_from_previous_payroll_provider,

        -- Dates
        gp_contracts.created_at as contract_created_at,
        gp_employments.starter_cycle_start_date,
        gp_employments.leaver_cycle_start_date,
        gp_employments.first_cycle_generated_start_date,
        gp_employments.last_cycle_generated_start_date

    from gp_employments
    left join gp_contracts
        on gp_employments.contract_oid = gp_contracts.contract_oid
)

select *
from final
