-- int_fintech_child_invoices_shield

{{
  config(
    materialized = 'table',
    schema = 'fintech',
    tags = ['hourly']
  )
}}

with int_hourly_report as (
    select *
    from {{ ref('int_hourly_report') }}
),

shield_deposit_refunds as (
    select *
    from {{ ref('stg_deel_public__shield_deposit_refunds') }}
),

int_child_invoices as (
    select *
    from {{ ref('int_child_invoices') }}
),

int_payment_statements as (
    select *
    from {{ ref('int_payment_statements') }}
),

int_credit_notes_refund_for as (
    select
        refund_for,
        invoice_id,
        parent_invoice_id,
        amount,
        amount_usd
    from {{ ref('int_credit_notes') }}
    qualify
        row_number() over (partition by refund_for order by paid_at asc) = 1 -- 3 cases with more than 1 credit note per deposit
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

base_shield_hr as ( --all invoices with an shield_source_invoice_id
    select distinct invoice_id
    from int_hourly_report
    where
        shield_source_invoice_id is not null
),

int_hourly_report_filtered as (
    select
        *,
        count(*) over (partition by shield_source_invoice_id) as count_shield_source_invoice_id,
        case
            when count_shield_source_invoice_id = 1 then true
            when count_shield_source_invoice_id > 1 and status in ('cancelled', 'not_payable') then false
            else true
        end as hourly_report_new_shield_filter
    from int_hourly_report
    qualify
        /*
            exclude duplicate cases when a shield_source_invoice_id has many invoices with invalid statuses (cancelled and not_payable)
            but we need to keep cases where it has only one line and the invoice.status is paid and the hourly_report.status is 'not_payable'
        */
        hourly_report_new_shield_filter = true
),

base_hr_amount_per_invoice as ( -- for each invoice and contract, split in columns the shield hourly report types
    select
        ihr.invoice_id,
        ci.status,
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
        round(sum(iff(ihr.type not in ('shield_service', 'deposit', 'refund', 'management_fee'), ihr.total_usd, 0)), 2) as others_hourly_amount_usd,
        round(sum(iff(ihr.type not in ('shield_service', 'deposit', 'refund', 'management_fee'), ihr.total, 0)), 2) as others_hourly_amount_lc,

        count(*) as count_hr_report_id,
        count_hr_report_id = 1 and total_shield_management_fee_usd > 0 as is_extra_management_fee
    from int_hourly_report as ihr
        left join int_child_invoices as ci
            on ihr.invoice_id = ci.invoice_id
    where
        exists (
            select 1
            from base_shield_hr as bshr
            where bshr.invoice_id = ihr.invoice_id
        )
    group by all
),

base_hr_amount_per_invoice_filtered as (
    select
        /* For the old logic, when the shield_source_invoice_id has to two or more invoices, we need to filter out the cancelled invoices to not double counting the deposit amount */
        *,
        count(*) over (partition by shield_source_invoice_id) as count_shield_source_invoice_id,
        case
            when count_shield_source_invoice_id = 1 then true
            when count_shield_source_invoice_id > 1 and status = 'cancelled' then false
            else true
        end as hourly_report_aggregated_filter
    from base_hr_amount_per_invoice
),

base_hr_amount_per_shield_source_invoice as ( -- old logic aggregates using only shield_source_invoice_id and shield_source_contract_id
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
        sum(total_shield_management_fee_lc) as total_shield_management_fee_lc,
        sum(others_hourly_amount_usd) as others_hourly_amount_usd,
        sum(others_hourly_amount_lc) as others_hourly_amount_lc

    from base_hr_amount_per_invoice_filtered
    where
        hourly_report_aggregated_filter = true
    group by all
),

base_new_shield as ( --new shield design from 2023-10 where the internal invoices is paid and does not have a parent_invoice_id
    select
        case
            when hr.status in ('not_payable') then 'shield_without_parent_invoice_id__not_payable'
            else 'shield_without_parent_invoice_id'
        end as type,
        hr.invoice_id as hr_invoice_id,
        fi.invoice_id as invoice_id,
        fi.contract_id,
        fi.parent_invoice_id as parent_invoice_id,
        fi_shield.invoice_id as shield_child_invoice_id, --invoice to remove from int_fintech_child_invoices
        fi_shield.parent_invoice_id as shield_parent_invoice_id,
        fi_shield.parent_invoice_id as adjusted_parent_invoice_id,
        fi_shield.contract_id as shield_contract_id,

        fi.status as status,
        fi_shield.status as shield_status,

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
        round(sha.others_hourly_amount_usd, 2) as others_hourly_amount_usd,
        round(sha.others_hourly_amount_lc, 2) as others_hourly_amount_lc,

        0 as extra_shield_source_contract_id

    from int_hourly_report_filtered as hr
        left join int_child_invoices as fi -- internal invoice
            on hr.shield_source_invoice_id = fi.invoice_id
        left join int_child_invoices as fi_shield
            on hr.invoice_id = fi_shield.invoice_id
        left join base_hr_amount_per_invoice_filtered as sha
            on
                hr.invoice_id = sha.invoice_id
                and hr.shield_source_invoice_id = sha.shield_source_invoice_id
                and hr.shield_source_contract_id = sha.shield_source_contract_id
    where
        hr.type in ('shield_service', 'deposit')
        and hr.invoice_id is not null
        and hr.status not in ('declined')
        and fi_shield.status not in ('cancelled')
        and fi.invoice_id is not null
        and fi.parent_invoice_id is null
),

base_old_shield as ( -- old shield logic (before 2023-10), using the shield_msa_invoice_id to link the payment_method = internal with the msa invoice
    select
        case
            when p.shield_msa_invoice_id is null then 'shield_without_hr_source_and_msa_invoice'
            else 'shield_with_parent_invoice_id'
        end as type,
        p.invoice_id as hr_invoice_id,
        i.invoice_id,
        i.contract_id,
        i.parent_invoice_id,
        fi.invoice_id as shield_child_invoice_id, --invoice to remove from int_fintech_child_invoices
        fi.parent_invoice_id as shield_parent_invoice_id,
        fi.parent_invoice_id as adjusted_parent_invoice_id,
        fi.contract_id as shield_contract_id,

        i.status as status,
        fi.status as shield_status,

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
        coalesce(round(sha.others_hourly_amount_usd, 2), 0) as others_hourly_amount_usd,
        coalesce(round(sha.others_hourly_amount_lc, 2), 0) as others_hourly_amount_lc,
        extra_sha.shield_source_contract_id as extra_shield_source_contract_id

    from int_child_invoices as i --child internal invoice
        left join int_payment_statements as p --parent internal invoice
            on i.parent_invoice_id = p.invoice_id
        left join int_child_invoices as fi --msa invoice
            on p.shield_msa_invoice_id = fi.invoice_id
        left join base_hr_amount_per_shield_source_invoice as sha
            on
                i.invoice_id = sha.shield_source_invoice_id
                and i.contract_id = sha.shield_source_contract_id
        left join base_hr_amount_per_invoice_filtered as extra_sha
            on
                fi.invoice_id = extra_sha.invoice_id
                and extra_sha.is_extra_management_fee = true
                and extra_sha.shield_source_invoice_id is not null
    where
        i.is_parent_invoice = false
        and i.payment_method = 'internal'
        and not exists (
            select 1
            from base_new_shield as bns
            where i.invoice_id = bns.invoice_id
        )
),

union_shield as (
    select *
    from base_old_shield

    union all

    select *
    from base_new_shield
),

base_shield_credited as (
    select
        'shield_without_parent_invoice_id__credited_without_hr' as type,
        null as hr_invoice_id,
        i.invoice_id,
        i.contract_id,
        i.parent_invoice_id,
        null as shield_child_invoice_id,
        null as shield_parent_invoice_id,
        null as adjusted_parent_invoice_id,
        null as shield_contract_id,

        i.status as status,
        null as shield_status,

        null as shield_amount,
        null as shield_amount_usd,
        null as amount_usd_check,
        null as shield_payment_method,
        1 as shield_rn,
        1 as invoice_rn,

        null as total_shield_service_usd,
        null as total_shield_service_lc,
        null as total_shield_deposit_usd,
        null as total_shield_deposit_lc,
        null as total_shield_refund_usd,
        null as total_shield_refund_lc,
        null as total_shield_management_fee_usd,
        null as others_hourly_amount_usd,
        null as others_hourly_amount_lc,
        null as extra_shield_source_contract_id
    from int_child_invoices as i
    where
        i.contract_type = 'shield_msa'
        and i.status = 'credited'
        and i.payment_method is null
        and not exists (
            select 1
            from union_shield as us
            where
                i.invoice_id = us.shield_child_invoice_id
        )
),

int_shield_child_invoices as ( -- union old and new shield invoices
    select *
    from union_shield

    union all

    select *
    from base_shield_credited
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
        sdr.shield_deposit_refund_id,
        cn1.invoice_id as credit_note_invoice_id,
        cn2.invoice_id as shield_credit_note_invoice_id,
        coalesce(cn2.parent_invoice_id, cn1.parent_invoice_id) as refund_statement_invoice_id,
        -- Strings
        c.type,
        fi.payment_method,
        c.shield_payment_method,
        c.status,
        c.shield_status,
        sdr.refund_status,
        fi.description,
        case
            when c.total_shield_deposit_lc = 0 then null
            when credit_note_invoice_id is not null then 'credit_note'
            when shield_credit_note_invoice_id is not null then 'credit_note'
            when sdr.shield_deposit_refund_id is not null and sdr.refunded_off_platform = true then 'off_platform'
            /*contract_refund_paid and deposit_status are less reliable sources of refund categorization */
            when
                sdr.shield_deposit_refund_id is not null and sdr.refunded_off_platform = false and sdr.refund_status = 'PAID'
                then 'contract_refund_paid'
            when
                (c.shield_status = 'refunded' and c.status = 'failed')
                or (c.shield_status = 'paid' and fi.payment_processed_at is not null and c.status = 'refunded')
                or (c.shield_status = 'refunded' and c.status = 'paid')
                or (c.shield_status = 'failed' and c.status = 'refunded')
                or (c.shield_status = 'refunded' and c.status = 'refunded')
                then 'deposit_status'
        end as deposit_refund_source,
        -- Numerics
        fi.amount,
        fi.amount_usd,
        c.shield_amount,
        c.shield_amount_usd,
        c.total_shield_service_usd,
        c.total_shield_service_lc,
        c.total_shield_deposit_usd,
        c.total_shield_deposit_lc,
        c.total_shield_refund_usd,
        c.total_shield_refund_lc,
        c.others_hourly_amount_usd,
        c.others_hourly_amount_lc,
        coalesce(sf.deel_shield_fee_lc, 0) as deel_shield_fee_lc,
        coalesce(sf.deel_shield_fee_usd, 0) as deel_shield_fee_usd,
        cn1.amount as credit_note_amount,
        cn1.amount_usd as credit_note_amount_usd,
        cn2.amount as shield_credit_note_amount,
        cn2.amount_usd as shield_credit_note_amount_usd,
        count(*) over (partition by c.shield_child_invoice_id) as count_shield_child_invoice,
        row_number() over (partition by c.shield_child_invoice_id order by abs(fi.amount + cn1.amount) asc, abs(c.total_shield_deposit_lc) desc)
            as rn_count_shield_child_invoice, --this is used to select the right credit note in int_deposits
        coalesce(sf_extra.deel_shield_fee_lc, 0) as deel_shield_extra_fee_lc,
        coalesce(sf_extra.deel_shield_fee_usd, 0) as deel_shield_extra_fee_usd,

        -- Booleans
        sdr.refunded_off_platform,
        deposit_refund_source is not null as has_deposit_refund,
        -- Dates
        -- Timestamps
        fi.issued_at,
        fi.paid_at,
        fi2.issued_at as shield_issued_at,
        fi2.paid_at as shield_paid_at,
        fi.payment_processed_at

        -- Semi-structured data
    from int_shield_child_invoices as c
        left join int_child_invoices as fi
            on c.invoice_id = fi.invoice_id
        left join int_credit_notes_refund_for as cn1
            on c.invoice_id = cn1.refund_for
        left join int_credit_notes_refund_for as cn2
            on c.shield_child_invoice_id = cn2.refund_for

        left join int_child_invoices as fi2 ---- join to retrieve issued and paid timestamps
            on c.shield_child_invoice_id = fi2.invoice_id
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

        left join shield_deposit_refunds as sdr
            on c.contract_id = sdr.contract_id

    where
        fi.status in ('paid', 'processing', 'refunded', 'credited', 'failed')
        --to-do: remove this below after dev fixes the dup in prod
        and c.invoice_id <> 34673429
)

select *
from final
