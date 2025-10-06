-- int_eor_one_off_payments.sql

{{
  config(
    materialized = 'table',
    unique_key = 'one_off_payment_id',
    schema = 'payroll',
    tags = ['hourly'],
    enabled = False
  )
}}

with one_off_payments as (
    select
        one_off_payment_id,
        eor_contract_id,
        invoice_id,
        payroll_event_id,
        submitted_by_profile_id,
        status,
        is_active,
        one_off_payment_initiated_by,
        estimated_payday,
        deel_reviewed_at,
        submitted_at,
        created_at,
        updated_at
    from {{ ref('stg_deel_eor_experience__one_off_payments') }}
),

adjustment_request as (
    select distinct
        one_off_payment_id,
        payroll_event_id
    from {{ ref('stg_deel_eor_experience__eor_adjustment_requests') }}
    where
        one_off_payment_id is not null
        and payroll_event_id is not null
),

eor_contracts as (
    select
        eor_contract_id,
        contract_id,
        eor_id,
        employment_country
    from {{ ref('stg_deel_public__eor_contracts') }}
),

-- TODO: update snapshot and add staging (snapshot is missing new columns)
eor as (
    select
        eor_id,
        one_off_payment_buffer,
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

contract as (
    select
        contract_oid,
        contract_id
    from {{ ref('stg_deel_public__contract') }}
),

payout_request as (
    select
        payroll_event_id,
        contract_oid,
        max(deleted_at) as last_payout_request_deleted_at
    from {{ ref('stg_deel_employment__payout_requests') }}
    group by payroll_event_id, contract_oid
),

final as (
    select distinct
        -- IDs
        one_off_payments.one_off_payment_id,
        one_off_payments.eor_contract_id,
        one_off_payments.invoice_id,
        one_off_payments.payroll_event_id,
        one_off_payments.submitted_by_profile_id,
        contract.contract_oid,

        -- Strings
        one_off_payments.status,
        eor_contracts.employment_country,
        one_off_payments.one_off_payment_initiated_by,

        -- Numerics
        eor.one_off_payment_buffer * 24 as total_sla_hours,
        eor.one_off_payment_buffer * 12 as half_sla_hours,
        eor.odp_payroll_processing_sla,
        eor.odp_payment_processing_sla,
        eor.odp_payment_settlement_sla,
        eor.odp_total_buffer,

        -- Booleans
        one_off_payments.is_active,

        -- Dates
        one_off_payments.estimated_payday,

        -- Timestamps
        one_off_payments.deel_reviewed_at,
        one_off_payments.submitted_at,
        one_off_payments.created_at,
        one_off_payments.updated_at,
        payout_request.last_payout_request_deleted_at
    from one_off_payments
        left join adjustment_request
            on one_off_payments.one_off_payment_id = adjustment_request.one_off_payment_id
        -- TODO: add one_off_payment_buffer and contract_oid to base_eor_contracts and use just one join
        left join eor_contracts
            on one_off_payments.eor_contract_id = eor_contracts.eor_contract_id
        left join eor
            on eor_contracts.eor_id = eor.eor_id
        left join contract
            on eor_contracts.contract_id = contract.contract_id
        left join payout_request
            on
                one_off_payments.payroll_event_id = payout_request.payroll_event_id
                and contract.contract_oid = payout_request.contract_oid
    where one_off_payments.one_off_payment_id != '103'
)

select *
from final
