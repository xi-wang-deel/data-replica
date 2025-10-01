-- int_netsuite_reconciliation_payslips_payin

{{
  config(
    materialized = 'table',
    schema = 'fintech',
    tags = ['hourly']
  )
}}

with int_netsuite_transaction_lines as (
    select
        *,
        case
            when account_number = '210501' then 'GP'
            when account_number = '210504' then 'US_PAYROLL'
            when account_number = '210505' then 'PEO'
        end as account_type

    from {{ ref('int_netsuite_transaction_lines') }}
    where
        account_number in ('210501', '210504', '210505')
        and reversal_date is null
        and usd_amount > 0
),

stg_deel_public__invoice as (
    select *
    from {{ ref('stg_deel_public__invoice') }}
),

int_payment_statements as (
    select *
    from {{ ref('int_payment_statements') }}
),

treasury_reconciliation_tags as (
    select
        ta.reconciliation_id,
        trim(tt.name) as name
    from {{ ref('stg_deel_treasury__reconciliation_transaction_tags') }} as ta
        inner join {{ ref('stg_deel_treasury__tags') }} as tt
            on ta.tag_id = tt.tag_id
),

int_treasury_transactions as (/*treasury reconciliation fields*/
    select
        itt.reconciliation_id,
        itr.deel_platform_type as tms_deel_platform_type,
        array_agg(distinct itt.direction) as tms_direction_array,
        array_agg(distinct trt.name) as tms_reconciliation_tag_array
    from {{ ref('int_treasury_transactions') }} as itt
        left join {{ ref('int_treasury_reconciliations') }} as itr
            on itt.reconciliation_id = itr.reconciliation_id
        left join treasury_reconciliation_tags as trt
            on itt.reconciliation_id = trt.reconciliation_id
    group by all
),

netsuite__invoice_id as (/* aggregate ns fields per invoice_id*/
    select
        coalesce(transaction_line_invoice_id, invoice_id) as ns_invoice_id,

        array_agg(distinct journal_entry_id) as ns_journal_entry_id_array,
        array_agg(distinct external_id_prefix) as ns_external_id_prefix_array,
        array_agg(distinct external_id_suffix) as ns_external_id_suffix_array,
        array_agg(distinct reconciliation_id) as ns_reconciliation_id_array,
        array_agg(distinct transaction_id) as ns_transaction_id_array,
        array_agg(distinct created_by_email) as ns_created_by_email_array,
        array_agg(distinct posting_date) as ns_posting_date_array,
        array_agg(distinct account_number) as ns_account_number_array,

        ns_journal_entry_id_array[0]::string as ns_journal_entry_id,
        ns_external_id_prefix_array[0]::string as ns_external_id_prefix,
        ns_external_id_suffix_array[0]::string as ns_external_id_suffix,
        ns_reconciliation_id_array[0]::string as ns_reconciliation_id,
        ns_transaction_id_array[0]::string as ns_transaction_id,

        sum(usd_amount) as ns_amount_usd,
        sum(lc_amount) as ns_amount_lc,
        min(transaction_date) as ns_transaction_date,
        min(posting_date) as ns_posting_date,
        min(reversal_date) as ns_reversal_date,
        boolor_agg(is_ns_automated_creation) as is_ns_automated_creation

    from int_netsuite_transaction_lines
    group by all
),

platform_invoices as (/* list of child invoices + payment statements */
    select
        c.invoice_id,
        c.amount_usd,
        c.amount as amount_lc,
        c.type as invoice_type,
        p.reconciliation_id,
        p.transaction_created_at as tms_transaction_at,
        p.paid_at,
        p.money_received_at,
        p.issued_at

    from {{ ref('int_fintech_child_invoices') }} as c
        left join {{ ref('int_fintech_parent_invoices') }} as p
            on
                c.adjusted_parent_invoice_id = p.invoice_id
                and p.unique_invoice_filter = true
    where
        c.type in ('GP_FUNDING_STATEMENT', 'PEO_FUNDING_STATEMENT', 'US_PAYROLL_FUNDING_STATEMENT', 'PEO')
),

platform_invoices_joined as (/* join platform + ns */
    select
        -- IDs
        p.invoice_id,
        ns.ns_invoice_id,
        p.reconciliation_id,
        ns.ns_reconciliation_id as ns_reconciliation_id,
        ns.ns_journal_entry_id,
        -- Strings
        lower(p.invoice_type) as source,

        -- Numerics
        p.amount_usd,
        p.amount_lc,
        ns.ns_amount_usd,
        ns.ns_amount_lc,
        abs(round(p.amount_lc - coalesce(ns.ns_amount_lc, 0), 2)) as diff_lc,
        diff_lc * div0(p.amount_usd, p.amount_lc) as diff_usd,

        -- Booleans
        iff(p.reconciliation_id is not null, true, false) as is_tms_reconciled,
        coalesce(abs(diff_usd) <= 5, false) as is_amount_consistent,
        ns.is_ns_automated_creation,

        -- Dates
        ns.ns_transaction_date,
        ns.ns_posting_date,
        -- Timestamps
        p.tms_transaction_at,
        p.paid_at,
        p.money_received_at,
        p.issued_at,

        -- Semi-structured data
        ns.ns_journal_entry_id_array,
        ns.ns_external_id_prefix_array,
        ns.ns_external_id_suffix_array,
        ns.ns_reconciliation_id_array,
        ns.ns_transaction_id_array,
        ns.ns_created_by_email_array,
        ns.ns_posting_date_array,
        ns.ns_account_number_array
    from platform_invoices as p
        left join netsuite__invoice_id as ns
            on p.invoice_id = ns.ns_invoice_id
),

unioned_platform as (
    select *
    from platform_invoices_joined
),

netsuite_transaction_in_platform as (/* list all ns transaction_ids with a platform pair */
    select f.value::string as ns_transaction_id
    from unioned_platform as u,
        lateral flatten(input => u.ns_transaction_id_array) as f
),

netsuite_only as (/*NS JE without a platform pair*/
    select
        -- IDs
        null as invoice_id,
        coalesce(ns.transaction_line_invoice_id, ns.invoice_id) as ns_invoice_id,
        null as reconciliation_id,
        ns.reconciliation_id as ns_reconciliation_id,
        ns.journal_entry_id as ns_journal_entry_id,

        -- Strings
        'netsuite_only' as source,

        -- Numerics
        null as amount_usd,
        null as amount_lc,
        sum(ns.usd_amount) as ns_amount_usd,
        sum(ns.lc_amount) as ns_amount_lc,
        abs(round(amount_lc - coalesce(ns_amount_usd, 0), 2)) as diff_lc,
        diff_lc * div0(amount_usd, amount_lc) as diff_usd,

        -- Booleans
        null as is_tms_reconciled,
        null as is_amount_consistent,
        is_ns_automated_creation,

        -- Dates
        ns.transaction_date as ns_transaction_date,
        ns.posting_date as ns_posting_date,

        -- Timestamps
        null as tms_transaction_at,
        null as paid_at,
        null as money_received_at,
        null as issued_at,
        -- Semi-structured data
        to_array(journal_entry_id) as ns_journal_entry_id_array,
        to_array(external_id_prefix) as ns_external_id_prefix_array,
        to_array(external_id_suffix) as ns_external_id_suffix_array,
        to_array(reconciliation_id) as ns_reconciliation_id_array,
        to_array(transaction_id) as ns_transaction_id_array,
        to_array(created_by_email) as ns_created_by_email_array,
        to_array(posting_date) as ns_posting_date_array,
        to_array(account_number) as ns_account_number_array
    from int_netsuite_transaction_lines as ns
    where
        not exists (
            select 1
            from netsuite_transaction_in_platform as t
            where ns.transaction_id = t.ns_transaction_id
        )
    group by all
),

unioned_platform_and_netsuite as (/*union all*/
    select * from netsuite_only
    union all
    select * from unioned_platform
),

unioned_platform_and_netsuite_enriched as (/*enrich final union with platform data*/
    select
        u.*,
        coalesce(u.invoice_id, u.reconciliation_id) is not null as has_platform,
        u.ns_journal_entry_id is not null as has_ns,
        i.status as invoice_status,
        i.type as invoice_type,
        i.updated_at as invoice_updated_at,
        ps.invoice_id is not null as is_payment_statement_ns_invoice,
        itt.tms_deel_platform_type,
        itt.tms_direction_array,
        itt.tms_reconciliation_tag_array,
        -- Boolean flags to simplify complex conditions
        (
            array_to_string(u.ns_external_id_prefix_array, ',') ilike '%manual upload%'
            or array_to_string(u.ns_external_id_prefix_array, ',') ilike '%GP payment%'
        ) as ns_manual_upload_or_gp_payment,
        (
            itt.tms_reconciliation_tag_array is not null
            and array_size(itt.tms_reconciliation_tag_array) > 0
            and array_size(
                array_except(
                    itt.tms_reconciliation_tag_array,
                    array_construct('Client Payment', 'Global Payroll Payment', 'Global Customer Receipts')
                )
            ) = 0
        ) as tms_tags_match_expected
    from unioned_platform_and_netsuite as u
        left join stg_deel_public__invoice as i
            on coalesce(u.invoice_id, u.ns_invoice_id) = i.invoice_id
        left join int_payment_statements as ps
            on coalesce(u.invoice_id, u.ns_invoice_id) = ps.invoice_id
        left join int_treasury_transactions as itt
            on u.ns_reconciliation_id = itt.reconciliation_id
),

final as (
    select
        -- IDs
        {{ dbt_utils.generate_surrogate_key(['invoice_id', 'ns_invoice_id','ns_journal_entry_id', 'ns_account_number_array']) }}
            as unique_key,
        round(coalesce(invoice_id, ns_invoice_id), 0)::string as invoice_id,
        round(coalesce(reconciliation_id, ns_reconciliation_id), 0)::string as reconciliation_id,
        ns_journal_entry_id,

        -- Strings
        source,
        invoice_status,
        invoice_type,
        tms_deel_platform_type,
        case
            /*01 match without issues*/
            when (abs(diff_usd) <= 1 and abs(diff_lc) <= 1) and has_platform = true and has_ns = true then '01.01 match without issues: LC and USD'
            when (abs(diff_usd) <= 1 or abs(diff_lc) <= 1) and has_platform = true and has_ns = true then '01.02 match without issues: LC or USD'

            /*02 match with issues*/
            when (abs(diff_usd) > 1 or abs(diff_lc) > 1) and has_platform = true and has_ns = true
                then
                    case
                        when
                            is_ns_automated_creation = false and ns_reconciliation_id_array is not null
                            then '02.01 match with issues: amount not matching, manual NS entry'
                        else '02.00 match with issues: amount not matching'
                    end
            /*03 platform onyl*/
            when has_platform = true and has_ns = false
                then
                    case
                        when is_tms_reconciled = false then '03.01 platform only: not tms reconciled'
                        else '03.00 platform only'
                    end

            /*04 NS onyl*/
            when has_platform = false and has_ns = true
                then
                    case
                        when is_payment_statement_ns_invoice then '04.03 ns only: payment statement invoice'
                        when ns_invoice_id is null and ns_reconciliation_id is null then '04.01 ns only: invoice_id and reconciliation_id are null'
                        when
                            ns_invoice_id is null and tms_direction_array[0] = 'INCOMING'
                            and ns_manual_upload_or_gp_payment
                            and tms_tags_match_expected
                            then '04.02.01 ns only: manual upload GP pay-in (TMS Incoming)'
                        when ns_invoice_id is null and tms_direction_array[0] = 'INCOMING' then '04.02.02 ns only: invoice_id is null (TMS Incoming)'
                        when ns_invoice_id is null and tms_direction_array[0] = 'OUTGOING' then '04.02.03 ns only: invoice_id is null (TMS Outgoing)'
                        when
                            array_to_string(ns_external_id_prefix_array, ',') like '%GP_PAYOUT_IC_PARENT'
                            or array_to_string(ns_external_id_prefix_array, ',') like '%GP_PAYOUT'
                            then '04.04 ns only: manual inputs as payout'
                        else '04.00 ns only'
                    end

            else '99: other'
        end as match_case_description,
        -- Numerics
        amount_usd,
        amount_lc,
        ns_amount_usd,
        ns_amount_lc,
        diff_lc,
        diff_usd,

        -- Booleans
        is_tms_reconciled,
        is_amount_consistent,
        is_ns_automated_creation,

        -- Dates
        ns_transaction_date,
        ns_posting_date,

        -- Timestamps
        tms_transaction_at,
        paid_at,
        money_received_at,
        issued_at,
        invoice_updated_at,

        -- Semi-structured data
        ns_journal_entry_id_array,
        ns_external_id_prefix_array,
        ns_external_id_suffix_array,
        ns_reconciliation_id_array,
        ns_transaction_id_array,
        ns_created_by_email_array,
        ns_posting_date_array,
        ns_account_number_array,
        tms_direction_array,
        tms_reconciliation_tag_array
    from unioned_platform_and_netsuite_enriched
)

select * from final
