-- int_fintech_child_invoices_shield

{{
  config(
    materialized = 'table',
    schema = 'fintech',
    tags = ['hourly']
  )
}}

with base_shield_hr as ( --all invoices with an shield_source_invoice_id
    select distinct invoice_id
    from {{ ref('int_hourly_report') }}
    where
        shield_source_invoice_id is not null
),

base_shield_hr_amount_new_logic as ( -- for each invoice and contract, split in columns the shield hourly report types
    select
        ihr.invoice_id,
        ihr.shield_source_invoice_id,
        ihr.shield_source_contract_id,
        round(sum(iff(ihr.type in ('shield_service'), ihr.total_usd, 0)), 2) as total_shield_service_usd,
        round(sum(iff(ihr.type in ('shield_service'), ihr.total, 0)), 2) as total_shield_service_lc,
        round(sum(iff(ihr.type in ('deposit'), ihr.total_usd, 0)), 2) as total_shield_deposit_usd,
        round(sum(iff(ihr.type in ('deposit'), ihr.total, 0)), 2) as total_shield_deposit_lc,
        round(sum(iff(ihr.type in ('refund'), ihr.total_usd, 0)), 2) as total_shield_refund_usd,
        round(sum(iff(ihr.type in ('refund'), ihr.total, 0)), 2) as total_shield_refund_lc,
        round(sum(iff(ihr.type in ('management_fee'), ihr.total_usd, 0)), 2) as total_shield_management_fee_usd,
        round(sum(iff(ihr.type in ('management_fee'), ihr.total, 0)), 2) as total_shield_management_fee_lc,
        count(*) as count_hr_report_id,
        count_hr_report_id = 1 and total_shield_management_fee_usd > 0 as is_extra_management_fee
    from {{ ref('int_hourly_report') }} as ihr
    where
        exists (
            select 1
            from base_shield_hr as bshr
            where bshr.invoice_id = ihr.invoice_id
        )
    group by all
),

base_shield_hr_amount_old_logic as ( -- old logic aggregates using only shield_source_invoice_id and shield_source_contract_id
    select
        shield_source_invoice_id,
        shield_source_contract_id,
        sum(total_shield_service_usd) as total_shield_service_usd,
        sum(total_shield_service_lc) as total_shield_service_lc,
        sum(total_shield_deposit_usd) as total_shield_deposit_usd,
        sum(total_shield_deposit_lc) as total_shield_deposit_lc,
        sum(total_shield_refund_usd) as total_shield_refund_usd,
        sum(total_shield_refund_lc) as total_shield_refund_lc,
        sum(total_shield_management_fee_usd) as total_shield_management_fee_usd,
        sum(total_shield_management_fee_lc) as total_shield_management_fee_lc
    from base_shield_hr_amount_new_logic
    group by all
),

base_new_shield as ( --new shield design from 2023-10 where the internal invoices is paid and does not have a parent_invoice_id
    select
        'shield_without_parent_invoice_id' as type,
        hr.invoice_id as hr_invoice_id,
        fi.invoice_id as invoice_id,
        fi.contract_id,
        fi.parent_invoice_id as parent_invoice_id,
        fi_shield.invoice_id as shield_child_invoice_id, --invoice to remove from int_fintech_child_invoices
        fi_shield.parent_invoice_id as shield_parent_invoice_id,
        fi_shield.parent_invoice_id as adjusted_parent_invoice_id,
        fi_shield.contract_id as shield_contract_id,
        round(fi_shield.amount, 2) as shield_amount,
        round(fi_shield.amount_usd, 2) as shield_amount_usd,
        round(fi.amount_usd, 2) as amount_usd_check,
        fi_shield.payment_method as shield_payment_method,
        row_number()
            over (partition by fi_shield.invoice_id, fi.contract_id order by round(fi_shield.amount_usd, 2) desc, fi.invoice_id desc)
            as shield_rn,
        row_number() over (partition by fi_shield.invoice_id order by round(fi.amount_usd, 2) desc, fi.invoice_id desc) as invoice_rn,

        round(sha.total_shield_service_usd, 2) as total_shield_service_usd,
        round(sha.total_shield_service_lc, 2) as total_shield_service_lc,
        round(sha.total_shield_deposit_usd, 2) as total_shield_deposit_usd,
        round(sha.total_shield_deposit_lc, 2) as total_shield_deposit_lc,
        round(sha.total_shield_refund_usd, 2) as total_shield_refund_usd,
        round(sha.total_shield_refund_lc, 2) as total_shield_refund_lc,
        round(sha.total_shield_management_fee_usd, 2) as total_shield_management_fee_usd,
        0 as extra_shield_source_contract_id

    from {{ ref('int_hourly_report') }} as hr
        left join {{ ref('int_child_invoices') }} as fi -- internal invoice
            on hr.shield_source_invoice_id = fi.invoice_id
        left join {{ ref('int_child_invoices') }} as fi_shield
            on hr.invoice_id = fi_shield.invoice_id
        left join base_shield_hr_amount_new_logic as sha
            on
                hr.invoice_id = sha.invoice_id
                and hr.shield_source_invoice_id = sha.shield_source_invoice_id
                and hr.shield_source_contract_id = sha.shield_source_contract_id
    where
        hr.type in ('shield_service', 'deposit')
        and hr.invoice_id is not null
        and hr.status not in ('declined', 'not_payable')
        and fi.invoice_id is not null
        and fi.parent_invoice_id is null
),

base_old_shield as ( -- old shield logic (before 2023-10), using the shield_msa_invoice_id to link the payment_method = internal with the msa invoice
    select
        'shield_with_parent_invoice_id' as type,
        p.invoice_id as hr_invoice_id,
        i.invoice_id,
        i.contract_id,
        i.parent_invoice_id,
        fi.invoice_id as shield_child_invoice_id, --invoice to remove from int_fintech_child_invoices
        fi.parent_invoice_id as shield_parent_invoice_id,
        fi.parent_invoice_id as adjusted_parent_invoice_id,
        fi.contract_id as shield_contract_id,
        round(fi.amount, 2) as shield_amount,
        round(fi.amount_usd, 2) as shield_amount_usd,
        round(fi.amount_usd, 2) as amount_usd_check,
        fi.payment_method as shield_payment_method,
        row_number() over (partition by fi.invoice_id, i.contract_id order by round(fi.amount_usd, 2) desc, i.invoice_id desc) as shield_rn,
        row_number() over (partition by fi.invoice_id order by round(fi.amount_usd, 2) desc, i.invoice_id desc) as invoice_rn,

        coalesce(round(sha.total_shield_service_usd, 2), 0) as total_shield_service_usd,
        coalesce(round(sha.total_shield_service_lc, 2), 0) as total_shield_service_lc,
        coalesce(round(sha.total_shield_deposit_usd, 2), 0) as total_shield_deposit_usd,
        coalesce(round(sha.total_shield_deposit_lc, 2), 0) as total_shield_deposit_lc,
        coalesce(round(sha.total_shield_refund_usd, 2), 0) as total_shield_refund_usd,
        coalesce(round(sha.total_shield_refund_lc, 2), 0) as total_shield_refund_lc,
        coalesce(round(sha.total_shield_management_fee_usd, 2), 0) as total_shield_management_fee_usd,
        extra_sha.shield_source_contract_id as extra_shield_source_contract_id

    from {{ ref('int_child_invoices') }} as i --child internal invoice
        left join {{ ref('int_payment_statements') }} as p --parent internal invoice
            on i.parent_invoice_id = p.invoice_id
        left join {{ ref('int_child_invoices') }} as fi --msa invoice
            on p.shield_msa_invoice_id = fi.invoice_id
        left join base_new_shield as bsh
            on i.invoice_id = bsh.invoice_id
        left join base_shield_hr_amount_old_logic as sha
            on
                i.invoice_id = sha.shield_source_invoice_id
                and i.contract_id = sha.shield_source_contract_id
        left join base_shield_hr_amount_new_logic as extra_sha
            on
                fi.invoice_id = extra_sha.invoice_id
                and extra_sha.is_extra_management_fee = true
                and extra_sha.shield_source_invoice_id is not null
    where
        i.is_parent_invoice = false
        and i.payment_method = 'internal'
        and bsh.invoice_id is null
),

shield_revenue as ( --shield revenue from the msa invoice
    select
        contract_id,
        invoice_id,
        sum(iff(revenue_stream_id = 5, revenue_in_local_currency, 0)) as deel_shield_fee_lc,
        sum(iff(revenue_stream_id = 5, revenue_in_usd, 0)) as deel_shield_fee_usd
    from {{ ref('fact_revenues_base') }}
    where
        revenue_stream_id in (5) --shield fee
    group by all
),

int_shield_child_invoices as ( -- union old and new shield invoices
    select *
    from base_old_shield

    union all

    select *
    from base_new_shield
),

final as (
    select
        -- IDs
        c.invoice_id,
        c.parent_invoice_id,
        c.contract_id,
        c.shield_child_invoice_id, --invoice to remove from int_fintech_child_invoices
        c.shield_parent_invoice_id,
        c.adjusted_parent_invoice_id,
        c.shield_contract_id,
        iff(c.invoice_rn = 1, c.extra_shield_source_contract_id, null) as extra_shield_source_contract_id,

        -- Strings
        c.type,
        c.shield_payment_method,
        fi.status,
        -- Numerics
        c.shield_amount,
        c.shield_amount_usd,
        c.total_shield_service_usd,
        c.total_shield_service_lc,
        c.total_shield_deposit_usd,
        c.total_shield_deposit_lc,
        c.total_shield_refund_usd,
        c.total_shield_refund_lc,
        coalesce(sf.deel_shield_fee_lc, 0) as deel_shield_fee_lc,
        coalesce(sf.deel_shield_fee_usd, 0) as deel_shield_fee_usd,
        count(*) over (partition by c.shield_child_invoice_id) as count_shield_child_invoice,
        coalesce(sf_extra.deel_shield_fee_lc, 0) as deel_shield_extra_fee_lc,
        coalesce(sf_extra.deel_shield_fee_usd, 0) as deel_shield_extra_fee_usd,

        -- Booleans
        -- Dates
        -- Timestamps
        fi.issued_at,
        fi.paid_at,
        fi2.issued_at as shield_issued_at,
        fi2.paid_at as shield_paid_at
        -- Semi-structured data
    from int_shield_child_invoices as c
        left join {{ ref('int_child_invoices') }} as fi
            on c.invoice_id = fi.invoice_id
        left join shield_revenue as sf
            on
                c.shield_child_invoice_id = sf.invoice_id
                and c.contract_id = sf.contract_id
                and c.shield_rn = 1  --if invoice has many shield_child_invoice_id, revenue will be join with the highest amount
        left join shield_revenue as sf_extra
            on
                c.shield_child_invoice_id = sf_extra.invoice_id
                and c.extra_shield_source_contract_id = sf_extra.contract_id
                and c.invoice_rn = 1  --if invoice has many shield_child_invoice_id, revenue will be join with the highest amount
        left join {{ ref('int_child_invoices') }} as fi2 ---- join to retrieve issued and paid timestamps
            on c.shield_child_invoice_id = fi2.invoice_id
    where
        fi.status in ('paid', 'processing', 'refunded')
)

select *
from final
