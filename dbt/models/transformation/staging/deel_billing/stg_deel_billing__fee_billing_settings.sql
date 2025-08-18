-- stg_deel_billing__fee_billing_settings.sql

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
        id as billing_setting_id,
        invoice_recipient_legal_entity_public_id,
        legal_entity_public_id,
        contract_oid,
        billing_grouping_key,
        team_public_id,

        -- Strings
        invoice_currency,
        scope,

        -- Numerics
        vat_percentage,

        -- Booleans
        -- Dates

        -- Timestamps
        created_at::timestamp_ltz as created_at, -- should be LTZ,
        updated_at::timestamp_ltz as updated_at, -- should be LTZ

        -- Semi-structured data
        parse_json(billing_schedule::varchar) as billing_schedule

    from
        {{ source('deel_billing_stream', 'fee_billing_settings') }}
    where
        "_meta/op" != 'd'
        and cancelled_at is null

)

select *
from final
