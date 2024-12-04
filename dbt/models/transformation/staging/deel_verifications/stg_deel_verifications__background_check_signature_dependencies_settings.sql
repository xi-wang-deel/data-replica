-- stg_deel_verifications__background_check_signature_dependencies_settings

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
        id as background_check_signature_dependencies_setting_id,
        background_check_setting_id,

        -- Strings

        -- Numerics

        -- Booleans
        enabled as is_enabled,
        is_eor_blocked,
        is_contractor_blocked,

        -- Timestamps
        created_at,
        updated_at

    from {{ source('deel_verifications', 'background_check_signature_dependencies_settings') }}
    where _fivetran_deleted = false
)

select *
from final
