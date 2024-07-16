-- eor_amendment_settings_changelog_snapshot.sql

{{ config(
    materialized = 'snapshot',
    unique_key = 'unique_key',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "eor",
    tags = ['hourly', 'eor'],
    strategy = 'check',
    check_cols = ['setting_type', 'is_countersign_enabled', 'is_probation_removal_allowed', 'is_backdating_allowed']
) }}

with final as (

    select
        {{ dbt_utils.generate_surrogate_key(['setting_country', 'item', 'setting_type']) }} as unique_key,
        amendment_settings_item_id,
        amendment_settings_id,
        setting_type,
        item,
        setting_country,
        is_countersign_enabled,
        is_probation_removal_allowed,
        is_backdating_allowed,
        setting_created_at,
        setting_updated_at
    from {{ ref('int_eor_amendment_settings') }}
    qualify row_number() over (partition by setting_country, item order by setting_created_at desc) = 1

)

select *
from final
