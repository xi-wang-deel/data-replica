-- rev_contractual_rev

{{ config(
    materialized = 'table',
    schema = 'revenue',
    tags = ['hourly', 'revenue']
) }}

-- 7 -215
-- 11 -214

with final as (
    select
       {{ dbt_utils.generate_surrogate_key(['inv.transaction_id', 'inv.invoice_id']) }} as unique_key,
        inv.transaction_id,
        inv.created_at,
        inv.profile_id,
        inv.team_id,
        inv.organization_id,
        inv.invoice_id,
        inv.invoice_oid,
        inv.issued_at,
        inv.paid_at,
        inv.currency,
        inv.status,
        abs(inv.amount)::integer as amount_usd,
        case inv.contract_id
            when -215 then 'dpa_agreement'
            when -214 then 'equipment'
        end as revenue_stream_type
    from
       {{ ref('stg_deel_public__invoice') }} inv
    where
        ((inv.status = 'processing' and inv.paid_at is not null)
            or inv.is_paid = true)
        and inv.contract_id in (-215, -214)
)

select *
from final
