-- rpt_revenue_reconciliation

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'revenue_reconciliation',
    tags = ['daily'],
    enabled = false
) }}

with revenue_stream_mapping as (
    select
        m.revenue_stream_id,
        m.netsuite_account_number as ns_account_number,
        m.is_primary_netsuite_account_number as is_primary_ns_account_number,
        rs.new_revenue_stream as revenue_stream_name
    from {{ ref('revenue_reconciliation_mapping') }} as m
        left join {{ ref('dim_revenue_stream') }} as rs
            on m.revenue_stream_id = rs.revenue_stream_id
),

fr_data_with_invoices as (
    select
        'fact_revenues' as source,
        fr.revenue_stream_id,
        m.ns_account_number,
        m.is_primary_ns_account_number,

        -- entry identifiers
        fr.invoice_id,
        listagg(fr.revenue_key, ',') within group (order by fr.revenue_date) as list_revenue_keys,
        count(*) > 1 as has_multiple_transactions,

        --revenue data
        date_trunc(day, fr.revenue_date) as revenue_date,
        sum(coalesce(fr.revenue_in_local_currency, 0)) as fr_lc_amount,
        sum(coalesce(fr.revenue_in_usd, 0)) as fr_usd_amount,
        listagg(distinct fr.currency, ', ') as fr_currency,
        listagg(distinct fr.fx_rate, ', ') as fr_fx_rate

    from {{ ref('fact_revenues') }} as fr
        inner join revenue_stream_mapping as m
            on
                fr.revenue_stream_id = m.revenue_stream_id
                and m.revenue_stream_id is not null -- only include revenue streams in the mapping

    where fr.invoice_id is not null

    group by all
    having (fr_lc_amount != 0 or fr_usd_amount != 0)
),

fr_data_no_invoices as (
    select
        'fact_revenues' as source,
        fr.revenue_stream_id,
        m.ns_account_number,
        m.is_primary_ns_account_number,

        -- identifiers
        null as invoice_id,
        fr.revenue_key as list_revenue_keys,
        false as has_multiple_transactions,

        -- revenue data
        date_trunc(day, fr.revenue_date) as revenue_date,
        coalesce(fr.revenue_in_local_currency, 0) as fr_lc_amount,
        coalesce(fr.revenue_in_usd, 0) as fr_usd_amount,
        fr.currency::string as fr_currency,
        fr.fx_rate::string as fr_fx_rate

    from {{ ref('fact_revenues') }} as fr
        inner join revenue_stream_mapping as m
            on
                fr.revenue_stream_id = m.revenue_stream_id
                and m.revenue_stream_id is not null -- only include revenue streams in the mapping

    where
        invoice_id is null
        and (fr_lc_amount != 0 or fr_usd_amount != 0)

),

fr_data as (
    select * from fr_data_with_invoices
    union all
    select * from fr_data_no_invoices
),

ns_data_raw as (
    select *
    from {{ ref('int_netsuite_transaction_lines') }} as tl
    where
        reversal_date is null
        and exists (select 1 from revenue_stream_mapping as rsm where tl.account_number = rsm.ns_account_number::string)
),

ns_data_with_invoices as (
    select
        'netsuite' as source,
        account_number as ns_account_number,

        -- entry identifiers
        invoice_id,
        listagg(transaction_id, ',') within group (order by transaction_date) as list_ns_transaction_ids,
        count(*) > 1 as has_multiple_transactions,
        listagg(unique_key, ',') within group (order by transaction_date) as list_ns_transaction_line_unique_keys,
        listagg(journal_entry_id, ',') within group (order by transaction_date) as list_ns_journal_entry_ids,

        --revenue data
        min(transaction_date) as ns_transaction_date,
        sum(coalesce(lc_amount, 0)) as ns_lc_amount,
        sum(coalesce(usd_amount, 0)) as ns_usd_amount,
        listagg(distinct currency, ', ') as ns_currency,
        listagg(distinct fx_rate, ', ') as ns_fx_rate


    from ns_data_raw
    where invoice_id is not null

    group by all
    having (ns_lc_amount != 0 or ns_usd_amount != 0)
),

ns_data_no_invoices as (
    select
        'netsuite' as source,
        account_number,

        -- entry identifiers
        null as invoice_id,
        transaction_id::string as list_ns_transaction_ids,
        false as has_multiple_transactions,
        unique_key::string as list_ns_tranaction_line_unique_keys,
        journal_entry_id::string as list_ns_journal_entry_ids,

        --revenue data
        transaction_date as ns_transaction_date,
        lc_amount as ns_lc_amount,
        usd_amount as ns_usd_amount,
        currency::string as ns_currency,
        fx_rate::string as ns_fx_rate

    from ns_data_raw
    where
        invoice_id is null
        and (ns_lc_amount != 0 or ns_usd_amount != 0)
),

ns_data as (
    select * from ns_data_with_invoices
    union all
    select * from ns_data_no_invoices
),

rev_union as (
    select
        source,
        ns_account_number,
        invoice_id
    from fr_data_with_invoices
    union all
    select
        source,
        ns_account_number,
        invoice_id
    from ns_data_with_invoices
),

match_base as (
    select
        ns_account_number,
        invoice_id,
        iff(count(distinct source) = 2, 'both', min(source)) as source
    from rev_union
    group by all
),

match_fill as (
    -- add rows for no invoice data
    -- enrich data from each source
    -- includes fr_only and ns_only
    select
        coalesce(mb.ns_account_number, fr.ns_account_number, ns.ns_account_number) as ns_account_number,
        coalesce(mb.source, fr.source, ns.source) as source,
        mb.invoice_id,
        fr.list_revenue_keys,
        ns.list_ns_transaction_ids,
        ns.list_ns_transaction_line_unique_keys,
        ns.list_ns_journal_entry_ids,
        fr.revenue_date as fr_revenue_date,
        fr.fr_lc_amount,
        fr.fr_usd_amount,
        fr.fr_currency,
        fr.fr_fx_rate,
        ns.ns_transaction_date as ns_revenue_date,
        ns.ns_lc_amount,
        ns.ns_usd_amount,
        ns.ns_currency,
        ns.ns_fx_rate

    from match_base as mb
        full join fr_data as fr
            on
                mb.ns_account_number = fr.ns_account_number
                and mb.invoice_id = fr.invoice_id
        full join ns_data as ns
            on
                mb.ns_account_number = ns.ns_account_number
                and mb.invoice_id = ns.invoice_id

    -- when the source is fact_revenues only, only keep the row where is_primary_ns_account_number
    -- this matters when 1 revenue stream is mapped to many netsuite account numbers
    where iff(coalesce(mb.source, fr.source, ns.source) = 'fact_revenues', fr.is_primary_ns_account_number = true, true)
),

match_enrich as (
    select
        mf.*,

        listagg(rsm.revenue_stream_name, ' + ') as revenue_stream_name,

        {{ dbt_utils.generate_surrogate_key(['mf.source', 'mf.ns_account_number', 'mf.list_revenue_keys',
        'mf.list_ns_transaction_line_unique_keys']) }} as primary_key

    from match_fill as mf
        left join revenue_stream_mapping as rsm
            on mf.ns_account_number = rsm.ns_account_number
    group by all
),

final as (
    select
        *,

        -- singular field for usd_amount, assumes FR is correct
        coalesce(fr_usd_amount, ns_usd_amount) as usd_amount_estimate,

        -- comparison booleans
        fr_revenue_date = ns_revenue_date as is_revenue_date_match,
        date_trunc(month, fr_revenue_date) = date_trunc(month, ns_revenue_date) as is_revenue_year_month_match,

        fr_usd_amount = ns_usd_amount as is_usd_amount_match,
        fr_lc_amount = ns_lc_amount as is_lc_amount_match,

        abs(fr_usd_amount - ns_usd_amount) <= 1 as is_usd_amount_approximate_match,
        abs(fr_lc_amount - ns_lc_amount) <= 1 as is_lc_amount_approximate_match,

        fr_currency = ns_currency as is_currency_match,
        -- FR's fx rate is rounded to 5 decimals
        abs(try_to_double(fr_fx_rate) - try_to_double(ns_fx_rate)) <= 0.00001 as is_fx_rate_match,

        -- match cases
        case
            when invoice_id is null and usd_amount_estimate >= 0 then 'Case 9: no invoice ID and positive revenue'
            when invoice_id is null and usd_amount_estimate < 0 then 'Case 10: no invoice ID and negative revenue'
            when source = 'fact_revenues' then 'Case 7: fact_revenues only'
            when source = 'netsuite' then 'Case 8: netsuite only'
            when is_revenue_date_match = true and is_usd_amount_approximate_match = true then 'Case 1: date match, USD revenue match'
            when is_revenue_date_match = true and is_lc_amount_approximate_match = true then 'Case 2: date match, LC revenue match'
            when is_revenue_date_match = true then 'Case 3: date match, revenue mismatch'
            when is_revenue_date_match = false and is_usd_amount_approximate_match = true then 'Case 4: date mismatch, USD revenue match'
            when is_revenue_date_match = false and is_lc_amount_approximate_match = true then 'Case 5: date mismatch, LC revenue match'
            when
                is_revenue_date_match = false and is_usd_amount_approximate_match = false and is_lc_amount_approximate_match = false
                then 'Case 6: date mismatch, revenue mismatch'
            else 'Case 99: other'
        end as match_case_description,

        -- substring(match_case_description, 5, 3) as match_case,
        regexp_substr(match_case_description, 'Case (\\d+):.*', 1, 1, 'e')::int as match_case

    from match_enrich
)

select * from final
