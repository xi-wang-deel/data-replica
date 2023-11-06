-- paid_channels_targets.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'marketing',
    tags = ['daily'],
    persist_docs = {'relation': true, 'columns': true}
) }}

select
    {{ dbt_utils.surrogate_key(['target_month',
                                'region_tier',
                                'channel'
                                ]
                                ) }} as channel_month_id,
    *
from {{ ref('stg_google_sheets_deel__paid_channels_targets') }}
