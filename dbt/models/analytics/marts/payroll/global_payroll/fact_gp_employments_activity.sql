-- fact_gp_employments_activity.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'payroll',
    tags = ['hourly']
) }}

-- CTEs referencing upstream nodes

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
        last_payroll_end_date_no_offcycle,
        entity_first_cycle_start_date,
        entity_last_cycle_end_date
    from {{ ref('int_deel_employment_enriched') }}
    where experience_type = 'GP'
),

gp_contracts as (
    select
        contract_oid,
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
        cycle_end_date,
        payroll_legal_entity_id,
        payroll_event_type = 'PARALLEL' as is_parallel_payroll
    from {{ ref('int_deel_employment_payroll_events_joined') }}
    where
        gp_contract_id is not null
        and payroll_event_type not in ('OFFCYCLE', 'HISTORICAL')
),

entities_wo_contract as (
        select
        events.payroll_event_id,
        settings.payroll_legal_entity_id,
        events.cycle_start_date,
        events.cycle_end_date,
        events.payroll_event_type = 'PARALLEL' as is_parallel_payroll
    from {{ ref('stg_deel_employment__payroll_events') }} events
        inner join {{ ref('stg_deel_employment__payroll_settings') }} settings
            on events.payroll_settings_id = settings.payroll_settings_id
    where settings.experience_type = 'GP'
),

-- CTEs selecting entities and contracts to be joined in final cte

prep_active_contracts as (
    select
        employment_id,
        contract_oid,
        gp_contract_id,
        payroll_legal_entity_id,
        first_cycle_start_date_no_offcycle,
        last_payroll_end_date_no_offcycle
    from gp_employments
    where first_cycle_start_date_no_offcycle is not null
),

prep_active_entities as (
    select
        payroll_legal_entity_id,
        entity_first_cycle_start_date,
        entity_last_cycle_end_date
    from gp_employments
    {{ dbt_utils.group_by(n=3) }}
    having count_if(first_cycle_start_date_no_offcycle is null) = count(1)
),

-- CTEs to count active contracts and entities

gp_active_contracts as (
    select
        -- IDs
        {{ dbt_utils.generate_surrogate_key(['dim_date.date', 'prep_active_contracts.contract_oid']) }} as _surrogate_key,
        prep_active_contracts.employment_id,
        prep_active_contracts.contract_oid,
        gp_payroll_event.payroll_event_id,
        gp_payroll_event.is_parallel_payroll,
        prep_active_contracts.payroll_legal_entity_id,
        prep_active_contracts.gp_contract_id,
        gp_contracts.contractor_profile_id,

        -- Strings
        -- Numerics
        -- Booleans
        -- Dates
        dim_date.date as activity_date,

        -- Timestamps
        gp_contracts.effective_date as start_effective_date

    from dim_date
        left join prep_active_contracts
            on
                dim_date.date >= prep_active_contracts.first_cycle_start_date_no_offcycle
                and dim_date.date <= prep_active_contracts.last_payroll_end_date_no_offcycle
        left join gp_contracts
            on prep_active_contracts.contract_oid = gp_contracts.contract_oid
        left join gp_payroll_event
            on prep_active_contracts.employment_id = gp_payroll_event.employment_id
            and dim_date.date between gp_payroll_event.cycle_start_date and gp_payroll_event.cycle_end_date
),

gp_active_entities as (
    select
        -- IDs
        {{ dbt_utils.generate_surrogate_key(['dim_date.date', 'prep_active_entities.payroll_legal_entity_id']) }} as _surrogate_key,
        null as employment_id,
        null as contract_oid,
        entities_wo_contract.payroll_event_id,
        entities_wo_contract.is_parallel_payroll,
        prep_active_entities.payroll_legal_entity_id,
        null as gp_contract_id,
        null as contractor_profile_id,

        -- Strings
        -- Numerics
        -- Booleans
        -- Dates
        dim_date.date as activity_date,

        -- Timestamps
        null as start_effective_date

    from dim_date
        left join prep_active_entities
            on
                dim_date.date >= prep_active_entities.entity_first_cycle_start_date
                and dim_date.date <= prep_active_entities.entity_last_cycle_end_date
        left join entities_wo_contract
            on prep_active_entities.payroll_legal_entity_id = entities_wo_contract.payroll_legal_entity_id
            and dim_date.date between entities_wo_contract.cycle_start_date and entities_wo_contract.cycle_end_date
),

-- Union of all active contracts with all active entities

final as (
    select *
    from gp_active_contracts
    union all
    select *
    from gp_active_entities
)

select *
from final