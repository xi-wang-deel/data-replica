-- int_on_demand_payroll

{{
  config(
    materialized = 'table',
    unique_key = 'on_demand_payroll_id',
    schema = 'payroll',
    tags = ['hourly']
  )
}}

with eor as (
    select
        eor_id,
        --new On-demand payroll SLAs
        odp_payroll_processing_sla,
        odp_payment_processing_sla,
        odp_payment_settlement_sla,
        iff(
            (odp_payroll_processing_sla + odp_payment_processing_sla + odp_payment_settlement_sla) = 0,
            1,
            (odp_payroll_processing_sla + odp_payment_processing_sla + odp_payment_settlement_sla)
        ) as odp_total_buffer
    from {{ ref('stg_deel_public_eor__eors') }}
),

payout_request as (
    select
        payroll_event_id,
        contract_oid,
        max(payout_request_deleted_at) as last_payout_request_deleted_at
    from {{ ref('int_payout_requests_enriched') }}
    group by payroll_event_id, contract_oid
),

adjustments as (
    select distinct
        adj.on_demand_payroll_id,
        pea.payroll_event_id
    from {{ ref('int_adjustments') }} as adj
        inner join {{ ref('stg_deel_adjustments__payroll_event_adjustments') }} as pea
            on adj.adjustments_id = pea.adjustment_id
        inner join {{ ref('int_payroll_events') }} as pe
            on pea.payroll_event_id = pe.payroll_event_id
    /*  few cases where the adjustment have two payroll cycles. The qualify is to get the one created more recent
        It is a temporary solution while don't use adjustments.payroll_event_on_demand_payrolls data source to get the payroll event ID
    */
    qualify row_number() over (partition by adj.on_demand_payroll_id order by pe.payroll_event_created_at desc) = 1
),

final as (
    select
        -- IDs
        odp.on_demand_payroll_id,
        odp.contract_oid,
        eorc.eor_contract_id,
        odp.invoice_id,
        adj.payroll_event_id, --TODO: change ref to use adjustments.payroll_event_on_demand_payrolls when ingested in snowflake
        odp.submitted_by_profile_id,

        -- Strings
        odp.status,
        eorc.employment_country,
        odp.initiated_by,

        -- Numerics
        eor.odp_payroll_processing_sla,
        eor.odp_payment_processing_sla,
        eor.odp_payment_settlement_sla,
        eor.odp_total_buffer,

        -- Booleans
        odp.is_active,

        -- Dates

        -- Timestamps
        odp.estimated_payday_at,
        odp.deel_reviewed_at,
        odp.submitted_at,
        odp.created_at,
        odp.updated_at,
        payout_request.last_payout_request_deleted_at

    from {{ ref('stg_deel_adjustments__on_demand_payroll') }} as odp
        left join {{ ref('int_eor_contracts') }} as eorc
            on odp.contract_oid = eorc.contract_oid
        left join adjustments as adj --TODO: change ref to use adjustments.payroll_event_on_demand_payrolls when ingested in snowflake
            on odp.on_demand_payroll_id = adj.on_demand_payroll_id
        left join eor
            on eorc.eor_id = eor.eor_id
        left join payout_request
            on
                adj.payroll_event_id = payout_request.payroll_event_id
                and odp.contract_oid = payout_request.contract_oid
)

select *
from final
