-- fact_gp_employments_activity.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    unique_key = '_surrogate_key',
    schema = 'payroll',
    tags = ['hourly']
) }}

with gp_employments as (
    select
        employment.employment_id,
        employment.contract_oid,
        employment.payroll_legal_entity_id,
        employment.gp_contract_id,
        employment.first_cycle_start_date_no_offcycle,
        employment.last_payroll_end_date_no_offcycle,
        contracts.organization_id,
        contracts.contractor_profile_id,
        contracts.effective_date
    from {{ ref('int_deel_employment_enriched') }} as employment
        inner join {{ ref('int_contracts') }} as contracts
            on employment.contract_oid = contracts.contract_oid
    where
        employment.gp_contract_id is not null
        and contracts.contract_type = 'global_payroll'
),

dim_date as (
    select distinct date as date
    from {{ ref('dim_date') }}
    where date <= current_date()
),

contract_with_cycle as (
    select
        employment_id,
        contract_oid,
        payroll_legal_entity_id,
        gp_contract_id,
        first_cycle_start_date_no_offcycle,
        last_payroll_end_date_no_offcycle,
        organization_id,
        contractor_profile_id,
        effective_date
    from gp_employments
    where first_cycle_start_date_no_offcycle is not null
),

parallel_entity_no_contract as (
    select
        gp_employments.payroll_legal_entity_id,
        gp_employments.organization_id,
        events.payroll_event_id,
        events.payroll_event_type = 'PARALLEL' as is_parallel_payroll,
        min(events.cycle_start_date) as payroll_cycle_start_date,
        max(events.cycle_end_date) as payroll_cycle_end_date
    from gp_employments
        left join {{ ref('stg_deel_employment__payroll_settings') }} as settings
            on gp_employments.payroll_legal_entity_id = settings.payroll_legal_entity_id
        left join {{ ref('stg_deel_employment__payroll_events') }} as events
            on settings.payroll_settings_id = events.payroll_settings_id
    group by 1, 2, 3, 4
    -- filtering only gp entity with no contracts or with all contracts without first cycle date
    having count_if(gp_employments.first_cycle_start_date_no_offcycle is null) = count(*)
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
        and payroll_event_type not in ('OFFCYCLE', 'HISTORICAL') -- need to remove to not duplicate rows after join in final cte
        and experience_type = 'GP'
),

gp_active_contracts as (
    select
        -- IDs
        {{ dbt_utils.generate_surrogate_key(['dim_date.date', 'contract_with_cycle.contract_oid']) }} as _surrogate_key,
        contract_with_cycle.employment_id,
        contract_with_cycle.contract_oid,
        gp_payroll_event.payroll_event_id,
        contract_with_cycle.payroll_legal_entity_id,
        contract_with_cycle.organization_id,
        contract_with_cycle.gp_contract_id,
        contract_with_cycle.contractor_profile_id,

        -- Strings
        -- Numerics
        -- Booleans
        gp_payroll_event.is_parallel_payroll,
        -- Dates
        dim_date.date as activity_date,

        -- Timestamps
        contract_with_cycle.effective_date as start_effective_date

    from dim_date
        inner join contract_with_cycle
            on
                dim_date.date >= contract_with_cycle.first_cycle_start_date_no_offcycle
                and dim_date.date <= contract_with_cycle.last_payroll_end_date_no_offcycle
        left join gp_payroll_event
            on
                contract_with_cycle.employment_id = gp_payroll_event.employment_id
                and dim_date.date between gp_payroll_event.cycle_start_date and gp_payroll_event.cycle_end_date
),

parallel_entities as (
    select
            -- IDs
        {{ dbt_utils.generate_surrogate_key(['dim_date.date',
                                             'parallel_entity_no_contract.payroll_legal_entity_id',
                                             'parallel_entity_no_contract.payroll_event_id']) }}
            as _surrogate_key,
        null as employment_id,
        null as contract_oid,
        parallel_entity_no_contract.payroll_event_id,
        parallel_entity_no_contract.payroll_legal_entity_id,
        parallel_entity_no_contract.organization_id,
        null as gp_contract_id,
        null as contractor_profile_id,

        -- Strings
        -- Numerics
        -- Booleans
        parallel_entity_no_contract.is_parallel_payroll,

        -- Dates
        dim_date.date as activity_date,

        -- Timestamps
        null as start_effective_date

    from dim_date
        inner join parallel_entity_no_contract
            on
                dim_date.date >= parallel_entity_no_contract.payroll_cycle_start_date
                and dim_date.date <= parallel_entity_no_contract.payroll_cycle_end_date
),

-- Union of all active contracts with all active entities

union_all as (
    select *
    from gp_active_contracts
    union all
    select *
    from parallel_entities
),

/* For 525 contracts, the date 2023-02-19 is the cycle end date for one payroll cycle event
    and the start date of the next payroll cycle event which should not occur
    The next treatment is to remove the duplication that results from this behavior
 */
final as (
    select
        *,
        row_number() over (partition by _surrogate_key order by 1) as rn
    from union_all
)

select * exclude rn
from final
where
    not
    (
        rn = 2
        and activity_date = '2023-02-19'
    )
