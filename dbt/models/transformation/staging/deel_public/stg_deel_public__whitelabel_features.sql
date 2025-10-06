-- stg_deel_public__whitelabel_features.sql

{{
  config(
    materialized = 'view',
    schema = 'deel_public',
    tags = ['bi_daily']
  )
}}

with final as (

    select
        -- IDs
        id::varchar as feature_setting_id,
        feature_id::varchar as feature_id,
        white_label_settings_id::varchar as whitelabel_setting_id,

        -- Strings
        lower(user_type) as profile_type,

        -- Booleans
        status = true as is_enabled,

        -- Timestamps
        created_at::timestamp_tz as feature_setting_created_at,
        updated_at::timestamp_tz as feature_setting_updated_at,
        deleted_at::timestamp_tz as feature_setting_deleted_at

    from {{ source('deel_public_stream', 'white_label_features') }}
    where "_meta/op" != 'd'

)

select *
from final
