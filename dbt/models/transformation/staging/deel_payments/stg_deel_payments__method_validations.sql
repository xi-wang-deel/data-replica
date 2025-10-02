-- stg_deel_payments__method_validations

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
        id as payment_method_validation_id,
        method_uuid as payment_method_uuid,

        -- Strings
        type,
        status,
        data['verificationCategory']::text as verification_category,
        data['verificationStatus']::text as verification_status,

        -- Numerics
        data['score']::integer as verification_score,

        -- Booleans

        -- Dates

        -- Timestamps
        validated_at::timestamp_ntz as validated_at,

        -- Semi-structured data
        parse_json(data) as data,
    from {{ source('deel_payments_stream', 'method_validations') }}
    where "_meta/op" != 'd'
)

select * from final
