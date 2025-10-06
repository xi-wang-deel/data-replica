-- stg_deel_treasury__reconciliations.sql

{{
  config(
    materialized = 'view',
    schema = 'deel_treasury',
    tags = ['hourly']
  )
}}

with final as (
    select
        -- IDs
        id as reconciliation_id,
        externalfinancialaccountid as external_financial_account_id,
        receiverid as receiver_id,
        netsuitejournalentryid as netsuite_journal_entry_id,
        deelplatformid as deel_platform_id,
        reconciled_by as reconciled_by_id,
        conditions['paymentTransaction']['lastState']['id']::string as payments_transaction_id,
        -- Strings
        explanation,
        type,
        status,
        attachments[0]['counterPartyAmount']::float as attachment_counter_party_amount,
        attachments[0]['counterPartyCurrency']::string as attachment_counter_party_currency,
        attachments[0]['amount']::float as attachment_amount,
        attachments[0]['fxRate']::float as attachment_fx_rate,
        attachments[0]['currency']::string as attachment_currency,
        deelplatformtype as deel_platform_type,
        reconciliationmethod as reconciliation_method,
        -- Numerics
        difference,
        -- Booleans
        isreconciled as is_reconciled,
        -- Dates
        -- Timestamps
        createdat as created_at,
        deletedat as deleted_at,
        updated_at,
        reconciled_at,
        _fivetran_synced,
        -- Semi-structured data
        attachments
    from {{ source('deelquicksync_treasury', 'reconciliations') }}
    where
        not _fivetran_deleted
        and deletedat is null
)

select *
from final
