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
        updated_at,
        deleted_at,
        created_at,

        -- Semi-structured data
        additional_details

        -- Other

    from {{ source('deel_managed_hr', 'managed_hr_support_tickets') }}
    where _fivetran_deleted = false
)

select *
from final
