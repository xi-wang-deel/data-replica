-- eor_amendment_settings_snapshot.sql

{{ config(
    materialized = 'snapshot',
    unique_key = 'amendment_settings_item_id',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "eor",
    tags = ['hourly', 'eor'],
    strategy = 'check',
    check_cols = 'all',
    enabled = False
) }}

with final as (

    select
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

)

select *
from final
