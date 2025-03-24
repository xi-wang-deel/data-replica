-- rev_service_fees

{{ config(
    materialized = 'table',
    schema = 'revenue',
    tags = ['hourly', 'revenue']
) }}

-- 29
with conversion as (
    select
        conversion_date,
        from_currency,
        to_currency,
        fx_rate as fx_rate_from_forex
    from {{ ref('int_forex') }}
),

final as (
    select
        {{ dbt_utils.generate_surrogate_key(['inv.transaction_id', 'inv.invoice_id', 'cs.contract_id', 'inv.team_id']) }} as unique_key,
        inv.transaction_id,
        inv.created_at,
        inv.profile_id,
        cs.contract_id,
        inv.team_id,
        inv.organization_id,
        inv.invoice_id,
        inv.invoice_oid,
        inv.paid_at,
        inv.issued_at,
        inv.currency,
        inv.status,
        coalesce(inv.currency_rates['rates'][inv.currency], 1)::numeric(38, 8) as inv_rate,
        c.fx_rate_from_forex,
        iff(inv.currency not like 'USD%' and inv_rate = 1, c.fx_rate_from_forex, inv_rate) as fx_rate,
        round(
            abs(inv.deel_fee)
            / iff(
                count(distinct cs.contract_oid) over (partition by inv.invoice_id, inv.team_id) = 0,
                1,
                count(distinct cs.contract_oid) over (partition by inv.invoice_id, inv.team_id)
            ), 8
        ) as deel_fee,
        round(abs(
            inv.deel_fee
            / coalesce(c.fx_rate_from_forex, inv_rate)
        )
        / iff(
            count(distinct cs.contract_oid) over (partition by inv.invoice_id, inv.team_id) = 0,
            1,
            count(distinct cs.contract_oid) over (partition by inv.invoice_id, inv.team_id)
        ), 8) as amount_usd,
        'v1' as version,
        te.is_deel_shield
    from
        {{ ref('stg_deel_public__invoice') }} as inv
        left join {{ ref('stg_deel_public__teams') }} as te
            on inv.team_id = te.team_id
        left join conversion as c
            on
                inv.currency = c.to_currency
                and c.conversion_date = inv.paid_at::date
        left join {{ ref('stg_deel_public__contract') }} as cs
            on
                te.team_id = cs.team_id
                and cs.contract_type not in ('eor', 'employee')
                and coalesce(inv.issued_at, inv.created_at) between cs.effective_date and coalesce(cs.completed_at, '2999-12-12')
    where
        (
            (inv.status = 'processing' and inv.paid_at is not null) -- client already did click 'pay' in the platform
            or inv.is_paid = true
        ) -- or 3: invoices is paid
        and inv.is_parent_invoice = true
        and inv.deel_fee != 0
        and inv.invoice_id != 3705248 --bug invoice that happened in Jun2022 generating a 62k of fake revenue
)

select *
from final
