-- int_eor_offer_letters.sql

{{
  config(
    materialized = 'table',
    schema = 'contracts',
    tags = ['hourly']
  )
}}

with final as (
    select

        -- Primary Key
        ol.offer_letter_id,

        -- IDs
        olr.offer_letter_rejection_id,
        olo.offer_letter_option_id,
        ol.organization_id,
        ol.contract_id,

        -- Strings
        ol.file_key,
        ol.status,
        ol.experience,
        olr.reason as rejection_reason,
        olo.hide_fields,
        olo.logo_url,
        ol.cancel_reason,

        -- Numerics

        -- Booleans

        -- Dates

        -- Semi-structured data

        -- Other
        ol.expires_at,
        ol.created_at,
        ol.updated_at

    from {{ ref('stg_deel_offer_letter_stream__offer_letters') }} as ol
        left join {{ ref('stg_deel_offer_letter_stream__offer_letter_rejections') }} as olr
            on ol.offer_letter_id = olr.offer_letter_id
        left join {{ ref('stg_deel_offer_letter_stream__offer_letter_options') }} as olo
            on ol.offer_letter_id = olo.offer_letter_id
)

select *
from final
