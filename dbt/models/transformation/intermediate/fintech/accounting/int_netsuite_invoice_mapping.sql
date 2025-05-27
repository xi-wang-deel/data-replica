-- int_netsuite_invoice_mapping

{{
  config(
    materialized = 'table',
    schema = 'fintech',
    unique_key = 'transaction_line_id',
    tags = ['hourly']
  )
}}


with transaction_lines as (
    select
        ns.unique_key as transaction_line_id,
        ns.invoice_id::varchar as invoice_id,
        ns.transaction_line_invoice_id::varchar as transaction_line_invoice_id,
        ns.journal_entry_id::varchar as journal_entry_id,
        ns.external_id,
        ns.currency,
        ns.usd_amount,
        ns.lc_amount,
        ns.transaction_date,
        ns.posting_date,
        ns.reversal_date

    from {{ ref('int_netsuite_transaction_lines') }} as ns
    where ns.account_number = '131001' -- Filter can be removed and added to the group by expression if needed for other accounts.
),

load_child_invoices as (
    select
        invoice_id::varchar as invoice_id,
        parent_invoice_id::varchar as parent_invoice_id

    from {{ ref('int_child_invoices') }}
),

parent_with_count_child as (
    select
        parent_invoice_id as invoice_id,
        count(distinct invoice_id) as count_child_invoice,
        max(invoice_id) as child_invoice_id

    from load_child_invoices
    group by all
),

transaction_line_with_categories as (
    select
        tl.transaction_line_id,
        tl.journal_entry_id,
        tl.invoice_id,
        case
            when tl.invoice_id is null then 'je_invoice_id_null | je_invoice_id_null | null | unknown'
            when je_invoice_child.invoice_id is not null then 'je_invoice_id_child | je_child | pick_je | child'
            when je_invoice_parent.invoice_id is not null
                then
                    case
                        when tl_invoice_child.invoice_id is not null then 'je_invoice_id_parent | tx_line_child | pick_tx | child'
                        when
                            tl_invoice_parent.invoice_id is not null and tl_invoice_parent.count_child_invoice = 1
                            then 'je_invoice_id_parent | tx_line_parent_with_unique_child | pick_child_platform | child'
                        when
                            tl_invoice_parent.invoice_id is not null and tl_invoice_parent.count_child_invoice > 1
                            then 'je_invoice_id_parent | tx_line_parent_with_multiple_child | pick_je | parent'
                        when
                            tl.transaction_line_invoice_id is null and je_invoice_parent.count_child_invoice = 1
                            then 'je_invoice_id_parent | je_parent_with_unique_child | pick_child_platform | child'
                        when tl.transaction_line_invoice_id is null then 'je_invoice_id_parent | tx_line_invoice_id_null | pick_je | parent'
                        else 'je_invoice_id_parent | tx_line_is_unknown | pick_tx | unknown'
                    end
            else 'je_invoice_id_is_unknown | je_invoice_id_is_unknown | pick_je | unknown'
        end as transaction_line_categories,

        trim(split_part(transaction_line_categories, '|', 1)) as category,
        trim(split_part(transaction_line_categories, '|', 2)) as sub_category,
        trim(split_part(transaction_line_categories, '|', 3)) as adjusted_invoice_id_pick,
        trim(split_part(transaction_line_categories, '|', 4)) as invoice_type,
        case
            when adjusted_invoice_id_pick = 'pick_je' then tl.invoice_id
            when adjusted_invoice_id_pick = 'pick_tx' then tl.transaction_line_invoice_id
            when
                adjusted_invoice_id_pick = 'pick_child_platform'
                then coalesce(tl_invoice_parent.child_invoice_id, je_invoice_parent.child_invoice_id)
            when adjusted_invoice_id_pick = 'null' then null
        end as adjusted_invoice_id,
        tl.usd_amount,
        tl.lc_amount,
        tl.posting_date,
        tl.reversal_date


    from transaction_lines as tl
        left join load_child_invoices as je_invoice_child on tl.invoice_id = je_invoice_child.invoice_id
        left join parent_with_count_child as je_invoice_parent on tl.invoice_id = je_invoice_parent.invoice_id
        left join load_child_invoices as tl_invoice_child on tl.transaction_line_invoice_id = tl_invoice_child.invoice_id
        left join parent_with_count_child as tl_invoice_parent on tl.transaction_line_invoice_id = tl_invoice_parent.invoice_id
),

final as (
    select
        -- IDs
        transaction_line_id,
        invoice_id,
        adjusted_invoice_id,
        journal_entry_id,

        -- Strings
        transaction_line_categories,
        category,
        sub_category,
        adjusted_invoice_id_pick,
        invoice_type,

        -- Numerics
        usd_amount,
        lc_amount,
        posting_date,
        reversal_date

        -- Booleans

        -- Dates

        -- Timestamps

        -- Semi-structured data

    from transaction_line_with_categories
)

select *
from final
