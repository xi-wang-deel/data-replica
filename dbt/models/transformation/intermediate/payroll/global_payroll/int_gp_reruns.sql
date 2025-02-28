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

parsing_reasons as (
    select
        payroll_event_id,
        invoice_oid,
        is_change_charged,
        payroll_event_version,
        -- keeping original reason for auditing purpose
        cycle_change_reason as cycle_change_reason_original,
        case
            when cycle_change_reason ilike '%-%' then left(cycle_change_reason, charindex('-', cycle_change_reason) - 2)
            else cycle_change_reason
        end as cycle_change_reason,
        split_part(substring(cycle_change_reason, len(cycle_change_reason) - charindex('(', reverse(cycle_change_reason)) + 2, 10000), ')', +1)
            as change_reason_detail
    from flattened_fields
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
        ff.cycle_change_reason_original,
        ff.cycle_change_reason,
        case
            when ff.change_reason_detail = '' then null
            else ff.change_reason_detail
        end as change_reason_detail,
        ff.payroll_event_version,

        -- Numerics
        p.global_rerun_fee_flat,

        -- Booleans
        ff.is_change_charged

        -- Dates

        -- Timestamps
    from parsing_reasons as ff
        left join {{ ref('int_payroll_events') }} as pc
            on ff.payroll_event_id = pc.payroll_event_id
        left join rerun_pricing_fee as p
            on pc.payroll_legal_entity_id = p.legal_entity_id
)

select *
from final
