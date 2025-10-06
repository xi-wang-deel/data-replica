-- int_netsuite_reconciliation_deposits

{{
  config(
    materialized = 'table',
    schema = 'fintech',
    tags = ['hourly']
  )
}}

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

child_invoices as (
    select *
    from {{ ref('int_child_invoices') }}
),

stg_deel_public__invoice as (
    select *
    from {{ ref('stg_deel_public__invoice') }}
),

int_deposits as (
    select
        *,
        accounting_transaction_at as transacted_date
    from {{ ref('int_deposits') }}
),

int_fintech_refund_payin as (
    select *
    from {{ ref('int_fintech_refund_payin') }}
    where
        unique_invoice_filter
),

int_deposits_credited as (
    select *
    from int_deposits
    where
        status = 'credited'
),

int_deposits_credited_bool as ( /* identify deposits and refunds with credited status, and if they were deposit/refunded in the quarter */
    select
        r.invoice_id,
        r.refund_for_invoice_id,
        true as is_credited_deposit,
        d.status as deposit_status,
        date_trunc(quarter, d.transacted_date) = date_trunc(quarter, r.transacted_date) as is_same_quarter_deposit_refund
    from int_deposits as r
        inner join int_deposits_credited as d
            on r.refund_for_invoice_id = d.invoice_id
),

deposits_agg as (
    select
        invoice_id,
        refund_for_invoice_id,
        sum(amount) as amount,
        sum(amount_usd) as amount_usd
    from int_deposits
    group by all
),

ci_cn_joined as ( /* capture if there are deposit <> refunds with diff in USD caused by FX*/
    select
        deposits.invoice_id,
        refunds.refund_for_invoice_id,
        refunds.invoice_id as refund_invoice_id,
        deposits.amount as deposit_amount,
        deposits.amount_usd as deposit_amount_usd,
        refunds.amount as refund_amount,
        refunds.amount_usd as refund_amount_usd,
        sum(refunds.amount) over (partition by deposits.invoice_id) as total_refund_amount,
        sum(refunds.amount_usd) over (partition by deposits.invoice_id) as total_refund_amount_usd,
        total_refund_amount + deposits.amount as ci_cn_diff_lc,
        total_refund_amount_usd + deposits.amount_usd as ci_cn_diff_usd,
        iff(abs(ci_cn_diff_lc) < 5, ci_cn_diff_usd, 0) as ci_cn_fx_diff_usd

    from deposits_agg as deposits
        inner join deposits_agg as refunds
            on deposits.invoice_id = refunds.refund_for_invoice_id
),

int_deposits_enriched as (
    select
        d.*,
        case
            when d.transaction_type = 'deposit' then null
            when d.is_from_client_balance = false and d.type = 'shield' and d.transaction_type = 'refund' then 'credit_note'
            when d.parent_invoice_id is null then 'credit_note'
            when d.parent_invoice_id is not null then 'refund_statement'
        end as refund_type,
        coalesce(db.is_credited_deposit, rb.is_credited_deposit) as is_credited_deposit,
        coalesce(db.is_same_quarter_deposit_refund, rb.is_same_quarter_deposit_refund) as is_same_quarter_deposit_refund

    from int_deposits as d
        left join int_deposits_credited_bool as db
            on d.invoice_id = db.invoice_id
        left join int_deposits_credited_bool as rb
            on d.invoice_id = rb.refund_for_invoice_id
    where
        d.status in ('paid', 'processing', 'refunded', 'processed', 'pending', 'credited')
),

int_fintech_child_invoices_shield as (
    select *
    from {{ ref('int_fintech_child_invoices_shield') }}
    where
        invoice_id not in (5256848) /*this 2022 invoice has the wrong recipient_legal_entity_id, causing an error in the uniques test*/
),

int_child_invoices as (
    select *
    from {{ ref('int_child_invoices') }}
),

int_payment_statements as (
    select *
    from {{ ref('int_payment_statements') }}
),

int_credit_notes as (
    select *
    from {{ ref('int_credit_notes') }}
),

int_refund_statements as (
    select *
    from {{ ref('int_refund_statements') }}
),

int_fintech_credit_notes as (
    select *
    from {{ ref('int_fintech_credit_notes') }}
),

credit_notes_and_refunds_statements as ( --noqa
    {{ dbt_utils.union_relations([ ref('int_credit_notes'), ref('int_refund_statements') ]) }} --noqa
), --noqa

child_invoices_credit_note_amount_status as ( /* flag if the child amount is consistent with the credit note */
    select
        refund_for as invoice_id,
        min(is_child_credit_note_amount_consistent) as is_child_credit_note_amount_consistent, --they should have the same flag
        max(has_amount_consistent_only_lc) as has_amount_consistent_only_lc
    from int_fintech_credit_notes
    group by all
),

credit_notes_without_refund_statements as (/* list of credit notes with valid child (paid or refunded) without refund statement; excluding shield credit notes*/
    select cn.invoice_id
    from int_credit_notes as cn
        left join int_child_invoices as ci
            on cn.refund_for = ci.invoice_id
    where
        true
        and cn.status in ('paid', 'processed')
        and ci.status in ('paid', 'refunded')
        and cn.parent_invoice_id is null
        and ci.type not in ('SHIELD_DEPOSIT')
),

base_ns as (
    select
        coalesce(rs.invoice_id is not null, false) as is_refund_statement_invoice,
        case
            when tl.account_number in ('210442', '210221') then tl.invoice_id::string --eor
            when tl.account_number in ('210440', '210222') and is_refund_statement_invoice = true then tl.invoice_id::string --gp and shield refunds
            when tl.account_number in ('210440', '210222') and is_refund_statement_invoice = false then tl.transaction_line_invoice_id::string --gp and shield
        end as invoice_id,
        tl.currency as ns_currency,
        tl.reconciliation_id as ns_reconciliation_id,
        tl.transaction_created_at as ns_transaction_created_at,
        tl.transaction_date as ns_transaction_date,
        tl.reversal_date as ns_reversal_date,
        tl.posting_date as ns_posting_date,
        tl.transaction_id as ns_transaction_id,
        tl.journal_entry_id::string as journal_entry_id,
        tl.account_number as ns_account_number,
        tl.reversal_date,
        tl.is_ns_automated_creation,
        am.type,
        tl.created_by_email as ns_created_by_email,
        listagg(tl.unique_key, ', ') as ns_transaction_lines,
        sum(tl.lc_amount) as ns_lc_amount,
        sum(tl.usd_amount) as ns_usd_amount,
        iff(ns_lc_amount < 0, 'refund', 'deposit') as transaction_type

    from {{ ref('int_netsuite_transaction_lines') }} as tl
        left join account_mapping as am
            on tl.account_number::string = am.account_number::string
        left join credit_notes_and_refunds_statements as rs
            on tl.invoice_id = rs.invoice_id
    where
        ns_account_number in ('210442', '210221', '210440', '210222') /* eor, shield and gp accounts */
        and tl.reversal_date is null
    group by all
),

base_ns_invoice_agg as (
    select
        invoice_id,
        reversal_date,
        is_refund_statement_invoice,
        iff(is_refund_statement_invoice, 'refund', 'deposit') as transaction_type,

        array_agg(distinct ns_transaction_lines)[0]::string as ns_transaction_lines,
        array_agg(distinct ns_currency)[0]::string as ns_currency,
        array_agg(distinct ns_transaction_id) as ns_transaction_id_array,
        ns_transaction_id_array[0]::string as ns_transaction_id,
        array_agg(distinct journal_entry_id) as ns_journal_entry_id_array,
        ns_journal_entry_id_array[0]::string as ns_journal_entry_id,
        array_agg(distinct ns_reconciliation_id) as ns_reconciliation_id_array,
        array_agg(distinct ns_account_number)[0]::string as ns_account_number,
        array_agg(distinct type)[0]::string as type,
        array_agg(distinct ns_created_by_email)[0]::string as ns_created_by_email,

        min(ns_transaction_date) as ns_transaction_date,
        min(ns_reversal_date) as ns_reversal_date,
        min(ns_posting_date) as ns_posting_date,
        min(is_ns_automated_creation) as is_ns_automated_creation,
        max(ns_transaction_created_at) as ns_transaction_created_at,

        sum(ns_lc_amount) as ns_lc_amount,
        sum(ns_usd_amount) as ns_usd_amount,

        array_agg(distinct ns_posting_date) as ns_posting_date_array
    from base_ns
    group by all
),

deposits_contract_balance as (
    select
        contract_id,
        sum(amount) as contract_deposit_balance_lc
    from int_deposits_enriched
    group by all
),

base_deposits as (
    select
        coalesce(s.shield_child_invoice_id, l.invoice_id) as invoice_id,
        coalesce(s.adjusted_parent_invoice_id, l.parent_invoice_id) as parent_invoice_id,
        coalesce(s.shield_contract_id, ci.contract_id) as contract_id,
        ci.organization_id,
        ci.recipient_legal_entity_id,

        am.account_number,
        l.type,
        l.transaction_type,
        l.refund_source_deposit_status,
        l.data_source,
        l.data_description,
        array_agg(distinct ci.currency)[0]::string as deposit_currency, /*shield invoices generate duplicates, only diff in USD should work*/
        array_agg(distinct ci.payment_currency)[0]::string as payment_currency,
        min(l.transacted_date) as transacted_date,
        l.is_credited_deposit,
        l.is_same_quarter_deposit_refund,
        sum(l.amount) as lc_amount,
        sum(l.amount_usd) as usd_amount,
        array_agg(distinct l.invoice_id) as invoice_id_array

    from int_deposits_enriched as l
        left join child_invoices as ci
            on l.invoice_id = ci.invoice_id
        left join int_fintech_child_invoices_shield as s
            on
                l.invoice_id = s.invoice_id /* Deposit liability has the internal invoice, while NS has cliente invoice; this join will replace the invoice_ids*/
                and l.type in ('shield')
        left join account_mapping as am
            on
                l.type = am.type
                and am.account_number in ('210440', '210222') --only GP and shield
    where
        l.transaction_type = 'deposit'
    group by all
),

int_deposits_refunds__refund_statement as (
    select
        coalesce(cis.adjusted_parent_invoice_id, l.parent_invoice_id) as parent_invoice_id,
        array_agg(distinct l.contract_id)[0]::string as contract_id,
        array_agg(distinct l.organization_id)[0]::string as organization_id,
        array_agg(distinct l.recipient_legal_entity_id)[0]::string as recipient_legal_entity_id,

        array_agg(distinct l.refund_source_deposit_status)[0]::string as refund_source_deposit_status,
        array_agg(distinct l.data_source)[0]::string as data_source,
        array_agg(distinct l.data_description)[0]::string as data_description,
        l.is_credited_deposit,
        l.is_same_quarter_deposit_refund,
        l.type,
        l.transaction_type,
        max(l.transacted_date) as transacted_date,
        array_agg(distinct l.invoice_id) as invoice_id_array,
        sum(l.amount) as amount,
        sum(l.amount_usd) as amount_usd

    from int_deposits_enriched as l
        left join int_fintech_child_invoices_shield as cis
            on l.invoice_id = cis.invoice_id
    where
        l.transaction_type = 'refund'
        and l.refund_type = 'refund_statement'
    group by all
),

int_deposits_refunds__credit_note as (
    select
        l.invoice_id,
        array_agg(distinct l.contract_id)[0] as contract_id,
        l.organization_id,
        l.recipient_legal_entity_id,

        l.type,
        l.transaction_type,
        l.currency,
        l.payment_currency,
        l.refund_source_deposit_status,
        l.data_source,
        l.data_description,

        max(l.transacted_date) as transacted_date,

        l.is_credited_deposit,
        l.is_same_quarter_deposit_refund,

        sum(l.amount) as lc_amount,
        sum(l.amount_usd) as usd_amount,

        array_agg(distinct l.invoice_id) as invoice_id_array
    from int_deposits_enriched as l
    where
        l.transaction_type = 'refund'
        and l.refund_type = 'credit_note'
    group by all
),

base_refunds as (
    select
        l.parent_invoice_id as invoice_id,
        l.contract_id,
        l.organization_id,
        l.recipient_legal_entity_id,

        l.type,
        l.transaction_type,
        l.refund_source_deposit_status,
        l.data_source,
        l.data_description,
        rs.currency as deposit_currency,
        rs.payment_currency as payment_currency,
        max(coalesce(rs.money_received_at, l.transacted_date)) as transacted_date,

        l.is_credited_deposit,
        l.is_same_quarter_deposit_refund,

        /* need to double check if we should use the amount of the credit note, or always use the deposits table as SoT*/
        sum(l.amount) as lc_amount,
        sum(l.amount_usd) as usd_amount,

        l.invoice_id_array

    from int_deposits_refunds__refund_statement as l
        left join int_refund_statements as rs
            on l.parent_invoice_id = rs.invoice_id
    group by all

    union all

    select
        invoice_id,
        contract_id,
        organization_id,
        recipient_legal_entity_id,

        type,
        transaction_type,
        refund_source_deposit_status,
        data_source,
        data_description,
        currency as deposit_currency,
        payment_currency,
        transacted_date,

        is_credited_deposit,
        is_same_quarter_deposit_refund,

        lc_amount,
        usd_amount,

        invoice_id_array
    from int_deposits_refunds__credit_note
),

base_deposits_joined_ns as ( /* join ns and deposit liabilities*/
    select
        l.invoice_id,
        l.contract_id,
        l.organization_id,
        l.recipient_legal_entity_id,
        coalesce(ns.ns_reconciliation_id_array, ns_shield_gp.ns_reconciliation_id_array) as ns_reconciliation_id_array,

        coalesce(ns.type, ns_shield_gp.type, l.type) as type,
        coalesce(ns.transaction_type, ns_shield_gp.transaction_type, l.transaction_type) as transaction_type,
        l.deposit_currency,
        l.refund_source_deposit_status,
        l.data_source,
        l.data_description,
        l.lc_amount,
        l.usd_amount,
        l.is_credited_deposit,
        l.is_same_quarter_deposit_refund,
        l.transacted_date as money_received_at,
        l.transacted_date,
        l.payment_currency,

        coalesce(ns.ns_created_by_email, ns_shield_gp.ns_created_by_email) as ns_created_by_email,
        coalesce(ns.ns_transaction_id, ns_shield_gp.ns_transaction_id) as ns_transaction_id,
        coalesce(ns.invoice_id, ns_shield_gp.invoice_id) as ns_invoice_id,
        coalesce(ns.ns_transaction_date, ns_shield_gp.ns_transaction_date) as ns_transaction_date,
        coalesce(ns.ns_reversal_date, ns_shield_gp.ns_reversal_date) as ns_reversal_date,
        coalesce(ns.ns_posting_date, ns_shield_gp.ns_posting_date) as ns_posting_date,
        coalesce(ns.ns_account_number, ns_shield_gp.ns_account_number, l.account_number) as ns_account_number,
        coalesce(ns.ns_currency, ns_shield_gp.ns_currency) as ns_currency,
        coalesce(ns.ns_journal_entry_id, ns_shield_gp.ns_journal_entry_id) as ns_journal_entry_id,
        coalesce(ns.ns_journal_entry_id_array, ns_shield_gp.ns_journal_entry_id_array) as ns_journal_entry_id_array,
        coalesce(ns.is_ns_automated_creation, ns_shield_gp.is_ns_automated_creation) as is_ns_automated_creation,
        coalesce(ns.ns_transaction_created_at, ns_shield_gp.ns_transaction_created_at) as ns_transaction_created_at,

        coalesce(coalesce(ns.ns_lc_amount, ns_shield_gp.ns_lc_amount), 0) as ns_lc_amount,
        coalesce(coalesce(ns.ns_usd_amount, ns_shield_gp.ns_usd_amount), 0) as ns_usd_amount,

        coalesce(ns.ns_transaction_lines, ns_shield_gp.ns_transaction_lines) as ns_transaction_lines,
        coalesce(ns.ns_posting_date_array, ns_shield_gp.ns_posting_date_array) as ns_posting_date_array,
        l.invoice_id_array

    from base_deposits as l
    /* due to NS integration, the join is different for eor (child invoice) or gp + shield invoices (adjusted parent invoice) */
        left join base_ns_invoice_agg as ns
            on
                l.invoice_id = ns.invoice_id
                and l.transaction_type = ns.transaction_type
                and l.type in ('eor')
                and ns.is_refund_statement_invoice = false

        left join base_ns_invoice_agg as ns_shield_gp
            on
                l.invoice_id = ns_shield_gp.invoice_id
                and l.transaction_type = ns_shield_gp.transaction_type
                and l.type in ('gp', 'shield')
                and ns_shield_gp.is_refund_statement_invoice = false
),

base_refunds_joined_ns as (
    select
        l.invoice_id,
        l.contract_id,
        l.organization_id,
        l.recipient_legal_entity_id,
        ns.ns_reconciliation_id_array,

        coalesce(l.type, ns.type) as type,
        coalesce(l.transaction_type, ns.transaction_type) as transaction_type,
        l.deposit_currency,
        l.refund_source_deposit_status,
        l.data_source,
        l.data_description,
        l.lc_amount,
        l.usd_amount,
        l.is_credited_deposit,
        l.is_same_quarter_deposit_refund,
        l.transacted_date as money_received_at,
        l.transacted_date,
        l.payment_currency,

        ns.ns_created_by_email,
        ns.ns_transaction_id as ns_transaction_id,
        ns.invoice_id as ns_invoice_id,
        ns.ns_transaction_date,
        ns.ns_reversal_date,
        ns.ns_posting_date,
        ns.ns_account_number as ns_account_number,
        ns.ns_currency as ns_currency,
        ns.ns_journal_entry_id,
        ns.ns_journal_entry_id_array,
        ns.is_ns_automated_creation,
        ns.ns_transaction_created_at,

        coalesce(ns.ns_lc_amount, 0) as ns_lc_amount,
        coalesce(ns.ns_usd_amount, 0) as ns_usd_amount,

        ns.ns_transaction_lines,
        ns.ns_posting_date_array,
        l.invoice_id_array

    from base_refunds as l
        left join base_ns_invoice_agg as ns
            on
                l.invoice_id = ns.invoice_id
                and ns.is_refund_statement_invoice = true /* for shield refunds, the invoice_id is the child_invoice; we'll need to fix the join in the future */
    where
        l.invoice_id is not null
),

platform_joined_ns as (
    select *
    from base_deposits_joined_ns

    union all

    select *
    from base_refunds_joined_ns
),

netsuite_transaction_in_platform as (
    select f.value::string as ns_journal_entry_id
    from platform_joined_ns as u,
        lateral flatten(input => u.ns_journal_entry_id_array) as f
),

only_ns as ( /* union NS JE that were not able to join in the CTE above, many cases because it's missing the invoice_id */
    select
        null as invoice_id,
        null as contract_id,
        null as organization_id,
        null as recipient_legal_entity_id,
        array_construct(ns_reconciliation_id) as ns_reconciliation_id_array,

        type,
        transaction_type,
        null as deposit_currency,
        null as refund_source_deposit_status,
        null as data_source,
        null as data_description,
        null as lc_amount,
        null as usd_amount,
        null as is_credited_deposit,
        null as is_same_quarter_deposit_refund,
        null as money_received_at,
        null as transacted_date,
        null as payment_currency,

        ns_created_by_email,
        ns_transaction_id,
        invoice_id as ns_invoice_id,
        ns_transaction_date,
        ns_reversal_date,
        ns_posting_date,
        ns_account_number,
        ns_currency as ns_currency,
        journal_entry_id as ns_journal_entry_id,
        null as ns_journal_entry_id_array,
        is_ns_automated_creation,
        ns_transaction_created_at,

        coalesce(ns_lc_amount, 0) as ns_lc_amount,
        coalesce(ns_usd_amount, 0) as ns_usd_amount,

        ns_transaction_lines,
        array_construct(ns_posting_date) as ns_posting_date_array,
        null as invoice_id_array

    from base_ns as b

    where not exists (
        select 1
        from netsuite_transaction_in_platform as t
        where t.ns_journal_entry_id = b.journal_entry_id
    )
    and journal_entry_id is not null
),

unioned_data as ( /* join all data */
    select * from platform_joined_ns
    union all
    select * from only_ns
),

unioned_data_with_invoice_categorization as ( /* bring invoice field to categorize rows in match_case_description */
    select
        ud.*,
        ps.invoice_id is not null as is_parent_invoice,
        iff(ud.invoice_id is null and ud.ns_invoice_id is not null, i.status, null) as ns_only_invoice_status,
        i.status as invoice_status,
        i.type as invoice_type,
        i.updated_at as invoice_updated_at,
        case
        /* Sometimes the same refund appears in multiple JEs, which makes the sum of deposit_liabilities incorrect
        This field will be used to calculate the correct total for deposit_liabilities*/
            when ud.transaction_type = 'refund' and ud.ns_lc_amount < 0 then 1
            when ud.transaction_type = 'refund' and ud.ns_lc_amount > 0 then 2
            when ud.transaction_type = 'deposit' and ud.ns_lc_amount > 0 then 1
            when ud.transaction_type = 'deposit' and ud.ns_lc_amount < 0 then 2
        end as rn_order_by,
        cb.contract_deposit_balance_lc,
        rf.amount as refund_statement_amount_lc,
        rf.is_paired as is_refund_tms_paired,
        rf.is_credit_note_amount_lc_consistent as is_refund_statament_credit_note_amount_lc_consistent,
        iff(i.status = 'credited', true, ud.is_credited_deposit) as is_credited_deposit_fixed, /*shield cases where the invoice_id was replaced by the shield_invoice_id*/
        i.contract_id in (-218) and i.amount > 0 as is_refund_statement_with_positive_amount,
        cnr.invoice_id is not null as is_credit_note_without_refund_statement,
        coalesce(cn.has_amount_consistent_only_lc, ccn.has_amount_consistent_only_lc) as has_ci_cn_amount_consistent_only_lc,
        ccj.ci_cn_fx_diff_usd
    from unioned_data as ud
        left join int_payment_statements as ps
            on ud.ns_invoice_id = ps.invoice_id
        left join credit_notes_without_refund_statements as cnr
            on ud.invoice_id = cnr.invoice_id
        left join stg_deel_public__invoice as i
            on coalesce(ud.invoice_id, ud.ns_invoice_id) = i.invoice_id
        left join int_fintech_credit_notes as cn
            on coalesce(ud.invoice_id, ud.ns_invoice_id) = cn.invoice_id
        left join child_invoices_credit_note_amount_status as ccn
            on coalesce(ud.invoice_id, ud.ns_invoice_id) = ccn.invoice_id
        left join ci_cn_joined as ccj
            on coalesce(ud.invoice_id, ud.ns_invoice_id) = ccj.refund_invoice_id
        left join deposits_contract_balance as cb
            on ud.contract_id = cb.contract_id
        left join int_fintech_refund_payin as rf
            on
                ud.transaction_type = 'refund'
                and coalesce(i.root_invoice_id, ud.invoice_id) = rf.invoice_id /*some refunds use credit notes, others use refund statement IDs*/
),

final as ( /* add categorical fields and booleans descriptions */
    select
    -- IDs
        {{ dbt_utils.generate_surrogate_key(['invoice_id', 'ns_invoice_id','ns_journal_entry_id', 'ns_account_number', 'ns_reversal_date']) }}
            as unique_key,
        coalesce(invoice_id::string, ns_invoice_id::string) as invoice_id,
        ns_journal_entry_id,
        ns_account_number,
        round(ns_transaction_id, 0) as ns_transaction_id,
        round(contract_id, 0) as contract_id,
        round(organization_id, 0) as organization_id,
        round(recipient_legal_entity_id, 0) as recipient_legal_entity_id,
        -- Strings
        case
            when invoice_id is not null and ns_transaction_id is not null then 'both'
            when invoice_id is not null and ns_transaction_id is null then 'deposit'
            when invoice_id is null and ns_transaction_id is not null then 'netsuite'
        end as source,
        data_source as deposit_data_source,
        data_description as deposit_data_description,
        type,
        transaction_type,
        deposit_currency,
        payment_currency,
        ns_currency,
        ns_created_by_email,
        invoice_status,
        refund_source_deposit_status,
        -- fullname,

        -- Numerics
        lc_amount,
        usd_amount,
        ns_lc_amount,
        ns_usd_amount,
        coalesce(lc_amount, 0) - coalesce(ns_lc_amount, 0) as diff_lc,
        coalesce(usd_amount, 0) - coalesce(ns_usd_amount, 0) as diff_usd,
        contract_deposit_balance_lc,
        contract_deposit_balance_lc * div0(usd_amount, lc_amount) as contract_deposit_balance_usd,
        ci_cn_fx_diff_usd,
        row_number() over (partition by invoice_id, transaction_type order by rn_order_by asc, abs(diff_usd) asc, transacted_date asc)
            as rn_invoice_filter,
        -- Booleans
        coalesce(abs(lc_amount - ns_lc_amount) < 5, false) as close_match,
        coalesce(transacted_date::date = ns_transaction_date::date, false) as is_deposit_date_match,
        coalesce(date_trunc(month, transacted_date) = date_trunc(month, ns_transaction_date), false) as is_deposit_year_month_match,
        abs(diff_lc) <= 1 as is_lc_amount_match,
        abs(diff_usd) <= 1 as is_usd_amount_match,
        abs(diff_lc) <= 5 as is_lc_amount_approximate_match,
        abs(diff_usd) <= 5 as is_usd_amount_approximate_match,
        coalesce(deposit_currency = ns_currency, false) as is_currency_match,
        cast(
            case
                when ns_journal_entry_id = 'JEINC71826449' then '04.05 netsuite only: manual JE revaluation'
                when source = 'deposit' and is_refund_tms_paired = false
                    then '03.01 platform only | refunds not yet TMS/CB reconciled'

                /* 03. Platform Only credited invoices*/
                when source = 'deposit' and is_credited_deposit_fixed = true
                    then
                        case
                            when
                                is_same_quarter_deposit_refund = true and has_ci_cn_amount_consistent_only_lc = true
                                then '03.04.00 platform only | credited: deposit + refund lc OR usd net'
                            when is_same_quarter_deposit_refund = true then '03.03.00 platform only | credited: deposit + refund lc AND usd net'
                            when
                                is_same_quarter_deposit_refund = false and has_ci_cn_amount_consistent_only_lc = true
                                then '03.04.01 platform only | credited | diff quarters: deposit + refund lc OR usd net'
                            when
                                is_same_quarter_deposit_refund = false
                                then '03.03.01 platform only | credited | diff quarters: deposit + refund lc AND usd net'
                            when
                                is_same_quarter_deposit_refund is null
                                then '03.05.01 platform only | credited without refund: deposit refund part of larger refund'
                        end

                /*03. Platform only*/
                when source = 'deposit'
                    then
                        case
                            when is_refund_statement_with_positive_amount = true then '03.05 platform only | refunds with positive amount'
                            when is_credit_note_without_refund_statement = true then '03.06 platform only | credit note without refund statement'
                            when invoice_status = 'open' then '03.07 platform only | refund statement status = open'
                            when transaction_type = 'refund' then '03.01 platform only | refund'
                            when transaction_type = 'deposit' then '03.00 platform only | deposit'
                        end

                /*04. NS only*/
                when source = 'netsuite'
                    then
                        case
                            when is_parent_invoice = true then '04.03 netsuite only: ns input is parent invoice'
                            when ns_only_invoice_status in ('failed', 'cancelled') then '04.06 netsuite only: not paid invoice | failed, cancelled'
                            when ns_only_invoice_status in ('credited') then '04.09 netsuite only: credited'
                            when ns_invoice_id is not null and ns_only_invoice_status is null then '04.07 netsuite only | test invoices (null status)'
                            when invoice_type = 'PAYGROUP' then '04.08 netsuite only | paygroup'
                            when is_ns_automated_creation = false then '04.04 netsuite only: manual JE'
                            when ns_invoice_id is null and transaction_type = 'refund' then '04.02 netsuite only: refund without invoice_id'
                            when ns_invoice_id is null then '04.02 netsuite only: without invoice_id'
                            when transaction_type = 'refund' then '04.01 netsuite only | refund'
                            when transaction_type = 'deposit' then '04.00 netsuite only | deposit'
                        end

                /*01. match without issues*/
                when is_lc_amount_match = true and is_usd_amount_match = true then '01.01 match without issues: lc and usd amount matching'
                when is_lc_amount_match = true or is_usd_amount_match = true then '01.02 match without issues: lc or usd amount matching'
                when (is_lc_amount_approximate_match = true or is_usd_amount_approximate_match = true)
                    then '01.03 match without issues: lc or usd close amount matching'

                /* 02. match with issues */
                when is_usd_amount_approximate_match = false
                    then
                        case
                            when
                                abs(ns_usd_amount) < 1 and is_refund_tms_paired = false
                                then '02.01.2 match with issues: refunds not yet TMS/CB reconciled | abs(ns_usd_amount) < 1'
                            when
                                div0(ns_usd_amount, usd_amount) < 0.05 and is_refund_tms_paired = false
                                then '02.01.1 match with issues: refunds not yet TMS/CB reconciled | ns_usd_amount/usd_amount < 5%'
                            when is_refund_tms_paired = false then '02.01.0 match with issues: refunds not yet TMS/CB reconciled'
                            when
                                is_lc_amount_approximate_match = false and is_ns_automated_creation = false
                                then '02.02 match with issues: amount not matching | manual JE'
                            when
                                is_refund_statament_credit_note_amount_lc_consistent = false
                                and abs(abs(ns_lc_amount) - abs(refund_statement_amount_lc)) < 1
                                then '02.06 match with issues: refund <> credit note amount not consistent'
                            when invoice_status = 'open' then '02.05 match with issues: refund statement status = open'
                            when abs(ns_usd_amount) < 1 then '02.04 match with issues: abs(ns_usd_amount) < 1'
                            when
                                (abs(ns_usd_amount + usd_amount) < 1 or abs(ns_lc_amount + lc_amount) < 1)
                                then '02.03 match with issues: amount not matching | ns opposite sign'
                            when is_lc_amount_approximate_match = false then '02.00 match with issues: amount not matching'
                        end
                else 'Case 99: other'
            end
            as varchar(100)
        ) as match_case_description,
        count(*) over (partition by invoice_id) > 1 as is_dup_invoice,
        count(*) over (partition by ns_journal_entry_id) > 1 as is_dup_ns_je,

        -- Dates
        invoice_updated_at,
        transacted_date,
        money_received_at::timestamp as money_received_at,
        ns_transaction_created_at,
        ns_posting_date,
        ns_transaction_date,
        ns_reversal_date,

        -- Timestamps

        -- Semi-structured data
        ns_reconciliation_id_array,
        ns_transaction_lines,
        ns_journal_entry_id_array,
        ns_posting_date_array,
        invoice_id_array

    from unioned_data_with_invoice_categorization
)

select *
from final
