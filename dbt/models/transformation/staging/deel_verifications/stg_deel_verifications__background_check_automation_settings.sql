-- stg_deel_verifications__background_check_automation_settings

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
        id as background_check_automation_setting_id,
        background_check_setting_id,
        organization_id,
        team_id,
        package_id,
        check_individual_item_id,

        -- Strings

        -- Numerics

        -- Booleans

        -- Timestamps
        created_at::timestamptz as created_at,
        updated_at::timestamptz as updated_at

    from {{ source('deel_verifications_stream', 'background_check_automation_settings') }}
    where "_meta/op" != 'd'
)

select *
from final
