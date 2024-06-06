-- horseman_subregion_sqo_targets.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'marketing',
    tags = ['daily'],
    persist_docs = {'relation': true, 'columns': true}
) }}

select
    {{ dbt_utils.generate_surrogate_key(['target_month',
                                'region',
                                'subregion',
                                'segment',
                                'horseman',
                                'product'
                                ]
                                ) }} as horseman_subregion_month_id,
    *
from {{ ref('stg_google_sheets_deel__horseman_subregion_sqo_targets') }}
