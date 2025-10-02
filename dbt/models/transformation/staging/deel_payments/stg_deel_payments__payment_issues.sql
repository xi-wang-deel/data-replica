-- stg_deel_payments__payment_issues

{{
  config(
    materialized = 'view',
    schema = 'deel_payments',
    tags = ['hourly']
  )
}}

with final as (
    select
        -- IDs
        id as payment_issue_id,
        payment_id,
        recall_in_tx_uuid,
        provisional_credit_in_tx_uuid,
        provisional_credit_out_tx_uuid,

        -- Strings
        file_s3_key,
        notes,
        issue_type,
        status,
        recall_status,
        result,

        -- Numerics

        -- Booleans
        is_eligible_for_provisional_credit,

        -- Dates

        -- Timestamps
        recall_initiated_at::timestamp_tz as recall_initiated_at,
        created_at::timestamp_tz as created_at,
        updated_at::timestamp_tz as updated_at

        -- Semi-structured data

    from {{ source('deel_payments_stream', 'payment_issues') }}
    where 
        "_meta/op" != 'd'
)

select *
from final
