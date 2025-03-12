-- fact_gp_employments_activity.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    unique_key = 'unique_key',
    schema = 'payroll',
    tags = ['daily']
) }}

with int_contract_activity_daily as (
    select
        cad.date as activity_date,
        cad.contract_oid,
        cad.contract_id as gp_contract_id,
        c.worker_profile_id as contractor_profile_id,
        c.effective_date as start_effective_date
    from {{ ref('int_contract_activity_daily') }} as cad
        inner join {{ ref('int_contracts') }} as c
            on cad.contract_id = c.contract_id
    where
        cad.contract_type_main = 'gp'
        and cad.is_active_on_date
),

final as (
    select
        -- IDs
        {{ dbt_utils.generate_surrogate_key(['cad.activity_date', 'cad.contract_oid', 'pej.payroll_event_id']) }} as unique_key,
        cad.contract_oid,
        cad.gp_contract_id,
        ee.employment_id,
        cad.contractor_profile_id,
        pej.payroll_legal_entity_id,
        pej.payroll_event_id,
        pej.payroll_event_type,
        pe.payroll_organization_id,

        -- Booleans
        pej.payroll_event_type = 'PARALLEL' as is_parallel_payroll,

        -- Dates
        cad.activity_date,

        -- Timestamps
        cad.start_effective_date

    from int_contract_activity_daily as cad
        left join {{ ref('int_deel_employment_payroll_events_joined') }} as pej
            on
                cad.contract_oid = pej.contract_oid
                and cad.activity_date between pej.cycle_start_date and pej.cycle_end_date
        left join {{ ref('int_payroll_events') }} as pe
            on pej.payroll_event_id = pe.payroll_event_id
        left join {{ ref('int_deel_employment_enriched') }} as ee
            on cad.contract_oid = ee.contract_oid
)

select *
from final
