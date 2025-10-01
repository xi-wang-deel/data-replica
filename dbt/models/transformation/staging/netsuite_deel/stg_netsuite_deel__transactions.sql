-- stg_netsuite_deel__transactions.sql

{{
  config(
    materialized = 'view',
    schema = 'netsuite',
    unique_key = 'transaction_id',
    tags = ['hourly']
  )
}}

with final as (
    select
        -- IDs
        id as transaction_id,
        try_to_number(custbodytms_reconciliation_id) as reconciliation_id,
        try_to_number(custbodydeel_invoice_id) as invoice_id,
        tranid as journal_entry_id,
        currency as currency_id,
        externalid as external_id,
        createdby as created_by_employee_id,
        postingperiod as posting_period_id,
        entity as entity_id,
        reversal as reversal_transaction_id,
        approvalstatus as approval_status_id,
        custbody_original_credited_invoice_id as original_credited_invoice_id,

        -- Strings
        custbody_deel_link_to_inv as link_to_inv,
        custbodymanual_transaction_pair as manual_transaction_pair_id,
        type,
        memo,

        -- Numerics
        exchangerate as exchange_rate,

        -- Booleans
        custbodymanual_transaction_matching as is_manual_transaction_matching,

        -- Dates
        trandate::date as transaction_date,
        reversaldate::date as reversal_date,

        -- Timestamps
        createddate as created_at,
        _fivetran_synced



        -- Semi-structured data

    from {{ source('netsuite2', 'transaction') }}
    where _fivetran_deleted = false
)

select *
from final
