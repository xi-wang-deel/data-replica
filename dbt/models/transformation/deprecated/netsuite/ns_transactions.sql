{{ config(
    materialized = "incremental",
    schema = "netsuite",
    tags = ["netsuite", "hourly"],
    enabled = false,
    unique_key = "journal_entry_key",
    on_schema_change = "sync_all_columns",
    post_hook = "
      update {{ this }} t
      set t.deleted_at = ifnull(s.date_deleted, s._fivetran_synced)
      from {{ source('netsuite', 'transactions') }} s
      where
          s.transaction_id = t.transaction_id
          and t.deleted_at is null
          and (s.date_deleted is not null or s._fivetran_deleted = true)
    "
) }}


with entry_types as (
    select distinct
        try_cast(result:providerId::varchar as int) as ns_transaction_id,
        type,
        lower(split(entity, '_')[0]::string) as entity_name
    from {{ source('deel_accounting', 'journalentries') }}
    where deletedat is null and ns_transaction_id is not null
),

new_transactions as (
    select transaction_id
    from {{ source('netsuite', 'transactions') }}
    {% if is_incremental() %}
    where _fivetran_synced > (select max(updated_at) from {{ this }}) 
    {% endif %}

    union
    select transaction_id
    from {{ source('netsuite', 'transaction_lines') }}
    {% if is_incremental() %}
    where _fivetran_synced > (select max(updated_at) from {{ this }}) 
    {% endif %}
)

select
    t.transaction_id,
    tl.transaction_line_id,
    t.tranid as journal_entry_id,
    t.journal_type_id,

    je.entity_name,
    nullif(regexp_replace(t.transaction_extid, '[^0-9]+'), '')::int as entity_id,
    nullif(coalesce(regexp_replace(cus.deel_legacy_id, '[^0-9]+'), regexp_replace(ve.deel_legacy_id, '[^0-9]+')),'')::int as deel_platform_legal_entity_id,
    cus.customer_id,
    fa.advance_id as repayment_advance_id,

    je.type as je_event_type,
    invt.list_item_name as invoice_type,
    
    tl.memo as transaction_memo,
    t.status as transaction_status,
    lower(tl.non_posting_line) = 'yes' as is_transaction_non_posting,
    t.trandate as transaction_date,
    t.due_date as transaction_due_date,
    t.transaction_type as transaction_type,
    t.link_to_invoice,
    (lower(t.is_advanced_intercompany) = 'yes' or lower(t.is_intercompany) = 'yes') as is_transaction_intercompany,
    ap.ending as accounting_period_ending,
    ap.full_name as accounting_period_full_name,
    ap.name as accounting_period_name,
    lower(ap.is_adjustment) = 'yes' as is_accounting_period_adjustment,
    lower(ap.closed) = 'yes' as is_accounting_period_closed,
    ac.name as account_name,
    ac.type_name as account_type_name,
    ac.account_id as account_id,
    ac.accountnumber as account_number,
    lower(ac.is_leftside) = 't' as is_account_leftside,
    lower(ac.type_name) ilike 'accounts payable%' as is_accounts_payable,
    lower(ac.type_name) ilike 'accounts receivable%' as is_accounts_receivable,
    lower(ac.name) ilike '%intercompany%' as is_account_intercompany,
    coalesce(pa.name, ac.name) as parent_account_name,
    ia.income_account_id is not null as is_income_account,
    ea.expense_account_id is not null as is_expense_account,
    cus.companyname as customer_name,
    cus.country as customer_country,
    cus.date_first_order as customer_date_first_order,
    it.name as item_name,
    it.type_name as item_type_name,
    it.salesdescription as sales_description,
    vt.name as vendor_type_name,
    ve.vendor_id,
    ve.companyname as vendor_name,
    ve.create_date as vendor_create_date,
    cur.name as currency_name,
    cur.symbol as currency_symbol,
    de.name as department_name,
    sub.name as subsidiary_name,
    /*case
      when lower(ac.type_name) = 'income' or lower(ac.type_name) = 'other income' then -converted_amount_using_transaction_accounting_period
      else converted_amount_using_transaction_accounting_period
        end as converted_amount,
     */
    iff(lower(ac.type_name) = 'income' or lower(ac.type_name) = 'other income', -tl.amount, tl.amount) as transaction_amount,
    iff(lower(ac.type_name) = 'income' or lower(ac.type_name) = 'other income', -tl.amount_foreign, tl.amount_foreign) as transaction_amount_foreign,
    t.exchange_rate,
    {{ dbt_greatest(['t._fivetran_synced', 'tl._fivetran_synced']) }} as updated_at,
    {{ dbt_utils.generate_surrogate_key(['t.transaction_id', 'tl.transaction_line_id', 'je.type']) }} as journal_entry_key,

  -- Adding Mapping to Revenue Streams

    case
        when ac.accountnumber = '400006' then 1                                            -- AdvanceFee
        when ac.accountnumber = '400025' then 2                                             --Deel Card Delivery Fee
        --when when ac.accountnumber = '' then 3                                            --Deel Card Interchange - missing in NS
        when ac.accountnumber = '400027' then 4                                             --Deel New Card Fee
        when ac.accountnumber = '400002' then 5                                             -- Deel Shield
        --when ac.accountnumber = '' then 6                                                 -- dlocal missing in NS
        when ac.accountnumber = '400020' then 7                                             -- DPA Agreement
        when ac.accountnumber = '400007' then 8                                             -- Early Payout
        when ac.accountnumber = '400003' then 9                                             -- Eor Revenues
        when ac.accountnumber = '400005' then 10                                            -- Eor RevenuesGrid
        when ac.accountnumber = '400021' then 11                                            -- Deel Equipment Fee
        --when ac.accountnumber = '' then 12                                                -- fx Advance is Missing in NS
        when ac.accountnumber = '400028' then 13                                            -- fxDeel Cards
        when ac.accountnumber = '400029' then 14                                            -- fx Deel Card Spend
        --when ac.accountnumber = '' then 15                                                -- fxDeelCrypto
        when ac.accountnumber = '400008' then 16                                            -- fxPayinSpread / Exchange Fee - both are 1:1
        when ac.accountnumber = '400009' then 17                                            --fxPayoutSpread
        when ac.accountnumber = '400013' then 18                                            --PayinProviderFixed
        when ac.accountnumber = '400014' then 19                                            --payinProviderVariable
        when ac.accountnumber = '400053' then 20                                            --paymentFees
        --when ac.accountnumber = '' then 21                                                --payoneer
        --when ac.accountnumber = '' then 22                                                --payoneerBankTransfer
        when ac.accountnumber = '400015' then 23                                            --payoutExchangeFixed
        when ac.accountnumber = '400016' then 24                                            --payoutExchangeVariable
        when ac.accountnumber = '400017' then 25                                            --payoutProviderFixed
        when ac.accountnumber = '400018' then 26                                            --payoutProviderVariable
        --when ac.accountnumber = '' then 27                                                --paypal
        when ac.accountnumber = '400001'
        and tl.memo in ('SaaS fee', 'Deel service fees') then 28                            --saasFees
        when ac.accountnumber = '400001' and tl.memo = 'Deel transaction fee (%)' then 29   --serviceFees
        --when ac.accountnumber = '' then 30                                                --transferwiseFee
        --when ac.accountnumber = '' then 31                                                --transferwiseRevenue
        when ac.accountnumber = '400023' then 32                                            --sorted
        --when ac.accountnumber = '' then 33                                                --subrental
        when ac.accountnumber = '400001' and tl.memo = 'Deel premium fee' then 34           --deelPremium
        --when ac.accountnumber = '' then 36                                                --deelGlobalPayroll
        when ac.accountnumber = '400048' then 37                                            --roots
        --when ac.accountnumber = '400023' then 38                                          --eorImmigrationServices
    end as revenue_stream_id,
    coalesce(t.date_deleted, tl.date_deleted, iff(t._fivetran_deleted = true, t._fivetran_synced, null), iff(tl._fivetran_deleted = true, tl._fivetran_synced, null)) as deleted_at

from 
    {{ source('netsuite', 'transactions') }} as t
    left join {{ source('netsuite', 'transaction_lines') }} as tl
      on t.transaction_id = tl.transaction_id

    left join {{ source('netsuite', 'journal_type') }} as j
      on t.journal_type_id = j.list_id

    left join entry_types as je
      on t.transaction_id = je.ns_transaction_id

    left join {{ source('netsuite', 'invoice_type') }} as invt
      on t.invoice_type_id = invt.list_id

    /*left join transactions_with_converted_amounts as transactions_with_converted_amounts
      on transactions_with_converted_amounts.tl. = transaction_lines.transaction_line_id
        and transactions_with_converted_amounts.transaction_id = transaction_lines.transaction_id
        and transactions_with_converted_amounts.transaction_accounting_period_id = transactions_with_converted_amounts.reporting_accounting_period_id
      */
    left join {{ source('netsuite', 'accounts') }} as ac
      on ac.account_id = tl.account_id

    left join {{ source('netsuite', 'accounts') }} as pa
      on pa.account_id = ac.parent_id

    left join {{ source('netsuite', 'accounting_periods') }} as ap
      on ap.accounting_period_id = t.accounting_period_id

    left join {{ source('netsuite', 'income_accounts') }} as ia
      on ia.income_account_id = ac.account_id

    left join {{ source('netsuite', 'expense_accounts') }} as ea
      on ea.expense_account_id = ac.account_id

    left join {{ source('netsuite', 'customers') }} as cus
      on cus.customer_id = tl.company_id

    left join {{ source('netsuite', 'items') }} as it
      on it.item_id = tl.item_id

    left join {{ source('netsuite', 'vendors') }} as ve
      on ve.vendor_id = tl.company_id

    left join {{ source('netsuite', 'vendor_types') }} as vt
      on vt.vendor_type_id = ve.vendor_type_id

    left join {{ source('netsuite', 'currencies') }} as cur
      on cur.currency_id = t.currency_id

    left join {{ source('netsuite', 'departments') }} as de
      on de.department_id = tl.department_id

    left join {{ source('netsuite', 'subsidiaries') }} as sub
      on sub.subsidiary_id = tl.subsidiary_id

    left join {{ active_snapshot('repayments_snapshot') }} as rs
        on rs.repayment_id = nullif(regexp_replace(t.transaction_extid, '[^0-9]+'), '')::int
        and je.entity_name = 'repayment'

    left join {{ ref('fact_advances') }} as fa
        on fa.advance_id = rs.advance_id

where
    (ap.fiscal_calendar_id is null
    or ap.fiscal_calendar_id = (select fiscal_calendar_id from {{ source('netsuite', 'subsidiaries') }} where parent_id is null))
    and exists (select 1 from new_transactions where transaction_id = t.transaction_id)