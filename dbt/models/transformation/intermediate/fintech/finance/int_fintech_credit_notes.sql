-- int_fintech_credit_notes

{{
  config(
    materialized = 'table',
    schema = 'fintech',
    tags = ['hourly']
  )
}}

with int_credit_notes as (
    select *
    from {{ ref('int_credit_notes') }}
    where status in ('processed', 'paid')
),

int_child_invoices as (
    select *
    from {{ ref('int_child_invoices') }}
),

int_refund_statements as (
    select *
    from {{ ref('int_refund_statements') }}
),

refund_counts as (
    select
        refund_for,
        count(*) as cn_count
    from int_credit_notes
    group by refund_for
),

one_to_many as (
    select
        ci.invoice_id,
        abs(ci.amount) - abs(sum(cn.amount) over (partition by ci.invoice_id)) as diff_lc,
        abs(diff_lc) < 1 as is_amount_lc_consistent,
        abs(ci.amount_usd) - abs(sum(cn.amount_usd) over (partition by ci.invoice_id)) as diff_usd,
        abs(diff_usd) < 1 as is_amount_usd_consistent
    from int_credit_notes as cn
        inner join int_child_invoices as ci
            on cn.refund_for = ci.invoice_id
),

one_to_many_slim as (
    select
        invoice_id,
        max(is_amount_lc_consistent) as is_amount_lc_consistent,
        max(is_amount_usd_consistent) as is_amount_usd_consistent
    from one_to_many
    group by invoice_id
),

final as (
    select
        ---IDs
        cn.invoice_id,
        cn.contractor_profile_id,
        cn.profile_id,
        cn.parent_invoice_id,
        cn.transaction_id,
        cn.contractor_tx_id,
        cn.organization_id,
        cn.team_id,
        cn.eor_team_id,
        cn.invoice_oid,
        cn.recipient_legal_entity_id,
        cn.sender_legal_entity_id,
        cn.refund_for,

        --Strings
        cn.contract_type,
        cn.contract_type_group,
        cn.contract_type_main,
        cn.source_of_revenue,
        cn.credit_reason,
        cn.type,
        ci.type as refund_for_type,
        cn.status,
        cn.shield_shielded_status,
        cn.reconciliation_status,
        ci.status as refund_for_status,
        cn.currency,
        cn.payment_currency,
        ci.currency as refund_for_currency,
        cn.description,
        cn.admin_dash_link,
        cn.domain,
        cn.invoice_pdf_document_label,
        case
            when rc.cn_count > 1 then 'many_cn_one_child'
            else 'one_cn_one_child'
        end as cn_child_type,

        --Numerics
        cn.shield_exchange_fee,
        cn.sub_total,
        cn.total_tax,
        cn.amount,
        cn.payment_amount,
        ci.amount as refund_for_amount,
        cn.fx_exchange_fee_local_currency,
        cn.conversion_rate,
        cn.payment_conversion_rate,
        cn.amount_usd,
        cn.payment_amount_usd,
        cn.invoice_local_currency_rate,
        cn.invoice_payment_local_currency_rate,
        cn.fx_exchange_fee_usd,
        cn.reconciled_amount,
        cn.exchange_fee,
        cn.fee,
        cn.deel_fee,
        cn.adjustment,
        cn.fee_credit_applied,

        -- Booleans
        cn.is_parent_invoice,
        cn.preserve,
        cn.skip_releasing_balance,
        cn.is_sealed,
        cn.shield_is_prepared,
        cn.sharing_enabled,
        cn.can_release_funds,
        cn.is_organization_payment,
        cn.is_paid,
        cn.is_early_paid,
        cn.is_paid_to_contractor,
        cn.is_written_off,
        cn.terminate_contract_after_payment,
        cn.is_payable_off_platform,
        cn._fivetran_deleted,

        (cn.currency = ci.currency) as is_currency_consistent,
        case
            when rc.cn_count > 1 then otm.is_amount_lc_consistent
            else abs(abs(ci.amount) - abs(cn.amount)) < 1
        end as is_child_credit_note_amount_consistent,
        case
            when rc.cn_count > 1 then otm.is_amount_usd_consistent
            else abs(abs(ci.amount_usd) - abs(cn.amount_usd)) < 1
        end as is_child_credit_note_amount_consistent_usd,
        is_child_credit_note_amount_consistent = true and is_child_credit_note_amount_consistent_usd = false as has_amount_consistent_only_lc, /*Used to flag FX credit notes in the NetSuite deposits dashboard*/
        coalesce(
            cn.parent_invoice_id is null
            and ci.status in ('paid', 'refunded')
            and cn.contract_type != 'shield_msa'
            and cn.amount != 0, false
        ) as is_credit_note_without_parent,
        case
            when cn.status = 'processed' and rs.status = 'open' then false
            when cn.parent_invoice_id is not null and ci.status in ('paid', 'refunded') then true
            when cn.parent_invoice_id is null and ci.status = 'credited' then true
            else false
        end as is_parent_ok,

        -- Timestamps
        cn.issued_at,
        cn.paid_at,
        cn.created_at,
        cn.updated_at,
        ci.issued_at as refund_for_issued_at,
        cn._fivetran_synced,

        -- Semi-structured data
        cn.user_rates,
        cn.beneficiary_details,
        cn.currency_rates,
        cn.exchange_fees

    from int_credit_notes as cn
        left join int_child_invoices as ci
            on cn.refund_for = ci.invoice_id
        left join refund_counts as rc
            on cn.refund_for = rc.refund_for
        left join one_to_many_slim as otm
            on cn.refund_for = otm.invoice_id
        left join int_refund_statements as rs
            on cn.parent_invoice_id = rs.invoice_id
)

select *
from final
