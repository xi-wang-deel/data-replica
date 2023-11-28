-- fact_gp_employments_activity.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'payroll',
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
        first_cycle_start_date_no_offcycle,
        last_payroll_end_date_no_offcycle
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

gp_payroll_event as (
    select
        employment_id,
        payroll_event_id,
        payroll_cycle_reference,
        cycle_start_date,
        cycle_end_date
    from {{ ref('int_deel_employment_payroll_events_joined') }}
    where
        gp_contract_id is not null
        and payroll_event_type not in ('OFFCYCLE', 'HISTORICAL') -- need to remove to not duplicate rows after join in final cte
),

final as (
    select
        -- IDs
        {{ dbt_utils.generate_surrogate_key(['dim_date.date', 'gp_employments.contract_oid']) }} as _surrogate_key,
        gp_employments.employment_id,
        gp_employments.contract_oid,
        gp_payroll_event.payroll_event_id,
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
            on
                dim_date.date >= gp_employments.first_cycle_start_date_no_offcycle
                and dim_date.date <= gp_employments.last_payroll_end_date_no_offcycle
        left join gp_contracts
            on gp_employments.contract_oid = gp_contracts.contract_oid
        left join gp_payroll_event
            on gp_employments.employment_id = gp_payroll_event.employment_id
            -- iff condition to identify BI-WEEKLY payroll and avoid rows duplication. For BW payroll the cycle_end_date for the 1st half is equal the cycle_start_date of 2nd half
            and iff(
                left(gp_payroll_event.payroll_cycle_reference, 2) != 'BW',
                dim_date.date between gp_payroll_event.cycle_start_date and gp_payroll_event.cycle_end_date,
                dim_date.date between gp_payroll_event.cycle_start_date and dateadd(day, -1, gp_payroll_event.cycle_end_date)
            )
)

select *
from final
