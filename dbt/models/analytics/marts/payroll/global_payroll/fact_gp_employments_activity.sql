-- fact_gp_employments_activity.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    unique_key = 'unique_key',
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
        payroll.employment_id,
        payroll.contract_oid,
        payroll.payroll_legal_entity_id,
        payroll.gp_contract_id,
        payroll.payroll_event_id,
        payroll.cycle_start_date,
        payroll.cycle_end_date,
        payroll.payroll_event_type,
        payroll.payroll_event_type = 'PARALLEL' as is_parallel_payroll,
        contracts.organization_id,
        contracts.worker_profile_id as contractor_profile_id,
        contracts.effective_date
    from {{ ref('int_deel_employment_payroll_events_joined') }} as payroll
        inner join {{ ref('int_contracts') }} as contracts
            on payroll.contract_oid = contracts.contract_oid
    where
        payroll.gp_contract_id is not null
        and contracts.contract_type = 'global_payroll'
        and payroll.payroll_event_type not in ('HISTORICAL')
),

final as (
    select
        -- IDs
        {{ dbt_utils.generate_surrogate_key(['dim_date.date', 'gp_employments.contract_oid']) }} as unique_key,
        gp_employments.contract_oid,
        gp_employments.gp_contract_id,
        gp_employments.employment_id,
        gp_employments.payroll_legal_entity_id,
        gp_employments.payroll_event_id,
        gp_employments.payroll_event_type,
        gp_employments.organization_id,
        gp_employments.contractor_profile_id,

        -- Booleans
        gp_employments.is_parallel_payroll,

        -- Dates
        dim_date.date as activity_date,

        -- Timestamps
        gp_employments.effective_date as start_effective_date

    from dim_date
        inner join gp_employments
            on dim_date.date between gp_employments.cycle_start_date and gp_employments.cycle_end_date

    --in Feb/23 there are cases of BW cycles with end date = start date of the previous payroll cycle
    qualify row_number() over (partition by gp_employments.contract_oid, dim_date.date order by gp_employments.payroll_event_type desc) = 1

)

select *
from final
