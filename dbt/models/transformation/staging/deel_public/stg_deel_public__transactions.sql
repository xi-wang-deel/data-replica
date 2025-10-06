-- stg_deel_public__transactions.sql

{{
  config(
    materialized = 'view',
    schema = 'deel_public',
    unique_key = 'transaction_id',
    tags = ['hourly']
  )
}}

with final as (
    select
        -- IDs
        t.id as transaction_id,
        t.user_id as profile_id,
        t.contract_id,
        t.advance_id,
        t.item_id,
        t.deel_card_tx_id,
        t.repayment_id,
        t.public_id,

        -- Strings
        t.transaction_type,

        t.currency,
        t.pending,

        -- Numerics
        try_to_number(t.amount::varchar) as amount,

        -- Booleans

        -- Timestamps
        t.completed_at::timestamp_tz as completed_at,
        t.created_at::timestamp_ntz as created_at,
        t.updated_at::timestamp_tz as updated_at,
        t.deleted_at::timestamp_tz as deleted_at,
        t._record_merged_at::timestamp_tz as _fivetran_synced

        -- Semi-structured data

    from {{ source('deel_public_stream', 'transaction') }} as t
    where
        t."_meta/op" != 'd'
        and {{ filter_out_test_profile_id('t.user_id') }}
        and {{ filter_out_test_contract_id('t.contract_id') }}
        -- The below filter is intentionally commented out as a reminder that its absence is not a mistake
        -- We need the deleted records for Deel Advance reporting (for more details: JIRA: DR-9199; Data PR: #6101)
        --and deleted_at is null
)

select *
from final
