-- fact_background_check_settings

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'onboarding',
    tags = ['hourly', 'product']
) }}

with final as (
    select
        -- IDs
        {{ dbt_utils.generate_surrogate_key(['se.background_check_setting_id', 'se.organization_id', 'ase.team_id']) }} as unique_key,
        se.background_check_setting_id,
        se.background_check_setting_public_id,
        se.organization_id,
        ase.team_id,
        ase.package_id,
        ase.check_individual_item_id,

        -- Booleans
        se.allow_background_check_storage,
        se.auto_create_background_check,
        se.request_background_check_on_eor_quote_generation,
        ssd.is_enabled as is_signature_dependency_enabled,
        ssd.is_eor_blocked,
        ssd.is_contractor_blocked,

        -- Timestamps
        se.created_at,
        se.updated_at
    from
        {{ ref('stg_deel_verifications__background_check_settings') }} as se
        left join {{ ref('stg_deel_verifications__background_check_automation_settings') }} as ase
            on
                se.background_check_setting_id = ase.background_check_setting_id
                and se.organization_id = ase.organization_id
        left join {{ ref('stg_deel_verifications__background_check_signature_dependencies_settings') }} as ssd
            on se.background_check_setting_id = ssd.background_check_setting_id
)

select *
from final
