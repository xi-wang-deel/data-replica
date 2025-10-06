-- stg_deel_common__language_locales.sql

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
        id as language_locale_id,

        -- Strings
        language,
        locale,

        -- Booleans
        is_active

    from
        {{ source('deel_common_stream', 'language_locales') }}
    where "_meta/op" != 'd'

)

select *
from final
