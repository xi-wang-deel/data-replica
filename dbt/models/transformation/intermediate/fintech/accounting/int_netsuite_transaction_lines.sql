-- int_netsuite_transaction_lines

{{
  config(
    materialized = 'table',
    unique_key = 'unique_key',
    schema = 'fintech',
    tags = ['hourly']
  )
}}

with stg_netsuite_deel__transaction_lines as (
    select
        *,
        iff(memo like 'https://admin.deel.network/invoices/single%', replace(memo, 'https://admin.deel.network/invoices/single/', ''), null)::string
            as admin_link_invoice_id,
        iff(memo like 'Client deposit%', replace(memo, 'Client deposit ', ''), null)::string as client_deposit_invoice_id,
        coalesce(admin_link_invoice_id, client_deposit_invoice_id, custcol_original_deposit_invoiceid, custcol_deal_inv_number)
            as transaction_line_invoice_id
    from {{ ref('stg_netsuite_deel__transaction_lines') }}
),

stg_netsuite_deel__currency_rate as (
    select *
    from {{ ref('stg_netsuite_deel__currency_rate') }}
    qualify row_number() over (partition by base_currency_id, transaction_currency_id, effective_date order by last_modified_date desc) = 1
),

final as (
    select
        -- IDs
        tl.unique_key,
        nsacc.account_number as account_number,
        nsacc.parent_account_number,
        t.reconciliation_id,
        t.invoice_id,
        t.journal_entry_id,
        t.transaction_id,
        tl.transaction_line_id,
        t.manual_transaction_pair_id,
        tl.entity_id,
        tl.transaction_line_invoice_id,
        tl.subsidiary_id,
        t.entity_id as transaction_entity_id,
        t.reversal_transaction_id,
        cu.custentity_deel_legacy_id as legacy_profile_id,
        cu.external_id_type as customer_external_id_type,
        cu.external_id as customer_external_id,
        et.external_id_type as employee_external_id_type,
        et.external_id as employee_external_id,
        ve.external_id_type as vendor_external_id_type,
        ve.external_id as vendor_external_id,
        case
            when cu.external_id_type in ('contractor', 'client') then cu.external_id
            when et.external_id_type in ('internal_contractor') then split_part(et.external_id, ':', 2)
            when ve.external_id_type in ('vendor') then split_part(ve.external_id, ':', 2)
        end as unified_profile_id,
        coalesce(unified_profile_id, cu.custentity_deel_legacy_id) as profile_id,
        iff(cu.external_id_type in ('organization'), cu.external_id, null) as organization_id,
        case
            when cu.details_external_id is null and et.external_id is null then cu.custentity_deel_legacy_id
            when cu.details_external_id is null then regexp_substr(et.external_id, '[0-9]+')
            else regexp_substr(cu.details_external_id, '[0-9]+')
        end as internal_org_id,
        t.original_credited_invoice_id,


        -- Strings
        nsacc.account_description,
        nsacc.account_name,
        nsacc.account_type,
        nsacc.subsidiary_name as account_subsidiary_name,
        nsacc.subsidiary_full_name as account_subsidiary_full_name,
        nsacc.account_category,
        c.symbol as currency,
        c2.symbol as subsidiary_currency,
        t.memo as transaction_memo,
        tl.memo as transaction_line_memo,
        e.email as created_by_email,
        sub.subsidiary_name as transaction_subsidiary_name,
        sub.subsidiary_full_name as transaction_subsidiary_full_name,
        ve_tr.entity_name as transaction_entity_name,
        ve.entity_name as vendor_entity_name,
        ast.approval_status_name as approval_status_name,

        -- Numerics
        tl.net_amount * -1 as lc_amount,
        round((tl.net_amount * t.exchange_rate), 2) * -1 as usd_amount,
        case
            when
                (round(lc_amount, 2) = round(usd_amount, 2) and subsidiary_currency is not null) or (currency != subsidiary_currency)
                then round((usd_amount * crt.exchange_rate), 2)
            else lc_amount
        end as subsidiary_currency_amount,
        1 / nullif(t.exchange_rate, 0) as fx_rate,
        t.exchange_rate as lc_fx_rate,
        crt.exchange_rate as subsidiary_currency_fx_rate,
        t.external_id,
        iff(t.external_id like '%:%', split_part(t.external_id, ':', 1), t.external_id) as external_id_prefix,
        iff(t.external_id like '%:%', split_part(t.external_id, ':', 2), null) as external_id_suffix,
        t.link_to_inv,
        -- Booleans
        iff(created_by_email = 'felix@deel.com', true, false) as is_ns_automated_creation,
        case
            when t.is_manual_transaction_matching = 'T' then true
            when t.is_manual_transaction_matching = 'F' then false
        end as is_manual_transaction_matching,

        -- Dates
        t.transaction_date,
        t.reversal_date,
        ap.posting_date,

        -- Timestamps
        t.created_at as transaction_created_at,
        tl._fivetran_synced

        -- Semi-structured data

    from
        stg_netsuite_deel__transaction_lines as tl
        left join {{ ref('stg_netsuite_deel__transactions') }} as t
            on tl.transaction_id = t.transaction_id
        left join {{ ref('stg_netsuite_deel__approval_status') }} as ast
            on t.approval_status_id = ast.approval_status_id
        left join {{ ref('int_netsuite_accounts') }} as nsacc
            on tl.account_id = nsacc.account_id
        left join {{ ref('stg_netsuite_deel__currencies') }} as c
            on t.currency_id = c.currency_id
        left join {{ ref('stg_netsuite_deel__employee') }} as e
            on t.created_by_employee_id = e.employee_id
        left join {{ ref('stg_netsuite_deel__accounting_period') }} as ap
            on t.posting_period_id = ap.posting_period_id
        left join {{ ref('stg_netsuite_deel__subsidiary') }} as sub
            on tl.subsidiary_id = sub.subsidiary_id

        /* join for the internal_org_id*/
        left join {{ ref('stg_netsuite_deel__employee') }} as et
            on tl.entity_id = et.employee_id
        left join {{ ref('stg_netsuite_deel__customer') }} as cu
            on tl.entity_id = cu.customer_id
        left join {{ ref('stg_netsuite_deel__vendor') }} as ve
            on tl.entity_id = ve.vendor_id
        left join {{ ref('stg_netsuite_deel__vendor') }} as ve_tr
            on t.entity_id = ve_tr.vendor_id

        left join {{ ref('stg_netsuite_deel__accounting_book_subsidiaries') }} as abs
            on sub.subsidiary_id = abs.subsidiary_id and abs.accounting_book = 2
        left join {{ ref ('stg_netsuite_deel__currencies') }} as c2
            on abs.currency_id = c2.currency_id
        left join stg_netsuite_deel__currency_rate as crt
            on
                abs.currency_id = crt.base_currency_id
                and abs.primary_currency_id = crt.transaction_currency_id
                and ap.posting_date = crt.effective_date

)

select *
from final
