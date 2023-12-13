{% snapshot treasury_financial_transactions_snapshot %}

{{ config(
    tags = ['daily', 'deel_snapshot', 'snapshot'],
    target_schema = 'deel_treasury',
    unique_key = 'financial_transaction_id',
    strategy = 'check',
    check_cols = 'all',
    enabled = false
  )
}}

select 
    id as financial_transaction_id,
    financialaccountid as financial_account_id,
    --externalfinancialaccountid as external_financial_account_id,
    reconciliationid as reconciliation_id,
    amount,
    currency,
    creatortype as creator_type,
    creatorid as creator_id,
    description,
    providerref as provider_ref,
    provider,
    
    account as account_no,
    direction,
    usdamount as usd_amount,
    --attachments,
    --explanation,
    counterpartycurrency as counter_party_currency,
    counterpartyamount as counter_party_amount,
    fee,
    data,
    taxfee as tax_fee,
    market_fx_rate,
    providerrate as provider_rate,

    createdat as created_at,
    deletedat as deleted_at,
    _fivetran_deleted,
    _fivetran_synced
from
    {{ source('deel_treasury', 'financial_transactions') }}

{% endsnapshot %}
