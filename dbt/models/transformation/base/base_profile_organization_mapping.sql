{{ config(
    materialized = "table",
    schema = "base",
    tags = ["hourly", "snapshot"]
) }}

with base as (
    select distinct
        profile_id,
        organization_id,
        profile_type
    from
        {{ ref('base_profile_organization_contract_mapping') }}
),

invoice_input as ( -- use this CTE to define logic for invoices to be included in first/last metrics
    select
        organization_id,
        client_profile_id as profile_id,
        invoice_id,
        paid_at
    from {{ ref('base_invoices') }}
    where
        status = 'paid'
        and paid_at is not null
),

first_invoice as ( -- use this CTE to grab FIRST invoice and timestamp for client-org mapped
    select
        organization_id, -- not all invoices have team - we transform org id in base_invoices
        profile_id,
        min(invoice_id) as first_invoice_id
    from invoice_input
    group by 1, 2
),

last_invoice as ( -- use this CTE to grab LAST invoice and timestamp for client-org mapped
    select
        organization_id, -- not all invoices have team - we transform org id in base_invoices
        profile_id,
        max(invoice_id) as last_invoice_id
    from invoice_input
    group by 1, 2
)

select
    b.profile_id,
    b.organization_id,
    b.profile_type,
    fi.first_invoice_id,
    if.paid_at as first_paid_invoice,
    li.last_invoice_id,
    il.paid_at as last_paid_invoice
from
    base b
    left join first_invoice fi
        on b.profile_id = fi.profile_id
        and b.organization_id = fi.organization_id
    left join last_invoice li
        on b.profile_id = li.profile_id
        and b.organization_id = li.organization_id
    left join invoice_input if -- join for timestamp value from base input
        on if.invoice_id = fi.first_invoice_id
    left join invoice_input il -- join for timestamp value from base input
        on il.invoice_id = li.last_invoice_id
