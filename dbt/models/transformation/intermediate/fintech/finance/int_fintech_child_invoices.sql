-- int_fintech_child_invoices

{{
  config(
    materialized = 'table',
    schema = 'finance',
    tags = ['daily']
  )
}}

with base_parent as ( -- select only paid parent invoices. This will be inner joined in the final CTE to keep only child invoices with paid parents
    select invoice_id
    from {{ ref('base_invoices') }}
    where
        is_parent_invoice = true
        and status in ('paid', 'processing')
),

base_shield as ( -- link the shield internal and msa child invoices in one line. In the final cte the msa invoice will be removed
    select
        i.invoice_id,
        fi.invoice_id as shield_child_invoice_id,
        fi.parent_invoice_id as shield_parent_invoice_id,
        fi.contract_id as shield_contract_id,
        fi.amount as shield_amount,
        fi.amount_usd as shield_amount_usd,
        fi.payment_method as shield_payment_method

    from {{ ref('base_invoices') }} as i --child internal invoice
        left join {{ ref('base_invoices') }} as p --parent internal invoice
            on i.parent_invoice_id = p.invoice_id
        left join {{ ref('base_invoices') }} as fi --msa invoice
            on p.shield_msa_invoice_id = fi.invoice_id
    where
        i.is_parent_invoice = false
        and i.payment_method = 'internal'
),

base_invoices as ( --select child invoices
    select
        i.invoice_id,
        i.contract_id,
        i.contractor_profile_id,
        i.organization_id,
        i.parent_invoice_id,
        i.contractor_tx_id,
        i.status,
        i.currency,
        i.payment_currency,
        i.payment_method,
        i.amount,
        i.amount_usd,
        i.payment_amount,
        i.payment_amount_usd,
        i.exchange_fees,
        i.fx_rate,
        i.fx_rate_payment,
        i.adjustment as adjustment_vat,
        i.issued_at,
        i.paid_at
    from {{ ref('base_invoices') }} as i
    where
        i.is_parent_invoice = false
        and i.status in ('paid', 'cancelled', 'refunded', 'skipped', 'processing')
),

final as (
    select
        -- IDs
        i.invoice_id,
        i.contract_id,
        i.contractor_profile_id,
        i.organization_id,
        i.parent_invoice_id,
        i.contractor_tx_id,
        sd.shield_child_invoice_id,
        sd.shield_parent_invoice_id,
        sd.shield_contract_id,
        -- Strings
        i.status,
        i.currency,
        i.payment_currency,
        i.payment_method,
        sd.shield_payment_method,
        -- Numerics
        i.amount,
        i.amount_usd,
        i.payment_amount,
        i.payment_amount_usd,
        i.exchange_fees,
        i.fx_rate,
        i.fx_rate_payment,
        i.adjustment_vat,
        sd.shield_amount,
        sd.shield_amount_usd,
        -- Booleans
        -- Dates
        -- Timestamps
        i.issued_at,
        i.paid_at
        -- Semi-structured data

    from
        base_invoices as i
        inner join base_parent as ibis
            on i.parent_invoice_id = ibis.invoice_id
        left join base_shield as sd
            on i.invoice_id = sd.invoice_id
        /*remove the duplicate msa invoices*/
        left join base_shield as sd_remove
            on i.invoice_id = sd_remove.shield_child_invoice_id
    where
        sd_remove.shield_child_invoice_id is null
)

select *
from final
