-- int_fintech_child_invoices

{{
  config(
    materialized = 'table',
    schema = 'finance',
    tags = ['daily']
  )
}}

with base_revenue as ( -- child invoice IC and EOR revenue
    select
        invoice_id,
        sum(iff(revenue_stream_id = 28, revenue_in_local_currency, 0)) as contractor_saas_fees_revenue_lc,
        sum(iff(revenue_stream_id = 29, revenue_in_local_currency, 0)) as contractor_service_fees_revenue_lc,
        sum(iff(revenue_category = 'Contractor fees', revenue_in_local_currency, 0)) as total_contractor_fees_revenue_lc,
        sum(iff(revenue_stream_id = 9, revenue_in_local_currency, 0)) as eor_revenue_lc,
        sum(iff(revenue_stream_id = 10, revenue_in_local_currency, 0)) as eor_benefits_admin_revenue_lc,
        sum(iff(revenue_stream_id = 41, revenue_in_local_currency, 0)) as eor_benefits_share_revenue_lc,
        sum(iff(revenue_stream_id = 56, revenue_in_local_currency, 0)) as eor_collection_fee_revenue_lc,
        sum(iff(revenue_stream_id = 57, revenue_in_local_currency, 0)) as eor_off_boarding_revenue_lc,
        sum(iff(revenue_stream_id = 58, revenue_in_local_currency, 0)) as eor_cycle_payroll_revenue_lc,
        sum(iff(revenue_stream_id = 59, revenue_in_local_currency, 0)) as eor_setup_revenue_lc,
        sum(iff(revenue_stream_id = 60, revenue_in_local_currency, 0)) as eor_wet_ink_revenue_lc,
        sum(iff(revenue_stream_id = 62, revenue_in_local_currency, 0)) as eor_foreign_currency_revenue_lc,
        sum(iff(revenue_category = 'EOR', revenue_in_local_currency, 0)) as total_eor_revenue_lc,
        sum(iff(revenue_stream_id = 38, revenue_in_local_currency, 0)) as eor_immigration_services_lc

    from {{ ref('fact_revenues_base') }}
    where
        revenue_category in ('EOR', 'Contractor fees', 'EOR immigration fees')
        and invoice_id is not null
    group by all
),

shield_revenue as ( --shield revenue from the msa invoice
    select
        contract_id,
        invoice_id,
        sum(iff(revenue_stream_id = 5, revenue_in_local_currency, 0)) as deel_shield_fee_lc,
        sum(iff(revenue_stream_id = 5, revenue_in_usd, 0)) as deel_shield_fee_usd
    from {{ ref('fact_revenues_base') }}
    where
        revenue_stream_id in (5)
    group by all
),

base_hourly_report as ( -- all fee IC and EOR fee amount from the invoice hourly report
    select
        invoice_id,
        array_agg(description) as description,
        sum(total) as total_lc,
        sum(total_usd) as total_usd
    from {{ ref('int_hourly_report') }}
    where
        description in ('Management fee', 'Health Insurance Fee', 'Healthcare Service Fee', 'Anytime Payroll', 'Pension Fee', 'Pension Service Fee')
    group by all
),

base_parent as ( -- select only paid parent invoices. This will be inner joined in the final CTE to keep only child invoices with paid parents
    select invoice_id
    from {{ ref('base_invoices') }}
    where
        is_parent_invoice = true
        and status in ('paid', 'processing')
),

base_shield as ( -- link the shield internal and msa child invoices in one line. In the final cte the msa invoice will be removed
    select
        i.invoice_id,
        i.parent_invoice_id,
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
        i.paid_at,
        i.type,
        h.total_lc is not null as is_fee_invoice,
        coalesce(h.total_lc, 0) as total_invoice_fee_lc
    from {{ ref('base_invoices') }} as i
        left join base_hourly_report as h
            on i.invoice_id = h.invoice_id
    where
        i.is_parent_invoice = false
        and i.status in ('paid', 'cancelled', 'refunded', 'skipped', 'processing')
        and i.amount > 0 -- saas fees
),

base_tms as ( -- select tms provider per invoice
    select
        invoice_id,
        provider
    from {{ ref('int_reconciliation_invoices') }}
    -- filter only one provider per invoice.
    -- it's prioritizing the most recent INCOMING transaction
    qualify
        row_number() over (partition by invoice_id order by direction asc, transaction_created_at desc) = 1
),

final as (
    select
        -- IDs
        i.invoice_id,
        i.contract_id,
        i.contractor_profile_id,
        i.organization_id,
        i.parent_invoice_id,
        coalesce(sd.shield_parent_invoice_id, i.parent_invoice_id) as adjusted_shield_parent_invoice_id, --adjusted parent invoice_id for shield invoices
        i.contractor_tx_id,
        sd.shield_child_invoice_id,
        sd.shield_parent_invoice_id,
        sd.shield_contract_id,
        -- Strings
        i.status,
        i.currency,
        i.payment_currency,
        i.payment_method,
        i.type,
        sd.shield_payment_method,
        tms.provider,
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

        coalesce(sf.deel_shield_fee_lc / count(*) over (partition by sd.shield_child_invoice_id, i.contract_id), 0) as deel_shield_fee_lc,
        coalesce(sf.deel_shield_fee_usd / count(*) over (partition by sd.shield_child_invoice_id, i.contract_id), 0) as deel_shield_fee_usd,
        r.contractor_saas_fees_revenue_lc,
        r.contractor_service_fees_revenue_lc,
        r.total_contractor_fees_revenue_lc,
        r.eor_revenue_lc,
        r.eor_benefits_admin_revenue_lc,
        r.eor_benefits_share_revenue_lc,
        r.eor_collection_fee_revenue_lc,
        r.eor_off_boarding_revenue_lc,
        r.eor_cycle_payroll_revenue_lc,
        r.eor_setup_revenue_lc,
        r.eor_wet_ink_revenue_lc,
        r.eor_foreign_currency_revenue_lc,
        r.total_eor_revenue_lc,
        r.eor_immigration_services_lc,
        r.total_contractor_fees_revenue_lc + r.total_eor_revenue_lc + r.eor_immigration_services_lc as total_revenue_lc,
        case
            -- If it is a fee invoice, we need to calculate using the hourly report amount. If it is not, we need to compare using the invoice amount.
            when i.is_fee_invoice then i.total_invoice_fee_lc - total_revenue_lc
            else i.amount - total_revenue_lc
        end as amount_diff,
        -- Booleans
        abs(amount_diff) < 1 as is_amount_consistent,
        i.is_fee_invoice,
        -- Dates
        -- Timestamps
        i.issued_at,
        i.paid_at
        -- Semi-structured data

    from
        base_invoices as i
        inner join base_parent as ibis
            on i.parent_invoice_id = ibis.invoice_id
        left join base_revenue as r
            on i.invoice_id = r.invoice_id
        left join base_shield as sd
            on i.invoice_id = sd.invoice_id
        /*remove the duplicate msa invoices*/
        left join base_shield as sd_remove
            on i.invoice_id = sd_remove.shield_child_invoice_id
        left join base_tms as tms
            on i.parent_invoice_id = tms.invoice_id
        left join shield_revenue as sf
            on
                sd.shield_child_invoice_id = sf.invoice_id
                and i.contract_id = sf.contract_id

    where
        sd_remove.shield_child_invoice_id is null
)

select *
from final
