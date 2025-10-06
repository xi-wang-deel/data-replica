-- stg_deel_treasury__financial_transactions

{{
  config(
    materialized = 'view',
    schema = 'deel_treasury',
    tags = ['quicksync']
  )
}}

with final as (
    select
        -- IDs
        id as financial_transaction_id,
        financialaccountid as financial_account_id,
        reconciliationid as reconciliation_id,
        creatorid as creator_id,
        data:bankReference::string as bank_reference_id,
        data:transactionId::string as provider_ref_transaction_id,
        data:bankReferenceSearchable.standardValue::string as standard_value_id,
        -- Strings
        currency,
        creatortype as creator_type,
        description,
        providerref as provider_ref,
        provider,
        connectivity_type,
        direction,
        counterpartycurrency as counter_party_currency,
        data:amount_details:taxes:total::float as provider_tax_fee,
        replace(data:amount_details:taxes:currency, '"', '') as provider_tax_fee_currency,
        data:exchange_rate_official::float as provider_official_fx_rate,
        data:exchange_rate::float as provider_fx_rate,
        data:"Payment Method Variant"::string as card_type,
        -- Numerics
        amount,
        account as account_no,
        usdamount as usd_amount,
        counterpartyamount as counter_party_amount,
        fee,
        taxfee as tax_fee,
        market_fx_rate,
        providerrate as provider_rate,
        try_cast(data:"Markup (NC)"::string as float) as provider_fee_lc,
        try_cast(data:"Interchange (NC)"::string as float) as issuing_bank_fee_lc,
        try_cast(data:"Scheme Fees (NC)"::string as float) as scheme_card_fee_lc,
        -- Booleans
        -- Dates
        -- Timestamps
        createdat as created_at,
        deletedat as deleted_at,
        data:valueDate::datetime as transaction_value_date,
        data:asOfDate::datetime as transaction_as_of_date,
        data:asOfDateTime::datetime as transaction_as_of_date_time,
        _fivetran_synced,
        -- semi-structured data
        data
    from {{ source('deelquicksync_treasury', 'financial_transactions') }}
    where
        not _fivetran_deleted
        and deletedat is null
)

select *
from final
