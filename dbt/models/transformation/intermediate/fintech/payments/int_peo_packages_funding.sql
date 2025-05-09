-- int_peo_packages_funding

{{
  config(
    materialized = 'table',
    unique_key = 'payout_package_id',
    schema = 'fintech',
    tags = ['daily']
  )
}}

with payroll_amounts as (
    select
        payout_package_id,
        currency as payroll_currency,
        sum(amount) as payroll_amount_wo_liabilities
    from {{ ref('int_payment_requests') }}
    group by all
),

final as (
    select
        -- IDs
        pp.client_ref as payment_package_oid,
        pp.payment_package_id,
        ci.invoice_id,
        o.organization_id,
        le.legal_entity_id,

        -- Strings
        o.name as company_name,
        le.legal_entity_name,
        pp.name as payment_package_name,
        pp.status as payment_package_status,
        o.csm,
        petpp.payout_type,
        pa.payroll_currency,
        iff(ci.processed_at is not null, 'APPROVED', null) as payment_status,
        ci.admin_dash_link as invoice_admin_dash_link,
        ci.status as invoice_status,
        ci.payment_method_type,
        ci.payment_method,
        ci.currency as invoice_currency,

        -- Numerics
        pa.payroll_amount_wo_liabilities,
        ci.amount as invoice_amount,
        -- Booleans
        pp.status in ('NEW')
        and w.whitelisted_by_user_id is null
        and pf.payroll_funding_id is not null
        and ci.invoice_id is not null as is_blocked_by_credit_control,

        -- Dates

        pp.created_at::date as payment_package_created_date,
        petpp.due_date::date as payment_package_due_date,
        pp.payroll_cycle_start,
        pp.payroll_cycle_end,
        ci.due_date::date as invoice_due_date,
        ci.paid_at as invoice_paid_at,
        ci.money_received_at as invoice_money_received_at,

        -- Timestamps

        -- Semi-structured data
        o.credit_control_tags_list

    from {{ ref('stg_deel_payments__payment_packages') }} as pp
        inner join {{ ref('stg_deel_employment__payroll_events_to_payment_packages') }} as petpp
            on pp.client_ref = petpp.payment_package_client_ref
        left join {{ ref('stg_deel_public__payroll_funding') }} as pf
            on petpp.payroll_event_id = pf.payroll_event_external_id
        left join {{ ref('int_child_invoices') }} as ci
            on pf.funding_invoice_id = ci.invoice_id
        left join {{ ref('stg_deel_credit_control__payout_package_whitelist_records') }} as w
            on pp.client_ref = w.payout_package_reference
        left join {{ ref('int_legal_entity') }} as le
            on pp.legal_entity_id = le.legal_entity_id
        left join {{ ref('base_organization') }} as o
            on le.organization_id = o.organization_id
        left join payroll_amounts as pa
            on pp.payment_package_id = pa.payout_package_id
    where
        pp.status in ('NEW', 'SUCCEEDED', 'PENDING', 'PENDING_CFM_APPROVAL')
)

select *
from final
