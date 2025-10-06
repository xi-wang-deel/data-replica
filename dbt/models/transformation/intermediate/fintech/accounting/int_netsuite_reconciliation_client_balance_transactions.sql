-- int_netsuite_reconciliation_client_balance_transactions

{{
  config(
    materialized = 'table',
    schema = 'fintech',
    unique_key = 'unique_key',
    tags = ['hourly']
  )
}}

with load_netsuite as (
    select
        *,
        usd_amount > 0 as is_credit
    from {{ ref('int_netsuite_transaction_lines') }}
    where
        account_number in ('260115')
        and reversal_date is null
        and transaction_id is not null
),

int_payment_statements as (
    select *
    from {{ ref('int_payment_statements') }}
),

int_child_invoices as (
    select *
    from {{ ref('int_child_invoices') }}
),

int_fintech_parent_invoices as (
    select *
    from {{ ref('int_fintech_parent_invoices') }}
    where
        unique_invoice_filter = true
),

fintech_payout_failed_and_returned as (
    select distinct reconciliation_id_payout as reconciliation_id
    from {{ ref('int_fintech_payout_failed_and_returned') }}

    union all

    select distinct reconciliation_id_return as reconciliation_id
    from {{ ref('int_fintech_payout_failed_and_returned') }}
),

load_client_balance_transactions_reconciliation as (
    select
        ct.*,
        ct.amount as amount_lc,
        ftt.reconciliation_id,
        ci.parent_invoice_id,
        ct.amount > 0 as is_credit
    from {{ ref('int_client_balance_transactions_reconciliation') }} as ct
        left join {{ ref('int_treasury_transactions') }} as ftt
            on ct.financial_transaction_id = ftt.financial_transaction_id
        left join int_child_invoices as ci
            on
                ct.adjusted_item_id = ci.invoice_id
                and ct.adjusted_type in ('EOR_FUNDING_PAY_IN', 'ONE_OFF_FUNDING', 'EOR_FUNDING_TO_GB_TRANSFER')
    where
        ct.type not in ('EOR_FUNDING_PAY_IN', 'EOR_FUNDING_PAY_OUT')
        or ct.type is null
),

child_invoices_items_from_client_balance as (
    select distinct item_id
    from load_client_balance_transactions_reconciliation
    where
        join_type = 'fintech_child_invoices'
),

load_netsuite_enriched as (
    select
        ns.* exclude (invoice_id),
        ci.item_id is not null as is_cb_child_invoice,
        case
        /*if the transaction_line_invoice_id exists using the fintech_child_invoice, the join should be on child_invoice */
            when is_cb_child_invoice then ns.transaction_line_invoice_id::number(38, 0)
            else ns.invoice_id
        end as invoice_id

    from load_netsuite as ns
        left join child_invoices_items_from_client_balance as ci
            on try_to_number(ns.transaction_line_invoice_id) = ci.item_id
),

int_treasury_reconciliations as (
    select
        itr.reconciliation_id,
        itr.explanation as tms_explanation,
        itr.receiver_id as tms_receiver_id,
        itr.sender_id as tms_sender_id,
        array_agg(distinct itt.financial_transaction_id) as tms_financial_transaction_id_array
    from {{ ref('int_treasury_reconciliations') }} as itr
        left join {{ ref('int_treasury_transactions') }} as itt
            on itr.reconciliation_id = itt.reconciliation_id
    group by all
),

/* the join with NS can happen using 4 different IDs: item_id, client_balance_transaction_id, tms_reconciliation_id, parent_invoice_id */
client_balance_transactions_reconciliation__item_id as (
    select
        item_id,
        is_credit,
        array_agg(distinct client_balance_transaction_id) as client_balance_transaction_id_array,
        array_agg(distinct client_balance_transaction_id)[0]::string as client_balance_transaction_id,
        array_agg(distinct organization_id) as organization_id_array,
        array_agg(distinct type) as type_array,
        type_array[0]::string as type,
        array_agg(distinct adjusted_type) as adjusted_type_array,
        max(is_amount_consistent_usd) as is_amount_usd_consistent,
        sum(amount) as amount_lc,
        sum(amount_usd) as amount_usd,
        max(created_at) as created_at,
        max(available_at) as available_at
    from load_client_balance_transactions_reconciliation
    where
        type in (
            'OVERPAYMENT',
            'PAYMENT',
            'EOR_FUNDING_PAY_OUT',
            'EOR_FUNDING_PAY_IN',
            'ONE_OFF_FUNDING',
            'REFUND',
            'DEPOSIT_REFUND',
            'MANUAL_ADJUSTMENT',
            'BALANCE_TRANSFER'
        )
    group by all
),

client_balance_transactions_reconciliation__id as (
    select
        client_balance_transaction_id,
        is_credit,
        array_agg(item_id)[0]::string as item_id,
        array_agg(organization_id) as organization_id_array,
        array_agg(distinct type) as type_array,
        type_array[0]::string as type,
        array_agg(distinct adjusted_type) as adjusted_type_array,
        max(is_amount_consistent_usd) as is_amount_usd_consistent,
        sum(amount) as amount_lc,
        sum(amount_usd) as amount_usd,
        max(created_at) as created_at,
        max(available_at) as available_at
    from load_client_balance_transactions_reconciliation
    group by all
),

client_balance_transactions_reconciliation__reconciliation_id as (
    select
        reconciliation_id,
        is_credit,
        array_agg(distinct client_balance_transaction_id) as client_balance_transaction_id_array,
        array_agg(distinct client_balance_transaction_id)[0]::string as client_balance_transaction_id,
        array_agg(distinct organization_id) as organization_id_array,
        array_agg(distinct type) as type_array,
        type_array[0]::string as type,
        array_agg(distinct adjusted_type) as adjusted_type_array,
        array_agg(item_id)[0]::string as item_id,
        max(is_amount_consistent_usd) as is_amount_usd_consistent,
        sum(amount) as amount_lc,
        sum(amount_usd) as amount_usd,
        max(created_at) as created_at,
        max(available_at) as available_at
    from load_client_balance_transactions_reconciliation
    group by all
),

/* from the NS side, the code also needs to be aggregate using the same ids */
netsuite_client_balance__invoice_id as (
    select
        invoice_id as ns_invoice_id,
        is_credit,
        is_cb_child_invoice,
        array_agg(distinct external_id_prefix)[0]::string as ns_external_id_prefix,
        array_agg(distinct journal_entry_id) as ns_journal_entry_id_array,
        array_agg(distinct reconciliation_id) as ns_reconciliation_id_array,
        array_agg(distinct transaction_id) as ns_transaction_id_array,
        array_agg(distinct transaction_memo) as ns_memo_array,

        sum(usd_amount) as ns_amount_usd,
        sum(lc_amount) as ns_amount_lc,
        min(transaction_date) as ns_transaction_date,
        min(posting_date) as ns_posting_date,
        min(reversal_date) as ns_reversal_date,
        array_agg(distinct posting_date::date) as ns_posting_date_array,
        max(is_ns_automated_creation) as ns_is_ns_automated_creation,
        array_agg(distinct created_by_email) as ns_created_by_email_array

    from load_netsuite_enriched
    group by all
),

netsuite_client_balance__external_id as (
    select
        external_id_suffix,
        array_agg(distinct invoice_id)[0]::string as ns_invoice_id,
        array_agg(distinct external_id_prefix)[0]::string as ns_external_id_prefix,
        array_agg(distinct journal_entry_id) as ns_journal_entry_id_array,
        array_agg(distinct reconciliation_id) as ns_reconciliation_id_array,
        array_agg(distinct transaction_id) as ns_transaction_id_array,
        array_agg(distinct transaction_memo) as ns_memo_array,
        sum(usd_amount) as ns_amount_usd,
        sum(lc_amount) as ns_amount_lc,
        min(transaction_date) as ns_transaction_date,
        min(posting_date) as ns_posting_date,
        min(reversal_date) as ns_reversal_date,
        array_agg(distinct posting_date::date) as ns_posting_date_array,
        max(is_ns_automated_creation) as ns_is_ns_automated_creation,
        array_agg(created_by_email) as ns_created_by_email_array

    from load_netsuite_enriched
    group by all
),

netsuite_client_balance__reconciliation_id as (
    select
        reconciliation_id,
        is_credit,
        array_agg(distinct invoice_id)[0]::string as ns_invoice_id,
        array_agg(distinct external_id_prefix)[0]::string as ns_external_id_prefix,
        array_agg(distinct journal_entry_id) as ns_journal_entry_id_array,
        array_agg(distinct reconciliation_id) as ns_reconciliation_id_array,
        array_agg(distinct transaction_id) as ns_transaction_id_array,
        array_agg(distinct transaction_memo) as ns_memo_array,
        sum(usd_amount) as ns_amount_usd,
        sum(lc_amount) as ns_amount_lc,
        min(transaction_date) as ns_transaction_date,
        min(posting_date) as ns_posting_date,
        min(reversal_date) as ns_reversal_date,
        array_agg(distinct posting_date::date) as ns_posting_date_array,
        max(is_ns_automated_creation) as ns_is_ns_automated_creation,
        array_agg(created_by_email) as ns_created_by_email_array
    from load_netsuite_enriched
    group by all
),

/* join platform and NS using the 3 ID. Will aggregate using an inner join and union all what's NS only and platform only */
joined_netsuite_platform__item_id as (
    select
        -- IDs
        round(p.item_id, 0) as item_id,
        round(ns.ns_invoice_id, 0) as ns_invoice_id,
        p.client_balance_transaction_id as client_balance_transaction_id,
        null as reconciliation_id,

        -- Strings
        'both' as source,
        ns.ns_external_id_prefix,
        iff(ns.is_cb_child_invoice, 'child_invoice_id', 'invoice_id') as join_type,
        -- Numerics
        p.amount_usd,
        p.amount_lc,
        ns.ns_amount_usd,
        ns.ns_amount_lc,
        round(p.amount_lc - coalesce(ns.ns_amount_lc, 0), 2) as diff_lc,
        round(p.amount_usd - coalesce(ns.ns_amount_usd, 0), 2) as diff_usd,

        -- Booleans
        coalesce(abs(diff_usd) <= 15, false) as is_amount_consistent,
        p.is_amount_usd_consistent as platform_is_amount_usd_consistent,
        ns.ns_is_ns_automated_creation,
        -- Dates
        ns.ns_transaction_date,
        ns.ns_posting_date,
        -- Timestamps
        p.created_at,
        p.available_at,

        -- Semi-structured data
        p.type_array,
        p.adjusted_type_array,
        p.client_balance_transaction_id_array,
        p.organization_id_array,
        ns.ns_journal_entry_id_array,
        ns.ns_reconciliation_id_array,
        ns.ns_transaction_id_array,
        ns.ns_posting_date_array,
        ns.ns_created_by_email_array,
        ns.ns_memo_array

    from client_balance_transactions_reconciliation__item_id as p
        inner join netsuite_client_balance__invoice_id as ns
            on
                try_to_number(ns.ns_invoice_id) = p.item_id
                and p.is_credit = ns.is_credit
    where
        ns.ns_external_id_prefix not in ('CLIENT_BALANCE_ALLOCATION', 'CLIENT_BALANCE_APPLIED_ON_WITHDRAWAL')
        or (ns.ns_external_id_prefix is null and p.type in ('BALANCE_TRANSFER', 'ONE_OFF_FUNDING')) --manual transactions
),

list_joined_netsuite_platform__item_id as ( /* list all client_balance_transaction with a join with NS */
    select distinct f.value::string as client_balance_transaction_id
    from joined_netsuite_platform__item_id as u,
        lateral flatten(input => u.client_balance_transaction_id_array) as f
),

joined_netsuite_platform__client_balance_id as (
    select
        -- IDs
        round(p.item_id, 0) as item_id,
        round(ns.ns_invoice_id, 0) as ns_invoice_id,
        p.client_balance_transaction_id,
        null as reconciliation_id,

        -- Strings
        'both' as source,
        ns.ns_external_id_prefix,
        'client_balance_transaction_id' as join_type,
        -- Numerics
        p.amount_usd,
        p.amount_lc,
        ns.ns_amount_usd,
        ns.ns_amount_lc,
        round(p.amount_lc - coalesce(ns.ns_amount_lc, 0), 2) as diff_lc,
        round(p.amount_usd - coalesce(ns.ns_amount_usd, 0), 2) as diff_usd,

        -- Booleans
        coalesce(abs(diff_usd) <= 15, false) as is_amount_consistent,
        p.is_amount_usd_consistent as platform_is_amount_usd_consistent,
        ns.ns_is_ns_automated_creation,
        -- Dates
        ns.ns_transaction_date,
        ns.ns_posting_date,
        -- Timestamps
        p.created_at,
        p.available_at,

        -- Semi-structured data
        p.type_array,
        p.adjusted_type_array,
        to_array(p.client_balance_transaction_id) as client_balance_transaction_id_array,
        p.organization_id_array,
        ns.ns_journal_entry_id_array,
        ns.ns_reconciliation_id_array,
        ns.ns_transaction_id_array,
        ns.ns_posting_date_array,
        ns.ns_created_by_email_array,
        ns.ns_memo_array

    from client_balance_transactions_reconciliation__id as p
        inner join netsuite_client_balance__external_id as ns
            on try_to_number(ns.external_id_suffix) = p.client_balance_transaction_id
    where
        ns.ns_external_id_prefix in ('CLIENT_BALANCE_ALLOCATION', 'CLIENT_BALANCE_TRANSFER')
        and not exists ( /* not allow double join of the same client_balance_transaction_id */
            select 1
            from list_joined_netsuite_platform__item_id as j
            where
                p.client_balance_transaction_id = j.client_balance_transaction_id
        )
),

joined_netsuite_platform__tms_reconciliation_id as (
    select
        -- IDs
        round(p.item_id, 0) as item_id,
        round(ns.ns_invoice_id, 0) as ns_invoice_id,
        p.client_balance_transaction_id,
        p.reconciliation_id as reconciliation_id,

        -- Strings
        'both' as source,
        ns.ns_external_id_prefix,
        'reconciliation_id' as join_type,
        -- Numerics
        p.amount_usd,
        p.amount_lc,
        ns.ns_amount_usd,
        ns.ns_amount_lc,
        round(p.amount_lc - coalesce(ns.ns_amount_lc, 0), 2) as diff_lc,
        round(p.amount_usd - coalesce(ns.ns_amount_usd, 0), 2) as diff_usd,

        -- Booleans
        coalesce(abs(diff_usd) <= 15, false) as is_amount_consistent,
        p.is_amount_usd_consistent as platform_is_amount_usd_consistent,
        ns.ns_is_ns_automated_creation,
        -- Dates
        ns.ns_transaction_date,
        ns.ns_posting_date,
        -- Timestamps
        p.created_at,
        p.available_at,

        -- Semi-structured data
        p.type_array,
        p.adjusted_type_array,
        p.client_balance_transaction_id_array,
        p.organization_id_array,
        ns.ns_journal_entry_id_array,
        ns.ns_reconciliation_id_array,
        ns.ns_transaction_id_array,
        ns.ns_posting_date_array,
        ns.ns_created_by_email_array,
        ns.ns_memo_array

    from client_balance_transactions_reconciliation__reconciliation_id as p
        inner join netsuite_client_balance__reconciliation_id as ns
            on
                try_to_number(ns.reconciliation_id) = p.reconciliation_id
                and p.is_credit = ns.is_credit
    where
        ns.ns_external_id_prefix in ('CLIENT_BALANCE_APPLIED_ON_WITHDRAWAL')
),

union_all_joined_netsuite_platform_v1 as (
    select * from joined_netsuite_platform__item_id
    union all
    select * from joined_netsuite_platform__client_balance_id
    union all
    select * from joined_netsuite_platform__tms_reconciliation_id
),

/*
    for some ONE-OFF-FUNDING transactions the NS invoice_id is the parent_invoice_id
    this part will try to join using the parent_invoice_id
    excluding (NOT EXIST) all client_balance_transaction_id and ns_journal_entry_id that were already used in the reconciliation above
*/
list_union_all_joined_netsuite_platform_v1__client_balance_transaction_id as ( -- list all used client_balance_transaction_id
    select distinct f.value::string as client_balance_transaction_id
    from union_all_joined_netsuite_platform_v1 as u,
        lateral flatten(input => u.client_balance_transaction_id_array) as f
),

list_union_all_joined_netsuite_platform_v1__ns_journal_entry_id as ( -- list all used ns_journal_entry_id
    select distinct f.value::string as ns_journal_entry_id
    from union_all_joined_netsuite_platform_v1 as u,
        lateral flatten(input => u.ns_journal_entry_id_array) as f
),

client_balance_transactions_reconciliation__parent_invoice_id as ( -- aggregate per parent_invoice_id, excluding used client_balance_transaction_id
    select
        parent_invoice_id,
        array_agg(distinct client_balance_transaction_id) as client_balance_transaction_id_array,
        array_agg(distinct client_balance_transaction_id)[0]::string as client_balance_transaction_id,
        array_agg(distinct organization_id) as organization_id_array,
        array_agg(distinct type) as type_array,
        type_array[0]::string as type,
        array_agg(distinct adjusted_type) as adjusted_type_array,
        array_agg(item_id)[0]::string as item_id,
        max(is_amount_consistent_usd) as is_amount_usd_consistent,
        sum(amount) as amount_lc,
        sum(amount_usd) as amount_usd,
        max(created_at) as created_at,
        max(available_at) as available_at
    from load_client_balance_transactions_reconciliation as ctr
    where
        type = 'ONE_OFF_FUNDING'
        and not exists ( /* not allow double join of the same client_balance_transaction_id */
            select 1
            from list_union_all_joined_netsuite_platform_v1__client_balance_transaction_id as j
            where
                ctr.client_balance_transaction_id = j.client_balance_transaction_id
        )
    group by all
),

netsuite_client_balance__parent_invoice_id as ( -- aggregate per invoice, excluding used ns_journal_entry_id
    select
        invoice_id as ns_invoice_id,
        array_agg(distinct external_id_prefix)[0]::string as ns_external_id_prefix,
        array_agg(distinct journal_entry_id) as ns_journal_entry_id_array,
        array_agg(distinct reconciliation_id) as ns_reconciliation_id_array,
        array_agg(distinct transaction_id) as ns_transaction_id_array,
        array_agg(distinct transaction_memo) as ns_memo_array,
        sum(usd_amount) as ns_amount_usd,
        sum(lc_amount) as ns_amount_lc,
        min(transaction_date) as ns_transaction_date,
        min(posting_date) as ns_posting_date,
        min(reversal_date) as ns_reversal_date,
        array_agg(distinct posting_date::date) as ns_posting_date_array,
        max(is_ns_automated_creation) as ns_is_ns_automated_creation,
        array_agg(distinct created_by_email) as ns_created_by_email_array

    from load_netsuite_enriched as ns
    where
        not exists ( /* not allow double join of the same client_balance_transaction_id */
            select 1
            from list_union_all_joined_netsuite_platform_v1__ns_journal_entry_id as j
            where
                ns.journal_entry_id = j.ns_journal_entry_id
        )
    group by all
),

joined_netsuite_platform__parent_invoice_id as ( -- join one-off-funding using the parent_invoice_id
    select
        -- IDs
        round(p.parent_invoice_id, 0) as item_id,
        round(ns.ns_invoice_id, 0) as ns_invoice_id,
        p.client_balance_transaction_id as client_balance_transaction_id,
        null as reconciliation_id,

        -- Strings
        'both' as source,
        ns.ns_external_id_prefix,
        'parent_invoice_id' as join_type,
        -- Numerics
        p.amount_usd,
        p.amount_lc,
        ns.ns_amount_usd,
        ns.ns_amount_lc,
        round(p.amount_lc - coalesce(ns.ns_amount_lc, 0), 2) as diff_lc,
        round(p.amount_usd - coalesce(ns.ns_amount_usd, 0), 2) as diff_usd,

        -- Booleans
        coalesce(abs(diff_usd) <= 15, false) as is_amount_consistent,
        p.is_amount_usd_consistent as platform_is_amount_usd_consistent,
        ns.ns_is_ns_automated_creation,
        -- Dates
        ns.ns_transaction_date,
        ns.ns_posting_date,
        -- Timestamps
        p.created_at,
        p.available_at,

        -- Semi-structured data
        p.type_array,
        p.adjusted_type_array,
        p.client_balance_transaction_id_array,
        p.organization_id_array,
        ns.ns_journal_entry_id_array,
        ns.ns_reconciliation_id_array,
        ns.ns_transaction_id_array,
        ns.ns_posting_date_array,
        ns.ns_created_by_email_array,
        ns.ns_memo_array

    from client_balance_transactions_reconciliation__parent_invoice_id as p
        inner join netsuite_client_balance__parent_invoice_id as ns
            on try_to_number(ns.ns_invoice_id) = p.parent_invoice_id
    where
        ns.ns_external_id_prefix in ('CLIENT_PAYMENT', 'CLIENT_PAYMENT_CASH')
        or ns.ns_external_id_prefix is null
),

union_all_joined_netsuite_platform as ( /* union all cases with NS platform join */
    select * from union_all_joined_netsuite_platform_v1
    union all
    select * from joined_netsuite_platform__parent_invoice_id
),

list_union_all_joined_netsuite_platform_with_pair as ( /* list all client_balance_transaction_id with a NS join */
    select
        f.value::string as client_balance_transaction_id,
        u.ns_journal_entry_id_array
    from union_all_joined_netsuite_platform as u,
        lateral flatten(input => u.client_balance_transaction_id_array) as f
),

platform_only as ( /* capture all client_balance_transaction_id that are platform only */
    select
        -- IDs
        round(p.item_id, 0) as item_id,
        null as ns_invoice_id,
        p.client_balance_transaction_id,
        p.reconciliation_id as reconciliation_id,

        -- Strings
        'platform_only' as source,
        null as ns_external_id_prefix,
        null as join_type,
        -- Numerics
        p.amount_usd,
        p.amount_lc,
        null as ns_amount_usd,
        null as ns_amount_lc,
        p.amount_lc as diff_lc,
        p.amount_usd as diff_usd,

        -- Booleans
        coalesce(abs(diff_usd) <= 15, false) as is_amount_consistent,
        p.is_amount_consistent_usd as platform_is_amount_usd_consistent,
        null as ns_is_ns_automated_creation,
        -- Dates
        null as ns_transaction_date,
        null as ns_posting_date,
        -- Timestamps
        p.created_at,
        p.available_at,

        -- Semi-structured data
        to_array(p.type) as type_array,
        to_array(p.adjusted_type) as adjusted_type_array,
        to_array(p.client_balance_transaction_id) as client_balance_transaction_id_array,
        to_array(p.organization_id) as organization_id_array,
        null as ns_journal_entry_id_array,
        null as ns_reconciliation_id_array,
        null as ns_transaction_id_array,
        null as ns_posting_date_array,
        null as ns_created_by_email_array,
        null as ns_memo_array

    from load_client_balance_transactions_reconciliation as p
    where
        not exists (
            select 1
            from list_union_all_joined_netsuite_platform_with_pair as np2
            where p.client_balance_transaction_id = np2.client_balance_transaction_id
        )
),

netsuite_transaction_in_platform as ( /* list all NS transactions with a join with platform */
    select f.value::string as ns_transaction_id
    from union_all_joined_netsuite_platform as u,
        lateral flatten(input => u.ns_transaction_id_array) as f
),

netsuite_only as (
    select
        -- IDs
        null as item_id,
        round(ns.invoice_id, 0) as ns_invoice_id,
        iff(ns.external_id_prefix in ('CLIENT_BALANCE_ALLOCATION'), ns.external_id_suffix, null) as client_balance_transaction_id,
        ns.reconciliation_id as reconciliation_id,

        -- Strings
        'netsuite_only' as source,
        ns.external_id_prefix as ns_external_id_prefix,
        null as join_type,
        -- Numerics
        null as amount_usd,
        null as amount_lc,
        sum(ns.usd_amount) as ns_amount_usd,
        sum(ns.lc_amount) as ns_amount_lc,
        coalesce(ns_amount_lc, 0) * -1 as diff_lc,
        coalesce(ns_amount_usd, 0) * -1 as diff_usd,

        -- Booleans
        null as is_amount_consistent,
        null as platform_is_amount_usd_consistent,
        is_ns_automated_creation as ns_is_ns_automated_creation,
        -- Dates
        ns.transaction_date as ns_transaction_date,
        ns.posting_date as ns_posting_date,
        -- Timestamps
        null as created_at,
        null as available_at,

        -- Semi-structured data
        null as type_array,
        null as adjusted_type_array,
        to_array(client_balance_transaction_id) as client_balance_transaction_id_array,
        to_array(organization_id) as organization_id_array,
        to_array(ns.journal_entry_id) as ns_journal_entry_id_array,
        to_array(ns.reconciliation_id) as ns_reconciliation_id_array,
        to_array(ns.transaction_id) as ns_transaction_id_array,
        to_array(ns.posting_date) as ns_posting_date_array,
        to_array(created_by_email) as ns_created_by_email_array,
        to_array(ns.transaction_memo) as ns_memo_array

    from load_netsuite_enriched as ns
    where
        not exists (
            select 1
            from netsuite_transaction_in_platform as t
            where ns.transaction_id = t.ns_transaction_id
        )
    group by all
),

union_all_platform_netsuite as (
    select * from platform_only
    union all
    select * from netsuite_only
    union all
    select * from union_all_joined_netsuite_platform
),

union_all_platform_netsuite_enriched as ( /* with the final union all, enrich the data to create the match case*/
    select
        pn.*,
        pn.diff_usd / pn.amount_usd as platform_diff_ratio_usd,
        iff(coalesce(pn.amount_lc, pn.ns_amount_lc) > 0, 'credit', 'debit') as transaction_type,
        cb.type as client_balance_type,
        date_trunc(quarter, array_min(pn.ns_posting_date_array)::date)
        != date_trunc(quarter, array_max(pn.ns_posting_date_array)::date) as has_same_quarter_posting_date,
        array_size(pn.ns_journal_entry_id_array) > 1 as has_many_je,
        array_size(pn.client_balance_transaction_id_array) > 1 as has_many_client_transactions,
        pn.amount_usd is null and npp.client_balance_transaction_id is not null as is_ns_only_with_platform_pair,
        ps.status in ('cancelled') as is_ps_cancelled,
        fps.invoice_id and fps.is_paired_tms_transaction as is_paid_and_paired_invoice,
        pfr.reconciliation_id is not null as is_tms_failed_or_returned,
        cb.is_paired as is_cb_is_paired,
        npp.ns_journal_entry_id_array as ns_journal_entry_id_paired_array,
        coalesce(pn.amount_lc, pn.ns_amount_lc) > 0 as is_incoming,
        itr.tms_explanation,
        itr.tms_receiver_id,
        itr.tms_sender_id,
        itr.tms_financial_transaction_id_array
    from union_all_platform_netsuite as pn
        left join load_client_balance_transactions_reconciliation as cb
            on pn.client_balance_transaction_id = cb.client_balance_transaction_id
        left join list_union_all_joined_netsuite_platform_with_pair as npp
            on pn.client_balance_transaction_id = npp.client_balance_transaction_id
        left join int_payment_statements as ps
            on pn.ns_invoice_id = ps.invoice_id
        left join int_fintech_parent_invoices as fps
            on pn.ns_invoice_id = fps.invoice_id
        left join fintech_payout_failed_and_returned as pfr
            on pn.reconciliation_id = pfr.reconciliation_id
        left join int_treasury_reconciliations as itr
            on pn.reconciliation_id = itr.reconciliation_id
),

final as (
    select
        -- IDs
        {{ dbt_utils.generate_surrogate_key(['item_id', 'client_balance_transaction_id', 'ns_journal_entry_id_array']) }} as unique_key,
        item_id,
        ns_invoice_id,
        round(client_balance_transaction_id, 0) as ns_client_balance_transaction_id,
        reconciliation_id as ns_reconciliation_id,
        ns_journal_entry_id_array[0]::string as ns_journal_entry_id,
        ns_transaction_id_array[0]::string as ns_transaction_id,
        tms_receiver_id,
        tms_sender_id,
        -- Strings
        transaction_type,
        join_type,
        client_balance_type,
        ns_external_id_prefix,
        tms_explanation,
        case
            when ns_journal_entry_id_array is null and client_balance_type in ('EOR_FUNDING_PAY_IN', 'EOR_FUNDING_PAY_OUT')
                then '03.01 platform only | eor_funding'
            when ns_journal_entry_id in ('JEINC56405274', 'JEINC60116742', 'JEINC55400330') or ns_client_balance_transaction_id in (28479) then '02.99 match with issues: Klarna manual pairing' /*one off from payops*/

            /*03. platform only*/
            when source = 'platform_only'
                then
                    case
                        when is_cb_is_paired = false and is_incoming then '03.01.a platform only | unpaired | in'
                        when is_cb_is_paired = false then '03.01.b platform only | unpaired | out'
                        when client_balance_type = 'MANUAL_ADJUSTMENT' and is_incoming then '03.02.a platform only | manual adjustment | in'
                        when client_balance_type = 'MANUAL_ADJUSTMENT' then '03.02.b platform only | manual adjustment | out'
                        when abs(diff_usd) > 10000 and is_incoming then '03.03.a platform only | big diff | in'
                        when abs(diff_usd) > 10000 then '03.03.b platform only | big diff | out'
                        when is_incoming then '03.00.a platform only | in'
                        else '03.00.b platform only | out'
                    end

            /*04. NS only*/
            when source = 'netsuite_only'
                then
                    case
                        when
                            is_ns_only_with_platform_pair = true and is_incoming
                            then '04.03.a ns only | client_balance_transaction_id already joined | in'
                        when is_ns_only_with_platform_pair = true then '04.03.b ns only | client_balance_transaction_id already joined | out'
                        when is_ps_cancelled = true and is_incoming then '04.04.a ns only | cancelled invoice | in'
                        when is_ps_cancelled = true then '04.04.b ns only | cancelled invoice | out'
                        when
                            is_paid_and_paired_invoice = true and is_incoming
                            then '04.05.a ns only | paid and paired invoice, but not client balance | in'
                        when is_paid_and_paired_invoice = true then '04.05.b ns only | paid and paired invoice, but not client balance | out'
                        when is_tms_failed_or_returned = true and is_incoming then '04.06.a ns only | tms failed or returned | in'
                        when is_tms_failed_or_returned = true then '04.06.b ns only | tms failed or returned | out'
                        when abs(ns_amount_usd) < 10 and is_incoming then '04.02.a ns only | small amount | in'
                        when abs(ns_amount_usd) < 10 then '04.02.b ns only | small amount | out'
                        when ns_is_ns_automated_creation = false and is_incoming then '04.01.a ns only | manual entry | in'
                        when ns_is_ns_automated_creation = false then '04.01.b ns only | manual entry | out'
                        when is_incoming then '04.00.a netsuite only | in'
                        else '04.00.b netsuite only | out'
                    end

            when
                has_same_quarter_posting_date = true and (abs(diff_usd) <= 1 or abs(diff_lc) <= 1)
                then '02.05 match with issues: many JE | diff quarter posting date'
            when abs(diff_usd) <= 1 and abs(diff_lc) <= 1 then '01.01 match without issues: lc and usd amount matching'
            when abs(diff_lc) <= 1 then '01.02 match without issues: lc amount matching'
            when abs(diff_usd) <= 1 then '01.03 match without issues: usd amount matching'
            when source = 'both' and platform_is_amount_usd_consistent = false then '02.02 match with issues: not reconciled transaction or has erros'

            /* 02. match with issues*/
            when abs(diff_usd) > 1 and abs(diff_lc) > 1
                then
                    case
                        when has_many_je and abs(diff_usd) > 10000 then '02.04.01 match with issues: amount not matching | many JE big diff'
                        when has_many_je then '02.04.02 match with issues: amount not matching | many JE '
                        when
                            has_many_client_transactions and abs(diff_usd) > 100000
                            then '02.04.03 match with issues: amount not matching | many client_transaction_ids big diff'
                        when has_many_client_transactions then '02.04.04 match with issues: amount not matching | many client_transaction_ids'
                        when
                            abs(amount_usd) < 5 or abs(platform_diff_ratio_usd) < 0.05
                            then '02.01.01 match with issues: amount not matching - small diff < 5% OR <5'
                        when
                            abs(amount_usd) > 50 and abs(platform_diff_ratio_usd) > 0.5
                            then '02.01.02 match with issues: amount not matching - big diff >50% AND > 50$'
                        else '02.01.03 match with issues: amount not matching - other diff'
                    end
            else '99: other'
        end as match_case_subtype,
        case
            when left(match_case_subtype, 2) = '01' then '01. match without issues'
            when left(match_case_subtype, 2) = '02' then '02. match with issues'
            when left(match_case_subtype, 2) = '03' then '03. platform only'
            when left(match_case_subtype, 2) = '04' then '04. netsuite only'
        end as match_case_type,
        case
            when match_case_type in ('01. match without issues', '02. match with issues') then 'both'
            else source
        end as source,

        -- Numerics
        amount_usd,
        amount_lc,
        ns_amount_usd,
        ns_amount_lc,
        diff_lc,
        diff_usd,

        -- Dates
        ns_transaction_date,
        ns_posting_date,
        -- Timestamps
        created_at,
        available_at,

        -- Semi-structured data
        type_array,
        adjusted_type_array,
        client_balance_transaction_id_array,
        organization_id_array,
        ns_journal_entry_id_array,
        ns_reconciliation_id_array,
        ns_transaction_id_array,
        ns_posting_date_array,
        ns_created_by_email_array,
        ns_journal_entry_id_paired_array,
        ns_memo_array,
        tms_financial_transaction_id_array

    from union_all_platform_netsuite_enriched
)

select * from final
