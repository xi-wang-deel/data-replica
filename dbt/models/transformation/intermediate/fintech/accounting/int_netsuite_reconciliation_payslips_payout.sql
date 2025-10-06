-- int_netsuite_reconciliation_payslips_payout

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
        end as product_type
    from {{ ref('int_netsuite_transaction_lines') }}
    where
        account_number in ('210501', '210504', '210505')
        and reversal_date is null
        and usd_amount < 0
),

fintech_payout_payslip as (
    select
        *,
        reconciliation_id_array[0]::string as reconciliation_id
    from {{ ref('int_fintech_payout_payslip') }}
    qualify
    /*the finance model allows duplicates, accounting model should try to represent as close as possible a 1:1 comparison */
        row_number() over (partition by payslip_id order by payslip_published_at) = 1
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
        itr.is_processed as tms_is_processed,
        array_agg(distinct itt.direction) as tms_direction_array,
        array_agg(distinct trt.name) as tms_reconciliation_tag_array
    from {{ ref('int_treasury_transactions') }} as itt
        left join {{ ref('int_treasury_reconciliations') }} as itr
            on itt.reconciliation_id = itr.reconciliation_id
        left join treasury_reconciliation_tags as trt
            on itt.reconciliation_id = trt.reconciliation_id
    group by all
),

reconciliation_id__payslips_id as (/* list payslip_id and reconciliation_id*/
    select distinct
        u.payslip_id,
        f.value::string as reconciliation_id
    from fintech_payout_payslip as u,
        lateral flatten(input => u.reconciliation_id_array) as f
),

netsuite_transaction_lines_enriched as (
    select
        l.*,
        rp.payslip_id
    from int_netsuite_transaction_lines as l
        left join reconciliation_id__payslips_id as rp
            on l.reconciliation_id = rp.reconciliation_id
),

fintech_payout_liabilities as (
    select *
    from {{ ref('int_fintech_payout_liabilities') }}
    where
        payout_package_payout_type = 'GP_LIABILITIES'
),

netsuite__payslip_id as (/*aggregate NS per payslip*/
    select
        payslip_id,

        array_agg(distinct journal_entry_id) as ns_journal_entry_id_array,
        array_agg(distinct external_id_prefix) as ns_external_id_prefix_array,
        array_agg(distinct external_id_suffix) as ns_external_id_suffix_array,
        array_agg(distinct reconciliation_id) as ns_reconciliation_id_array,
        array_agg(distinct transaction_id) as ns_transaction_id_array,
        array_agg(distinct payslip_id) as ns_payslip_id_array,
        array_agg(distinct created_by_email) as ns_created_by_email_array,
        array_agg(distinct posting_date) as ns_posting_date_array,
        array_agg(distinct account_number) as ns_account_number_array,

        ns_journal_entry_id_array[0]::string as ns_journal_entry_id,
        ns_external_id_prefix_array[0]::string as ns_external_id_prefix,
        ns_external_id_suffix_array[0]::string as ns_external_id_suffix,
        ns_reconciliation_id_array[0]::string as ns_reconciliation_id,
        ns_transaction_id_array[0]::string as ns_transaction_id,
        ns_payslip_id_array[0]::string as ns_payslip_id,

        sum(usd_amount) as ns_amount_usd,
        sum(lc_amount) as ns_amount_lc,
        min(transaction_date) as ns_transaction_date,
        min(posting_date) as ns_posting_date,
        min(reversal_date) as ns_reversal_date,
        boolor_agg(is_ns_automated_creation) as is_ns_automated_creation

    from netsuite_transaction_lines_enriched
    where
        external_id_prefix like '%GP_PAYOUT_IC_PARENT'
        or external_id_prefix like '%GP_PAYOUT'
    group by all
),

netsuite__reconciliation_id as (/*aggregate NS per reconciliation */
    select
        reconciliation_id as ns_reconciliation_id,

        array_agg(distinct journal_entry_id) as ns_journal_entry_id_array,
        array_agg(distinct external_id_prefix) as ns_external_id_prefix_array,
        array_agg(distinct external_id_suffix) as ns_external_id_suffix_array,
        array_agg(distinct transaction_id) as ns_transaction_id_array,
        array_agg(distinct payslip_id) as ns_payslip_id_array,
        array_agg(distinct created_by_email) as ns_created_by_email_array,
        array_agg(distinct posting_date) as ns_posting_date_array,
        array_agg(distinct account_number) as ns_account_number_array,

        ns_journal_entry_id_array[0]::string as ns_journal_entry_id,
        ns_external_id_prefix_array[0]::string as ns_external_id_prefix,
        ns_external_id_suffix_array[0]::string as ns_external_id_suffix,
        ns_transaction_id_array[0]::string as ns_transaction_id,
        ns_payslip_id_array[0]::string as ns_payslip_id,

        sum(usd_amount) as ns_amount_usd,
        sum(lc_amount) as ns_amount_lc,
        min(transaction_date) as ns_transaction_date,
        min(posting_date) as ns_posting_date,
        min(reversal_date) as ns_reversal_date,
        boolor_agg(is_ns_automated_creation) as is_ns_automated_creation

    from netsuite_transaction_lines_enriched
    where
        external_id_prefix like '%GP_PAYOUT_IC_PARENT'
        or external_id_prefix like '%GP_PAYOUT'
    group by all
),

platform_payslip_id_joined as (/* join platform + ns, using the payslip_id */
    select
        -- IDs
        p.payslip_id,
        p.payout_package_id::string as payout_package_id,
        ns.ns_journal_entry_id,
        ns.ns_reconciliation_id,
        p.reconciliation_id,

        -- Strings
        'payslip_payslip' as source,
        p.match_case_description as payslip_match_case_description,

        -- Numerics
        iff(p.is_tms_reconciled = true, p.tms_amount_usd, p.payout_package_amount_usd) as amount_usd,
        iff(p.is_tms_reconciled = true, p.tms_amount, p.payout_package_amount) as amount_lc,
        ns.ns_amount_usd,
        ns.ns_amount_lc,
        abs(round(amount_lc + coalesce(ns.ns_amount_lc, 0), 2)) as diff_lc,
        diff_lc * div0(amount_usd, amount_lc) as diff_usd,

        -- Booleans
        iff(p.reconciliation_id is not null, true, false) as is_tms_reconciled,
        coalesce(abs(diff_usd) <= 5, false) as is_amount_consistent,
        ns.is_ns_automated_creation,
        p.is_duplicate_payslip,
        p.is_payroll_test,
        p.is_payslip_with_payroll_test,

        -- Dates
        ns.ns_transaction_date,
        ns.ns_posting_date,

        -- Timestamps
        p.payslip_published_at,
        p.tms_transaction_created_date,

        -- Semi-structured data
        ns.ns_journal_entry_id_array,
        ns.ns_external_id_prefix_array,
        ns.ns_external_id_suffix_array,
        ns.ns_reconciliation_id_array,
        ns.ns_transaction_id_array,
        ns.ns_payslip_id_array,
        ns.ns_created_by_email_array,
        ns.ns_posting_date_array,
        ns.ns_account_number_array
    from fintech_payout_payslip as p
        inner join netsuite__payslip_id as ns
            on p.payslip_id = ns.payslip_id
),

platform_reconciliation_id_joined as (/* join platform + ns, using the reconciliation_id */
    select
        -- IDs
        p.payslip_id,
        p.payout_package_id::string as payout_package_id,
        ns.ns_journal_entry_id,
        ns.ns_reconciliation_id,
        p.reconciliation_id,

        -- Strings
        'payslip_reconciliation' as source,
        p.match_case_description as payslip_match_case_description,

        -- Numerics
        iff(p.is_tms_reconciled = true, p.tms_amount_usd, p.payout_package_amount_usd) as amount_usd,
        iff(p.is_tms_reconciled = true, p.tms_amount, p.payout_package_amount) as amount_lc,
        ns.ns_amount_usd,
        ns.ns_amount_lc,
        abs(round(amount_lc + coalesce(ns.ns_amount_lc, 0), 2)) as diff_lc,
        div0(diff_lc * amount_usd, amount_lc) as diff_usd,

        -- Booleans
        iff(p.reconciliation_id is not null, true, false) as is_tms_reconciled,
        coalesce(abs(diff_usd) <= 5, false) as is_amount_consistent,
        ns.is_ns_automated_creation,
        p.is_duplicate_payslip,
        p.is_payroll_test,
        p.is_payslip_with_payroll_test,

        -- Dates
        ns.ns_transaction_date,
        ns.ns_posting_date,

        -- Timestamps
        p.payslip_published_at,
        p.tms_transaction_created_date,

        -- Semi-structured data
        ns.ns_journal_entry_id_array,
        ns.ns_external_id_prefix_array,
        ns.ns_external_id_suffix_array,
        to_array(ns.ns_reconciliation_id) as ns_reconciliation_id_array,
        ns.ns_transaction_id_array,
        ns.ns_payslip_id_array,
        ns.ns_created_by_email_array,
        ns.ns_posting_date_array,
        ns.ns_account_number_array
    from fintech_payout_payslip as p
        left join netsuite__reconciliation_id as ns
            on p.reconciliation_id = ns.ns_reconciliation_id
    where
        /*to avoid double count, prioritize first the paysip_id, and try the reconciliation_id only for cases where the first join wasn't possible*/
        not exists (
            select 1
            from platform_payslip_id_joined as jp
            where
                p.payslip_id = jp.payslip_id
        )
),

platform_liabilities_joined as (
    select
        -- IDs
        null as payslip_id,
        payout_package_id::string as payout_package_id,
        null as ns_journal_entry_id,
        null as ns_reconciliation_id,
        tms_reconciliation_id as reconciliation_id,

        -- Strings
        'liabilities' as source,
        null as payslip_match_case_description,

        -- Numerics
        sum(payout_package_amount_usd) as amount_usd,
        sum(payout_package_amount_lc) as amount_lc,
        null as ns_amount_usd,
        null as ns_amount_lc,
        abs(round(amount_lc + coalesce(ns_amount_lc, 0), 2)) as diff_lc,
        diff_lc * div0(amount_usd, amount_lc) as diff_usd,

        -- Booleans
        is_tms_reconciled as is_tms_reconciled,
        null as is_amount_consistent,
        null as is_ns_automated_creation,
        null as is_duplicate_payslip,
        null as is_payroll_test,
        null as is_payslip_with_payroll_test,

        -- Dates
        null as ns_transaction_date,
        null as ns_posting_date,

        -- Timestamps
        payout_package_created_at as payslip_published_at,
        transaction_created_at as tms_transaction_created_date,

        -- Semi-structured data
        null as ns_journal_entry_id_array,
        null as ns_external_id_prefix_array,
        null as ns_external_id_suffix_array,
        null as ns_reconciliation_id_array,
        null as ns_transaction_id_array,
        null as ns_payslip_id_array,
        null as ns_created_by_email_array,
        null as ns_posting_date_array,
        null as ns_account_number_array
    from fintech_payout_liabilities
    group by all
),

unioned_platform as (/*union all platform joins*/
    select * from platform_payslip_id_joined
    union all
    select * from platform_reconciliation_id_joined
    union all
    select * from platform_liabilities_joined
),

netsuite_transaction_in_platform as (/*list all NS transaction_id with a platform pair*/
    select f.value::string as ns_transaction_id
    from unioned_platform as u,
        lateral flatten(input => u.ns_transaction_id_array) as f
),

fintech_payout_payslip__all_reconciliation_ids as (/*list all reconciliation_ids in the finance.fintech_payout_payslip model */
    select distinct f.value::string as reconciliation_id
    from fintech_payout_payslip as u,
        lateral flatten(input => u.reconciliation_id_array) as f
),

netsuite_only as (
    select
        -- IDs
        null as payslip_id,
        null as payout_package_id,
        ns.journal_entry_id as ns_journal_entry_id,
        ns.reconciliation_id as ns_reconciliation_id,
        tr.reconciliation_id as reconciliation_id,

        -- Strings
        'netsuite_only' as source,
        null as payslip_match_case_description,

        -- Numerics
        null as amount_usd,
        null as amount_lc,
        sum(ns.usd_amount) as ns_amount_usd,
        sum(ns.lc_amount) as ns_amount_lc,
        abs(round(amount_lc + coalesce(ns_amount_lc, 0), 2)) as diff_lc,
        diff_lc * div0(amount_usd, amount_lc) as diff_usd,

        -- Booleans
        null as is_tms_reconciled,
        null as is_amount_consistent,
        ns.is_ns_automated_creation,
        null as is_duplicate_payslip,
        null as is_payroll_test,
        null as is_payslip_with_payroll_test,

        -- Dates
        ns.transaction_date as ns_transaction_date,
        ns.posting_date as ns_posting_date,

        -- Timestamps
        null as payslip_published_at,
        null as tms_transaction_created_date,

        -- Semi-structured data
        to_array(ns.journal_entry_id) as ns_journal_entry_id_array,
        to_array(ns.external_id_prefix) as ns_external_id_prefix_array,
        to_array(ns.external_id_suffix) as ns_external_id_suffix_array,
        to_array(ns.reconciliation_id) as ns_reconciliation_id_array,
        to_array(ns.transaction_id) as ns_transaction_id_array,
        to_array(ns.payslip_id) as ns_payslip_id_array,
        to_array(ns.created_by_email) as ns_created_by_email_array,
        to_array(ns.posting_date) as ns_posting_date_array,
        to_array(ns.account_number) as ns_account_number_array
    from netsuite_transaction_lines_enriched as ns
        left join int_treasury_transactions as tr
            on ns.reconciliation_id = tr.reconciliation_id
    where
        not exists (
            select 1
            from netsuite_transaction_in_platform as t
            where
                ns.transaction_id = t.ns_transaction_id
        )
    group by all
),

unioned_platform_and_netsuite as (/*final union all*/
    select * from netsuite_only
    union all
    select * from unioned_platform
),

unioned_platform_and_netsuite_transaction_lines_enriched as (/*enrich final union with platform data*/
    select
        u.*,
        itt.tms_deel_platform_type,
        itt.tms_direction_array,
        itt.tms_reconciliation_tag_array,
        itt.tms_is_processed,
        coalesce(u.payslip_id::string, u.payout_package_id::string) is not null as has_payslip,
        u.ns_journal_entry_id is not null as has_ns,
        par.reconciliation_id is not null as is_reconciliation_in_platform_model,
        array_size(u.reconciliation_id) > 1 as has_many_rec
    from unioned_platform_and_netsuite as u
        left join int_treasury_transactions as itt
            on coalesce(u.ns_reconciliation_id, u.reconciliation_id) = itt.reconciliation_id
        left join fintech_payout_payslip__all_reconciliation_ids as par
            on coalesce(u.ns_reconciliation_id, u.reconciliation_id) = par.reconciliation_id
),

final as (
    select
        -- IDs
        {{ dbt_utils.generate_surrogate_key(['payslip_id', 'payout_package_id', 'reconciliation_id', 'ns_journal_entry_id_array']) }}
            as unique_key,
        payslip_id,
        payout_package_id,
        round(coalesce(reconciliation_id, ns_reconciliation_id), 0)::string as reconciliation_id,
        ns_journal_entry_id,

        -- Strings
        source,
        payslip_match_case_description,
        tms_deel_platform_type,
        case
            /* 01. match without issues*/
            when (abs(diff_lc) <= 1 and abs(diff_usd) <= 1) or has_payslip = true and has_ns = true then '01.01 match without issues: LC and USD'
            when (abs(diff_lc) <= 1 or abs(diff_usd) <= 1) or has_payslip = true and has_ns = true then '01.01 match without issues: LC or USD'

            /* 02. match without issues*/
            when (abs(diff_lc) > 1 or abs(diff_usd) > 1) and has_payslip = true and has_ns = true
                then
                    case
                        when has_many_rec = true then '02.01 match with issues: payslip reconcilied with +2 TMS'
                        when is_duplicate_payslip = true then '02.01 match with issues: duplicated payslip'
                        else '02.00 match with issues'
                    end

            /*03. platform only*/
            when has_payslip = true and has_ns = false
                then
                    case
                        when left(payslip_match_case_description, 02) = '01' then '03.01.01 platform only: match case 01'
                        when left(payslip_match_case_description, 02) = '02' then '03.01.02 platform only: match case 02'
                        when left(payslip_match_case_description, 02) = '03' then '03.01.03 platform only: match case 03'
                        when left(payslip_match_case_description, 02) = '04' then '03.01.04 platform only: match case 04'
                        when is_payroll_test = true then '03.02 platform only: payroll test'
                        when has_many_rec = true then '03.03 platform only: payslip reconcilied with +2 TMS'
                        when is_duplicate_payslip = true then '03.04 platform only: duplicated payslip'
                        when source = 'liabilities' then '03.05 platform only: liabilities'
                        else '03.00 platform only'
                    end

            /*04. ns only*/
            when has_payslip = false and has_ns = true
                then
                    case
                        when
                            ns_reconciliation_id is null and ns_external_id_prefix_array[0] = 'INVOICE_ISSUED_AUTOMATION'
                            then '04.01.02 ns only: without reconciliation_id, invoice issued'
                        when
                            ns_reconciliation_id is null and ns_external_id_prefix_array[0] = 'CLIENT_BALANCE_REFUND'
                            then '04.01.02 ns only: without reconciliation_id, client balance refund'
                        when ns_reconciliation_id is null then '04.01.01 ns only: without reconciliation_id'
                        when tms_deel_platform_type = 'Payslip' and tms_is_processed = false then '04.05 ns only: tms failed or returned'
                        when
                            tms_deel_platform_type is null and ns_reconciliation_id is not null and tms_reconciliation_tag_array[0] is null
                            then '04.02.01 ns only: reconciliation without type and tag'
                        when
                            tms_deel_platform_type is null
                            and ns_reconciliation_id is not null
                            and lower(tms_reconciliation_tag_array[0]::string) = 'test'
                            then '04.02.02 ns only: tms test tag'
                        when
                            tms_deel_platform_type is null and ns_reconciliation_id is not null
                            then '04.02.00 ns only: has rec with null platform_type'
                        when is_ns_automated_creation = false then '04.03 ns only: manual NS'
                        when
                            is_reconciliation_in_platform_model = true
                            then '04.04 ns only: reconciliation_id not joined, but exists in reconciliation_id_array'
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
        is_duplicate_payslip,
        is_payroll_test,
        is_payslip_with_payroll_test,

        -- Dates
        ns_transaction_date,
        ns_posting_date,

        -- Timestamps
        payslip_published_at,
        tms_transaction_created_date,

        -- Semi-structured data
        ns_journal_entry_id_array,
        ns_external_id_prefix_array,
        ns_external_id_suffix_array,
        ns_reconciliation_id_array,
        ns_transaction_id_array,
        ns_payslip_id_array,
        ns_created_by_email_array,
        ns_posting_date_array,
        ns_account_number_array,
        tms_direction_array,
        tms_reconciliation_tag_array

    from unioned_platform_and_netsuite_transaction_lines_enriched
)

select * from final
