-- int_netsuite_reconciliation_revenue_parent_invoices

{{
  config(
    materialized = 'table',
    schema = 'fintech',
    tags = ['hourly']
  )
}}

with int_fintech_parent_invoices as (
    select *
    from {{ ref('int_fintech_parent_invoices') }}
),

int_fintech_refund_payin as (
    select *
    from {{ ref('int_fintech_refund_payin') }}
),

dim_invoices as (
    {{ dbt_utils.union_relations([
        ref('int_child_invoices'),
        ref('int_credit_notes'),
        ref('int_payment_statements'),
        ref('int_refund_statements')
    ]) }}
),

int_treasury_reconciliations as (
    select *
    from {{ ref('int_treasury_reconciliations') }}
),

int_reconciliation_invoices as (
    select *
    from {{ ref('int_reconciliation_invoices') }}
),

int_netsuite_transaction_lines as (
    select *
    from {{ ref('int_netsuite_transaction_lines') }}
    where
        reversal_date is null
        and account_number in ('400015', '400014', '400013', '400081')
),

int_reconciliation_invoices_joined as (
    select
        i.reconciliation_id,
        i.invoice_id,
        p.client_payment_invoice_type,
        case
            when
                p.client_payment_invoice_type like ('%one invoice many transactions%')
                or p.client_payment_invoice_type like ('%many invoices many transaction%') then 3
            when p.client_payment_invoice_type like ('%many invoices one transaction%') then 2
            else 1
        end as invoice_type_category
    from int_reconciliation_invoices as i
        left join int_fintech_parent_invoices as p
            on i.invoice_id = p.invoice_id
),

int_reconciliation_invoices_joined_bool as (
    select
        reconciliation_id,
        count(distinct invoice_type_category) > 1 as has_multiple_invoice_type
    from int_reconciliation_invoices_joined
    group by all
),

int_reconciliation_invoices_relationship_count as ( /*boolean to flag if invoice_id has reconciliation with more than one client_payment_invoice_type */
    select
        ij.invoice_id,
        max(ib.has_multiple_invoice_type) as has_multiple_invoice_type
    from int_reconciliation_invoices_joined as ij
        left join int_reconciliation_invoices_joined_bool as ib
            on ij.reconciliation_id = ib.reconciliation_id
    group by all
),

int_fintech_parent_invoices_filtered as ( /*payment statements fields excluding duplicates in the model */
    select
        p.invoice_id,
        p.paid_at,
        'payin' as source,
        p.reconciliation_id,
        p.fintech_invoice_payment_status,
        p.client_payment_invoice_type,
        p.status as invoice_status,

        p.fx_payin_spread_usd + coalesce(p.fintech_fx_shield_revenue_usd, 0) as fx_payin_spread_usd,
        p.parent_child_amount_diff_usd,
        p.payin_provider_fixed_revenue_usd,
        p.provider_variable_revenue_usd,
        p.payment_fees_revenue_usd,
        p.service_fees_revenue_usd,
        p.fx_payin_spread,
        p.payin_provider_fixed_revenue,
        p.provider_variable_revenue,
        p.payment_fees_revenue,
        p.service_fees_revenue,
        p.fintech_revenue,
        p.fintech_revenue_usd,
        coalesce(r.has_multiple_invoice_type, false) as has_multiple_invoice_type
    from int_fintech_parent_invoices as p
        left join int_reconciliation_invoices_relationship_count as r
            on p.invoice_id = r.invoice_id
    where p.unique_invoice_filter = true
),

int_fintech_refund_payin_preunion as (
    select
        r.invoice_id,
        r.paid_at,
        'refund' as source,
        r.reconciliation_id,
        'refund' as fintech_invoice_payment_status,
        'one invoice one transaction' as client_payment_invoice_type,
        r.status as invoice_status,

        r.fx_payin_spread_usd as fx_payin_spread_usd,
        r.fintech_revenue_reconciliation_usd as parent_child_amount_diff_usd,
        0 as payin_provider_fixed_revenue_usd,
        0 as provider_variable_revenue_usd,
        0 as payment_fees_revenue_usd,
        0 as service_fees_revenue_usd,
        r.fx_payin_spread as fx_payin_spread,
        0 as payin_provider_fixed_revenue,
        0 as provider_variable_revenue,
        0 as payment_fees_revenue,
        0 as service_fees_revenue,

        r.fintech_revenue,
        r.fintech_revenue_usd,
        false as has_multiple_invoice_type

    from int_fintech_refund_payin as r
    qualify
        row_number() over (partition by r.invoice_id order by r.paid_at desc) = 1
),

payin_union as ( /*all paid, processing and refunded invoices */
    select * from int_fintech_parent_invoices_filtered
    union all
    select * from int_fintech_refund_payin_preunion
),

payin_union_many_transactions as (/*list all many transactions invoices */
    select *
    from payin_union
    where
        client_payment_invoice_type like ('%one invoice many transactions%')
        or client_payment_invoice_type like ('%many invoices many transaction%')
),

base_ns_per_reconciliation as (
    select
        i.reconciliation_id,
        to_array(i.reconciliation_id) as reconciliation_id_array,
        to_array(i.invoice_id)[0] as invoice_id,
        to_array(i.invoice_id) as invoice_id_array,
        to_array(di.status)[0] as invoice_status,
        i.journal_entry_id as ns_journal_entry_id,
        i.account_number as ns_account_number,
        i.external_id_prefix,
        i.account_description,
        i.account_name,
        i.account_type,

        sum(i.lc_amount) as ns_lc_amount,
        sum(i.usd_amount) as ns_usd_amount,

        i.transaction_date as paid_at,
        i.transaction_date as ns_transaction_date,
        i.posting_date as ns_posting_date
    from int_netsuite_transaction_lines as i
        left join dim_invoices as di
            on i.invoice_id = di.invoice_id
    group by all
),

base_ns_per_invoice as (
    select
        i.invoice_id,
        i.account_number as ns_account_number,
        i.account_description,
        i.account_name,
        i.account_type,

        array_agg(distinct i.reconciliation_id)[0] as reconciliation_id,
        array_agg(distinct i.reconciliation_id) as reconciliation_id_array,
        array_agg(distinct i.journal_entry_id) as ns_journal_entry_id_array,
        array_agg(distinct i.journal_entry_id)[0] as ns_journal_entry_id,
        array_agg(distinct i.external_id_prefix)[0] as external_id_prefix,

        sum(i.lc_amount) as ns_lc_amount,
        sum(i.usd_amount) as ns_usd_amount,
        array_agg(distinct i.transaction_date)[0] as paid_at,
        array_agg(distinct i.transaction_date)[0] as ns_transaction_date,
        array_agg(distinct i.posting_date)[0] as ns_posting_date

    from int_netsuite_transaction_lines as i
    group by all
),

base_rec_invoice as ( /* aggregate invoice fields per reconciliation_id */
    select
        i.reconciliation_id,
        array_agg(distinct i.invoice_id)[0] as invoice_id,
        array_agg(distinct i.invoice_id)[0] as invoice_id_array,
        array_agg(distinct fi.status)[0] as invoice_status,
        array_agg(i.transaction_created_at) within group (
            order by i.direction asc, i.transaction_created_at desc
        )[0]::string as tms_transaction_created_at

    from int_reconciliation_invoices as i
        left join dim_invoices as fi
            on i.invoice_id = fi.invoice_id
    group by all
),

payin_union_one_invoice_one_transaction_with_ns as ( /* join one invoice one transaction with ns*/
    select
        case
            when p.reconciliation_id is not null and coalesce(b0.reconciliation_id, b1.reconciliation_id) is not null then 'both'
            when p.invoice_id is not null and coalesce(b0.invoice_id, b1.invoice_id) is not null then 'both'
            when p.reconciliation_id is not null and coalesce(b0.invoice_id, b1.invoice_id) is null then 'pay-in'
            when p.invoice_id is not null and coalesce(b0.reconciliation_id, b1.reconciliation_id) is null then 'pay-in'
            else 'netsuite'
        end as source,
        to_array(p.invoice_id) as invoice_id_array,
        p.invoice_id as invoice_id,
        to_array(p.invoice_status)[0] as invoice_status,
        coalesce(b0.ns_journal_entry_id, b1.ns_journal_entry_id) as ns_journal_entry_id,
        coalesce(b0.reconciliation_id_array, b1.reconciliation_id_array) as reconciliation_id_array,
        coalesce(b0.reconciliation_id::string, b1.reconciliation_id) as reconciliation_id,
        coalesce(b0.external_id_prefix, b1.external_id_prefix) as external_id_prefix,
        coalesce(b0.ns_account_number, b1.ns_account_number) as ns_account_number,
        coalesce(b0.account_name, b1.account_name) as account_name,
        coalesce(b0.account_description, b1.account_description) as account_description,
        p.fintech_invoice_payment_status,
        p.client_payment_invoice_type,
        p.fx_payin_spread,
        p.parent_child_amount_diff_usd,
        p.payin_provider_fixed_revenue,
        p.provider_variable_revenue,
        p.payment_fees_revenue,
        p.service_fees_revenue,
        coalesce(b0.ns_lc_amount, b1.ns_lc_amount) as ns_lc_amount,
        coalesce(b0.ns_usd_amount, b1.ns_usd_amount) as ns_usd_amount,
        p.fintech_revenue,
        p.fintech_revenue_usd,
        p.fx_payin_spread_usd,
        p.payin_provider_fixed_revenue_usd,
        p.provider_variable_revenue_usd,
        p.payment_fees_revenue_usd,
        p.service_fees_revenue_usd,
        p.has_multiple_invoice_type,
        p.paid_at as invoice_paid_at,
        coalesce(b0.ns_transaction_date, b1.ns_transaction_date) as ns_transaction_date,
        coalesce(b0.ns_posting_date, b1.ns_posting_date) as ns_posting_date
    from payin_union as p
        left join base_ns_per_invoice as b0
            on p.invoice_id = b0.invoice_id
        left join base_ns_per_reconciliation as b1
            on
                p.reconciliation_id = b1.reconciliation_id
                and b0.invoice_id is null /* try join with invoice and reconciliation, prioritizing the invoice_id */
    where
        p.client_payment_invoice_type like ('%one invoice one transaction%')
        or p.client_payment_invoice_type like ('not paired tms transaction')
        or p.client_payment_invoice_type is null
),

payin_union_many_invoices_one_transaction as ( /*list all many invoices one transaction*/
    select
        p.reconciliation_id,
        p.client_payment_invoice_type,
        p.source,
        any_value(p.fintech_invoice_payment_status) as fintech_invoice_payment_status,
        array_agg(p.invoice_id) as invoice_id_array,
        array_agg(p.invoice_id)[0] as invoice_id,
        array_agg(p.invoice_status)[0] as invoice_status,
        max(p.paid_at) as paid_at,
        sum(p.fx_payin_spread) as fx_payin_spread,
        sum(p.parent_child_amount_diff_usd) as parent_child_amount_diff_usd,
        sum(p.payin_provider_fixed_revenue) as payin_provider_fixed_revenue,
        sum(p.provider_variable_revenue) as provider_variable_revenue,
        sum(p.payment_fees_revenue) as payment_fees_revenue,
        sum(p.service_fees_revenue) as service_fees_revenue,

        sum(p.fintech_revenue) as fintech_revenue,
        sum(p.fintech_revenue_usd) as fintech_revenue_usd,
        sum(p.fx_payin_spread_usd) as fx_payin_spread_usd,
        sum(p.payin_provider_fixed_revenue_usd) as payin_provider_fixed_revenue_usd,
        sum(p.provider_variable_revenue_usd) as provider_variable_revenue_usd,
        sum(p.payment_fees_revenue_usd) as payment_fees_revenue_usd,
        sum(p.service_fees_revenue_usd) as service_fees_revenue_usd,
        max(p.has_multiple_invoice_type) as has_multiple_invoice_type
    from payin_union as p
    where
        p.client_payment_invoice_type like ('%many invoices one transaction%')
    group by all
),

payin_union_many_invoices_one_transaction_with_ns as ( /* join many invoices one transaction with ns*/
    select
        case
            when p.reconciliation_id is not null and b.reconciliation_id is not null then 'both'
            when p.reconciliation_id is not null and b.reconciliation_id is null then 'pay-in'
            else 'netsuite'
        end as source,
        p.invoice_id_array,
        p.invoice_id,
        p.invoice_status,
        b.ns_journal_entry_id,
        b.reconciliation_id_array,
        p.reconciliation_id,
        b.external_id_prefix,
        b.ns_account_number,
        b.account_name,
        b.account_description,
        p.fintech_invoice_payment_status,
        p.client_payment_invoice_type,
        p.fx_payin_spread,
        p.parent_child_amount_diff_usd,
        p.payin_provider_fixed_revenue,
        p.provider_variable_revenue,
        p.payment_fees_revenue,
        p.service_fees_revenue,
        b.ns_lc_amount,
        b.ns_usd_amount,
        p.fintech_revenue,
        p.fintech_revenue_usd,
        p.fx_payin_spread_usd,
        p.payin_provider_fixed_revenue_usd,
        p.provider_variable_revenue_usd,
        p.payment_fees_revenue_usd,
        p.service_fees_revenue_usd,
        p.has_multiple_invoice_type,
        p.paid_at as invoice_paid_at,
        b.ns_transaction_date,
        b.ns_posting_date
    from payin_union_many_invoices_one_transaction as p
        left join base_ns_per_reconciliation as b
            on p.reconciliation_id = b.reconciliation_id
),

payin_union_many_transactions_with_ns as (/* join many transactions invoices with ns*/
    select
        case
            when p.invoice_id is not null and b.invoice_id is not null then 'both'
            when p.invoice_id is not null and b.invoice_id is null then 'pay-in'
            else 'netsuite'
        end as source,
        to_array(p.invoice_id) as invoice_id_array,
        p.invoice_id as invoice_id,
        to_array(p.invoice_status)[0] as invoice_status,
        b.ns_journal_entry_id,
        b.reconciliation_id_array,
        p.reconciliation_id,
        b.external_id_prefix,
        b.ns_account_number,
        b.account_name,
        b.account_description,
        p.fintech_invoice_payment_status,
        p.client_payment_invoice_type,
        p.fx_payin_spread,
        p.parent_child_amount_diff_usd,
        p.payin_provider_fixed_revenue,
        p.provider_variable_revenue,
        p.payment_fees_revenue,
        p.service_fees_revenue,
        b.ns_lc_amount,
        b.ns_usd_amount,
        p.fintech_revenue,
        p.fintech_revenue_usd,
        p.fx_payin_spread_usd,
        p.payin_provider_fixed_revenue_usd,
        p.provider_variable_revenue_usd,
        p.payment_fees_revenue_usd,
        p.service_fees_revenue_usd,
        p.has_multiple_invoice_type,
        p.paid_at as invoice_paid_at,
        b.ns_transaction_date,
        b.ns_posting_date
    from payin_union_many_transactions as p
        left join base_ns_per_invoice as b
            on p.invoice_id = b.invoice_id
),

union_payin_invoices_with_ns as (
    select * from payin_union_one_invoice_one_transaction_with_ns
    union all
    select * from payin_union_many_invoices_one_transaction_with_ns
    union all
    select * from payin_union_many_transactions_with_ns
),

ns_not_in_payin as ( /* list all je that are ns only*/
    select
        'netsuite' as source,
        b.invoice_id_array,
        b.invoice_id,
        b.invoice_status,
        b.ns_journal_entry_id,
        to_array(b.reconciliation_id) as reconciliation_id_array,
        b.reconciliation_id,
        b.external_id_prefix,
        b.ns_account_number,
        b.account_name,
        b.account_description,
        p.fintech_invoice_payment_status,
        p.client_payment_invoice_type,
        p.fx_payin_spread,
        p.parent_child_amount_diff_usd,
        p.payin_provider_fixed_revenue,
        p.provider_variable_revenue,
        p.payment_fees_revenue,
        p.service_fees_revenue,
        b.ns_lc_amount,
        b.ns_usd_amount,
        p.fintech_revenue,
        p.fintech_revenue_usd,
        p.fx_payin_spread_usd,
        p.payin_provider_fixed_revenue_usd,
        p.provider_variable_revenue_usd,
        p.payment_fees_revenue_usd,
        p.service_fees_revenue_usd,
        p.has_multiple_invoice_type,
        p.invoice_paid_at,
        b.ns_transaction_date,
        b.ns_posting_date
    from base_ns_per_reconciliation as b
        left join payin_union_many_invoices_one_transaction_with_ns as p
            on b.reconciliation_id = p.reconciliation_id
        left join payin_union_many_transactions_with_ns as i1
            on b.invoice_id = i1.invoice_id
        left join payin_union_one_invoice_one_transaction_with_ns as i2
            on b.invoice_id = i2.invoice_id
    where
        p.reconciliation_id is null
        and i1.invoice_id is null
        and i2.invoice_id is null
),

union_all_invoices_transactions_ns as (
    select * from union_payin_invoices_with_ns
    union all
    select * from ns_not_in_payin
),

union_all_invoices_transactions_ns_joined as (
    select
        -- IDs
        round(coalesce(b.reconciliation_id, r.reconciliation_id), 0) as reconciliation_id,
        b.ns_journal_entry_id,
        b.invoice_id,
        b.ns_account_number,
        -- Strings
        b.external_id_prefix,
        b.source,
        b.account_name as ns_account_name,
        b.account_description as ns_account_description,
        b.fintech_invoice_payment_status,
        b.client_payment_invoice_type,
        case
            when b.ns_account_number = 400015 then 'fx_payin_spread'
            when b.ns_account_number = 400013 then 'payin_provider_fixed_revenue'
            when b.ns_account_number = 400014 then 'provider_variable_revenue'
            when b.ns_account_number = 400053 then 'payment_fees_revenue'
            when b.ns_account_number = 400081 then 'service_fees_revenue'
            else 'not linked - fintech_revenue'
        end as payin_rev_stream,
        -- Numerics
        case
            when b.ns_account_number = 400015 then coalesce(b.fx_payin_spread, 0)
            when b.ns_account_number = 400013 then coalesce(b.payin_provider_fixed_revenue, 0)
            when b.ns_account_number = 400014 then coalesce(b.provider_variable_revenue, 0)
            when b.ns_account_number = 400053 then coalesce(b.payment_fees_revenue, 0)
            when b.ns_account_number = 400081 then coalesce(b.service_fees_revenue, 0)
            when b.ns_account_number = 400017 then coalesce(b.payin_provider_fixed_revenue, 0)
            else b.fintech_revenue
        end as payin_rev_amount_lc,
        b.ns_lc_amount as ns_lc_amount,
        round(coalesce(payin_rev_amount_lc, 0) - coalesce(b.ns_lc_amount, 0), 1) as diff_lc,
        round(case
            when b.ns_account_number = 400015 then coalesce(b.fx_payin_spread_usd, 0)
            when b.ns_account_number = 400013 then coalesce(b.payin_provider_fixed_revenue_usd, 0)
            when b.ns_account_number = 400014 then coalesce(b.provider_variable_revenue_usd, 0)
            when b.ns_account_number = 400053 then coalesce(b.payment_fees_revenue_usd, 0)
            when b.ns_account_number = 400081 then coalesce(b.service_fees_revenue_usd, 0)
            when b.ns_account_number = 400017 then coalesce(b.payin_provider_fixed_revenue_usd, 0)
            else b.fintech_revenue_usd
        end, 2) as payin_rev_amount_usd,
        b.ns_usd_amount as ns_usd_amount,
        round(coalesce(payin_rev_amount_usd, 0) - coalesce(b.ns_usd_amount, 0), 1) as diff_usd,
        round(b.fintech_revenue_usd, 2) as fintech_revenue_usd,
        b.parent_child_amount_diff_usd,
        -- Booleans
        ftr.reconciliation_id is not null as reconciliation_exists_in_tms,
        coalesce(abs(diff_usd) < 1, false) as is_amount_consistent_usd,
        coalesce(abs(diff_usd) < 5, false) as is_amount_close_match_usd,
        coalesce(abs(diff_lc) < 1, false) as is_amount_consistent_lc,
        coalesce(abs(diff_lc) < 5, false) as is_amount_close_match_lc,
        b.has_multiple_invoice_type,
        b.reconciliation_id is null as has_null_ns_reconciliation_id,
        b.reconciliation_id is not null as has_ns_reconciliation_id,
        has_ns_reconciliation_id = true and ftr.reconciliation_id is null as has_deleted_ns_reconciliation_id,
        has_ns_reconciliation_id = true
        and ftr.deel_platform_type not in ('Invoice', 'InvoicePaymentTransaction') as has_invalid_deel_platform_type_reconciliation,
        coalesce(abs(b.parent_child_amount_diff_usd) <= 1, false) as is_platform_amount_consistent,
        -- Dates
        -- Timestamps
        b.invoice_paid_at,
        b.ns_transaction_date,
        b.ns_posting_date,
        r.tms_transaction_created_at,

        -- Semi-structured data
        coalesce(b.invoice_id_array, to_array(r.invoice_id)) as invoice_id_array,
        coalesce(b.invoice_status, r.invoice_status) as invoice_status,
        b.reconciliation_id_array
    from union_all_invoices_transactions_ns as b
        left join base_rec_invoice as r
            on b.reconciliation_id = r.reconciliation_id
        left join int_treasury_reconciliations as ftr
            on b.reconciliation_id = ftr.reconciliation_id
        left join dim_invoices as di
            on b.invoice_id = di.invoice_id
),

final as (
    select
        -- IDs
        /*journal entry is necessary because there are old JE without reconciliation_id and invoice_id*/
        {{ dbt_utils.generate_surrogate_key([
            'reconciliation_id',
            'invoice_id',
            'ns_account_number',
            'ns_journal_entry_id'
        ]) }} as unique_key,
        reconciliation_id,
        ns_journal_entry_id,
        ns_account_number,
        invoice_id,
        -- Strings
        external_id_prefix,
        source,
        case
            when source = 'pay-in' then 'Case 07: pay-in only'
            when source = 'netsuite' and invoice_status not in ('paid', 'processing') then 'Case 09.1: netsuite only - not paid invoice'
            when source = 'netsuite' and has_null_ns_reconciliation_id then 'Case 09.1: netsuite only - without NS reconciliation_id'
            when source = 'netsuite' and has_deleted_ns_reconciliation_id then 'Case 09.2: netsuite only - NS reconciliation does not exist in TMS'
            when
                source = 'netsuite' and has_invalid_deel_platform_type_reconciliation
                then 'Case 09.3: netsuite only - NS reconciliation has invalid deel_platform_type'
            when source = 'netsuite' and has_ns_reconciliation_id then 'Case 09.4: netsuite only - has valid NS reconciliation_id'
            when source = 'netsuite' then 'Case 09: netsuite only'
            when is_amount_consistent_lc = true then 'Case 01: LC amount match'
            when is_amount_consistent_usd = true then 'Case 02: USD amount match'
            when is_amount_close_match_lc = true then 'Case 03: LC close match'
            when is_amount_close_match_usd = true then 'Case 04: USD close match'
            when
                is_amount_close_match_usd = false
                and (client_payment_invoice_type = 'not paired tms transaction' or client_payment_invoice_type is null)
                then 'Case 06.1: amount mismatch - payin not paired tms transaction'
            when is_amount_close_match_usd = false and is_platform_amount_consistent = true then 'Case 06.2: amount mismatch - likely NS issue'
            when is_amount_close_match_usd = false and is_platform_amount_consistent = false then 'Case 06.3: amount mismatch - likely revenue issue'

            else 'Case 99: other'
        end as match_case_description,
        ns_account_name,
        ns_account_description,
        fintech_invoice_payment_status,
        client_payment_invoice_type,
        payin_rev_stream,
        invoice_status,
        -- Numerics
        payin_rev_amount_lc,
        ns_lc_amount,
        diff_lc,
        payin_rev_amount_usd,
        ns_usd_amount,
        diff_usd,
        fintech_revenue_usd,
        parent_child_amount_diff_usd,
        -- Booleans
        reconciliation_exists_in_tms,
        is_amount_consistent_usd,
        is_amount_close_match_usd,
        is_amount_consistent_lc,
        is_amount_close_match_lc,
        has_multiple_invoice_type,
        -- Dates
        -- Timestamps
        invoice_paid_at,
        ns_transaction_date,
        tms_transaction_created_at,
        ns_posting_date,
        -- Semi-structured data
        invoice_id_array,
        reconciliation_id_array
    from union_all_invoices_transactions_ns_joined
)

select *
from final
