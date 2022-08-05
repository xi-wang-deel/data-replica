{{ config(
    materialized = "view",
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

last_inv as (
    select
        organization_id,
        client_profile_id as profile_id,
        invoice_id as last_invoice_id,
        paid_at as last_paid_invoice
    from {{ ref('base_invoices') }}
    where
        status = 'paid'
        and paid_at is not null
    qualify row_number() over (partition by client_profile_id,organization_id order by paid_at desc nulls last) = 1
)

select
    b.profile_id,
    b.organization_id,
    i.last_invoice_id,
    i.last_paid_invoice,
    b.profile_type
from
    base b
    left join last_inv i
        on b.profile_id = i.profile_id
        and b.organization_id = i.organization_id
