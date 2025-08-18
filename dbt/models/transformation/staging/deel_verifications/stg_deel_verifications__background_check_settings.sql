-- stg_deel_verifications__background_check_settings

{{
  config(
    materialized = 'view',
    schema = 'deel_verifications',
    tags = ['daily']
  )
}}

with final as (
    select
        -- Ids
        id as background_check_setting_id,
        public_id as background_check_setting_public_id,
        organization_id,

        -- Strings

        -- Numerics

        -- Booleans
        allow_background_check_storage,
        auto_create_background_check,
        request_background_check_on_eor_quote_generation,

        -- Timestamps
        created_at::timestamptz as created_at,
        updated_at::timestamptz as updated_at

    from {{ source('deel_verifications_stream', 'background_check_settings') }}
    where "_meta/op" != 'd'
)

select *
from final
