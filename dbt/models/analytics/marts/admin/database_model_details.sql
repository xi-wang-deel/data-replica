-- database_model_details.sql

{{ config(
    materialized = 'table',
    schema = 'admin',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    tags = ['daily']
) }}

with deel_public as (
    select *
    from {{ ref('stg_deel_public__database_model_details') }}
),

wiki as (
    select *
    from {{ ref('stg_deel_wiki__database_model_details') }}
),

netsuite as (
    select *
    from {{ ref('stg_netsuite_deel__database_model_details') }}
),

sorted as (
    select *
    from {{ ref('stg_sorted_public__database_model_details') }}
),

final as (
    select *
    from deel_public

    union all

    select *
    from wiki

    union all

    select *
    from netsuite

    union all

    select *
    from sorted
)

select
    {{ dbt_utils.generate_surrogate_key(['table_id' , 'table_db']) }} as unique_key,
    *
from final
