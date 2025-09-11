-- stg_deel_managed_hr__managed_hr_support_tickets

{{
  config(
    materialized = 'view',
    schema = 'deel_managed_hr',
    tags = ['daily']
  )
}}

with final as (
    select
        -- Primary Key
        id as managed_hr_support_ticket_id,

        -- IDs
        organization_id,
        zendesk_ticket_id,
        product_activation_id,
        self_managed_ticket_id,
        deel_profile_id as profile_id,

        -- Strings
        request_type,
        country_code,
        request_category,
        request_sub_category,

        -- Numerics

        -- Booleans

        -- Dates

        -- Timestamps
        updated_at::timestamp_tz as updated_at,
        deleted_at::timestamp_tz as deleted_at,
        created_at::timestamp_tz as created_at,

        -- Semi-structured data
        parse_json(additional_details::varchar) as additional_details

        -- Other

    from {{ source('deel_managed_hr_stream', 'managed_hr_support_tickets') }}
    where "_meta/op" != 'd'
)

select *
from final
