-- rpt_deposit_reconciliations

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'revenue_reconciliation',
    tags = ['daily']
) }}

with account_mapping as (
    select *
    from
        values
        ('210442', 'eor'),
        ('210221', 'eor'),
        ('210440', 'gp'),
        ('210222', 'shield')
            as account_mapping (account_number, type)
),

base_ns as (
    select
        case
            when tl.account_number in ('210442', '210221') then tl.invoice_id::string --eor
            when tl.account_number in ('210440', '210222') then tl.transaction_line_invoice_id::string --gp and shield
        end as invoice_id,
        tl.currency as ns_currency,
        tl.transaction_date as ns_transaction_date,
        tl.transaction_id as ns_transaction_id,
        tl.journal_entry_id::string as journal_entry_id,
        tl.account_number as ns_account_number,
        am.type,
        sum(tl.lc_amount) as ns_lc_amount,
        sum(tl.usd_amount) as ns_usd_amount

    from {{ ref('rpt_netsuite_transaction_lines') }} as tl
        left join account_mapping as am
            on tl.account_number::string = am.account_number::string
    where
        true
        and ns_account_number in ('210442', '210221', '210440', '210222') /* eor, shield and gp accounts */
        and tl.reversal_date is null
        and tl.lc_amount > 0
    group by all
),

base_deposits as (
    select
        l.invoice_id,
        l.contract_id,
        l.parent_invoice_id,
        c.adjusted_parent_invoice_id, /* it's used for gp and shield invoices */
        am.account_number,

        l.type,
        l.transaction_type,
        l.deposit_currency,
        l.payment_currency,

        l.transacted_date,

        sum(l.amount) as lc_amount,
        sum(l.invoice_amount_usd) as usd_amount

    from {{ ref('deposit_liabilities') }} as l
        left join {{ ref('fintech_child_invoices') }} as c
            on l.invoice_id = c.invoice_id
        left join account_mapping as am
            on
                l.type = am.type
                and am.account_number in ('210440', '210222') --only GP and shield
    where
        l.transaction_type = 'deposit'
    group by all
),

joined_data as ( /* join ns and deposit liabilities*/
    select
        l.invoice_id,
        l.contract_id,
        coalesce(ns.type, ns_shield_gp.type, l.type) as type,
        l.transaction_type,
        l.deposit_currency,
        l.lc_amount,
        l.usd_amount,
        l.transacted_date,
        l.payment_currency,


        coalesce(ns.ns_transaction_id, ns_shield_gp.ns_transaction_id) as ns_transaction_id,
        coalesce(ns.invoice_id, ns_shield_gp.invoice_id) as ns_invoice_id,
        coalesce(ns.ns_transaction_date, ns_shield_gp.ns_transaction_date) as ns_transaction_date,
        coalesce(ns.ns_account_number, ns_shield_gp.ns_account_number, l.account_number) as ns_account_number,
        coalesce(ns.ns_currency, ns_shield_gp.ns_currency) as ns_currency,
        coalesce(ns.journal_entry_id, ns_shield_gp.journal_entry_id) as ns_journal_entry_id,
        coalesce(ns.ns_usd_amount, ns_shield_gp.ns_usd_amount) as ns_usd_amount_support,
        coalesce(ns.ns_lc_amount, ns_shield_gp.ns_lc_amount) as ns_lc_amount_support,

        coalesce(ns_lc_amount_support, 0) as ns_lc_amount,
        coalesce(ns_usd_amount_support, 0) as ns_usd_amount

    from base_deposits as l
    /* due to NS integration, the join is different for eor (child invoice) or gp + shield invoices (adjusted parent invoice) */
        left join base_ns as ns
            on
                l.invoice_id = ns.invoice_id
                and l.type in ('eor')

        left join base_ns as ns_shield_gp
            on
                l.invoice_id = ns_shield_gp.invoice_id
                and l.type in ('gp', 'shield')
),

only_ns as ( /* union NS JE that were not able to join in the CTE above, many cases because it's missing the invoice_id */
    select
        null as invoice_id,
        null as contract_id,
        type,
        null as transaction_type,
        null as deposit_currency,
        null as lc_amount,
        null as usd_amount,
        null as transacted_date,
        null as payment_currency,

        ns_transaction_id,
        invoice_id as ns_invoice_id,
        ns_transaction_date,
        ns_account_number,
        ns_currency as ns_currency,
        journal_entry_id as ns_journal_entry_id,
        ns_usd_amount as ns_usd_amount_support,
        ns_lc_amount as ns_lc_amount_support,
        coalesce(ns_lc_amount_support, 0) as ns_lc_amount,
        coalesce(ns_usd_amount_support, 0) as ns_usd_amount
    from base_ns as b

    where not exists (
        select 1
        from joined_data as t
        where t.ns_journal_entry_id = b.journal_entry_id
    )
),

unioned_data as ( /* join all data */
    select * from joined_data
    union all
    select * from only_ns
),

unioned_data_joined as (
    select
        ud.*,
        ps.invoice_id is not null as is_parent_invoice,
        coalesce(ps.status, ci.status) as status
    from unioned_data as ud
        left join {{ ref('int_payment_statements') }} as ps
            on ud.ns_invoice_id = ps.invoice_id
        left join {{ ref('int_child_invoices') }} as ci
            on ud.ns_invoice_id = ci.invoice_id
),

final as ( /* add categorical fields and booleans descriptions */
    select
    -- IDs
        {{ dbt_utils.generate_surrogate_key(['invoice_id', 'ns_journal_entry_id', 'contract_id', 'ns_transaction_id', 'ns_account_number']) }}
            as unique_key,
        invoice_id,
        ns_invoice_id,
        ns_journal_entry_id,
        contract_id,
        ns_account_number,
        ns_transaction_id,

        -- Strings
        case
            when invoice_id is not null and ns_transaction_id is not null then 'both'
            when invoice_id is not null and ns_transaction_id is null then 'deposit'
            when invoice_id is null and ns_transaction_id is not null then 'netsuite'
        end as source,
        type,
        transaction_type,
        deposit_currency,
        payment_currency,
        ns_currency,
        -- fullname,

        -- Numerics
        lc_amount,
        usd_amount,
        ns_lc_amount,
        ns_usd_amount,
        coalesce(lc_amount, 0) - coalesce(ns_lc_amount, 0) as diff_lc,
        coalesce(usd_amount, 0) - coalesce(ns_usd_amount, 0) as diff_usd,

        -- Booleans
        coalesce(abs(lc_amount - ns_lc_amount) < 5, false) as close_match,
        coalesce(transacted_date::date = ns_transaction_date::date, false) as is_deposit_date_match,
        coalesce(date_trunc(month, transacted_date) = date_trunc(month, ns_transaction_date), false) as is_deposit_year_month_match,
        abs(diff_lc) <= 1 as is_lc_amount_approximate_match,
        abs(diff_usd) <= 5 as is_usd_amount_approximate_match,
        coalesce(deposit_currency = ns_currency, false) as is_currency_match,
        -- match cases
        case
            when source = 'deposit' then 'Case 07: deposit only'
            when source = 'netsuite' and ns_invoice_id is null then 'Case 09: netsuite only - without invoice_id'
            when source = 'netsuite' and is_parent_invoice = true then 'Case 10: netsuite only - ns input is parent invoice'
            when source = 'netsuite' and status not in ('paid', 'processing') then 'Case 11: netsuite only - not paid invoice'
            when source = 'netsuite' then 'Case 08: netsuite only'
            when is_deposit_date_match = true and is_usd_amount_approximate_match = true then 'Case 01: date match, USD amount match'
            when is_deposit_date_match = true and is_lc_amount_approximate_match = true then 'Case 02: date match, LC amount match'
            when is_deposit_date_match = true then 'Case 03: date match, amount mismatch'
            when is_deposit_date_match = false and is_usd_amount_approximate_match = true then 'Case 04: date mismatch, USD amount match'
            when is_deposit_date_match = false and is_lc_amount_approximate_match = true then 'Case 05: date mismatch, LC amount match'
            when
                is_deposit_date_match = false and is_usd_amount_approximate_match = false and is_lc_amount_approximate_match = false
                then 'Case 06: date mismatch, amount mismatch'
            else 'Case 99: other'
        end as match_case_description,
        count(*) over (partition by invoice_id) > 1 as is_dup_invoice,
        count(*) over (partition by ns_journal_entry_id) > 1 as is_dup_ns_je,

        -- Dates
        transacted_date,
        ns_transaction_date

        -- Timestamps

        -- Semi-structured data
    from unioned_data_joined
)

select *
from final
