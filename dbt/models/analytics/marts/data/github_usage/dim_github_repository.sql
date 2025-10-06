--dim_github_repository.sql

{{ config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'data_internal',
    tags = ['daily']
) }}

with final as (
    select *
    from {{ ref('int_github_repository') }}
)

select *
from final
