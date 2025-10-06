-- admin_panel_captivateiq_quota_multipliers.sql

{{ config(
    materialized = 'view',
    transient = true,
    database = env_var('SNOWFLAKE_OUTBOUND_INTEGRATIONS_DB'),
    schema = 'deel_admin_panel',
    tags = ['deel_admin_panel', 'daily']
) }}

select
    {{ dbt_utils.generate_surrogate_key(['core', 'sor', 'total', 'valid_until']) }} as unique_id,
    core,
    sor,
    total,
    cross_sell_multiplier,
    valid_from,
    valid_until
from {{ ref('captivateiq_quota_multipliers') }}
