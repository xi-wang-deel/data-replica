-- stg_deel_eor_experience__adjustment_categories.sql

{{
  config(
    materialized = 'view',
    schema = 'deel_eor_experience',
    tags = ['hourly']
  )
}}


with final as (
    select
        -- IDs
        id as adjustment_category_id,
        organization_id,
        adjustment_category_group_id,

        -- Strings
        label as adjustment_category_name,

        -- Numerics
        -- Booleans
        allow_recurring_submissions,
        is_attachment_required,
        client_only,
        force_name_as_description
        -- Dates
        -- Timestamps
        -- Semi-structured data

    from
        {{ source('deel_eor_experience', 'adjustment_categories') }}
    where _fivetran_deleted = false

)

select *
from final
