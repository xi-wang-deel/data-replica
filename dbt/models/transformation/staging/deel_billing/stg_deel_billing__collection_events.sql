-- stg_deel_billing__collection_events.sql

{{
  config(
    materialized = 'view',
    schema = 'deel_billing',
    tags = ['hourly']
  )
}}

with final as (
    select
        -- IDs
        id as collection_event_id,
        fee_billing_input_id,
        idempotency_key,
        line_item_id,
        pricing_plan_id,
        public_id,

        -- Strings
        billable_unit_key,
        billable_unit_value,
        collection_event_type,
        currency,
        product_sku_code,

        -- Numerics
        total,
        price_per_unit,
        quantity,

        -- Booleans

        -- Dates

        -- Timestamps
        created_at::timestamp_ltz as created_at,
        updated_at::timestamp_ltz as updated_at,
        date_service_start::timestamp_ltz as date_service_start_at,
        date_service_end::timestamp_ltz as date_service_start_end,


        -- Semi-structured data
        billing_metadata,
        flow_document

    from
        {{ source('deel_billing_stream', 'collection_events') }}
    where
        "_meta/op" != 'd'
        and deleted_at is null

)

select *
from final
