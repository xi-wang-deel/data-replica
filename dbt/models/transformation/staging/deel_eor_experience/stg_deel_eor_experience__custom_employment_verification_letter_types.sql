-- stg_deel_eor_experience__custom_employment_verification_letter_types.sql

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
        id as custom_employment_verification_letter_type_id,

        -- String
        key,
        name,
        country,

        -- Timestamps
        created_at

    from
        {{ source('deel_eor_experience', 'custom_employment_verification_letter_types') }}
    where _fivetran_deleted = false

)

select *
from final
