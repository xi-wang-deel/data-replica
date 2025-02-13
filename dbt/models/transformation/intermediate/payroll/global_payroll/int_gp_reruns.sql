-- int_gp_reruns.sql

{{
  config(
    materialized = 'table',
    unique_key = 'unique_key',
    schema = 'payroll',
    tags = ['daily']
  )
}}

with flattened_fields as (
    select
        ii.payroll_event_id,
        ii.invoice_id as invoice_oid,
        flattened.value:reason::string as cycle_change_reason,
        flattened.value:shouldCharge::boolean as is_change_charged,
        flattened.value:version::string as payroll_event_version
    from {{ ref('stg_deel_public__gp_invoice_inputs') }} as ii,
        lateral flatten(input => ii.payroll_change_reasons) as flattened
    where ii.payroll_change_reasons[0] is not null --getting payroll cycles with change reasons
),

rerun_pricing_fee as (
    select distinct
        legal_entity_id,
        global_rerun_fee_flat
    from {{ ref('int_gp_pricing') }}
),

final as (
    select
        -- IDs
        {{ dbt_utils.generate_surrogate_key(['ff.payroll_event_id', 'ff.payroll_event_version']) }} as unique_key,
        ff.payroll_event_id,
        pc.payroll_legal_entity_id,
        ff.invoice_oid,

        -- Strings
        ff.cycle_change_reason,
        ff.payroll_event_version,

        -- Numerics
        p.global_rerun_fee_flat,

        -- Booleans
        ff.is_change_charged

        -- Dates

        -- Timestamps
    from flattened_fields as ff
        left join {{ ref('int_payroll_events') }} as pc
            on ff.payroll_event_id = pc.payroll_event_id
        left join rerun_pricing_fee as p
            on pc.payroll_legal_entity_id = p.legal_entity_id
)

select *
from final
