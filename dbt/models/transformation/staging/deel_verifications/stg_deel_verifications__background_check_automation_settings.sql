-- stg_deel_verifications__background_check_automation_settings.yml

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
        created_at,
        updated_at

    from {{ source('deel_verifications', 'background_check_automation_settings') }}
    where _fivetran_deleted = false
)

select *
from final
