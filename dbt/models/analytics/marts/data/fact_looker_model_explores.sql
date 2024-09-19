-- fact_looker_model_explores.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'data_internal',
    tags = ['daily']
) }}

with explore_owner as (
    select *
    from {{ ref('stg_google_sheets_deel__looker_explores_documentation') }}
),

final as (

    select

        -- Primary Key
        {{ dbt_utils.generate_surrogate_key(['me.model_name', 'me.explore_name']) }} as pk,

        -- IDs


        -- Strings
        me.model_name,
        me.explore_name,
        me.explore_label,
        me.explore_description,
        eo.team_owner,
        eo.data_owner_email,

        --Numerics

        --Booleans
        me.is_explore_hidden,
        booland_agg(me.is_field_unused_last_90_days) as is_explore_unused_last_90_days

        -- Dates

        -- Timestamps

        -- Semi-structured Data

    from
        {{ ref('int_looker_model_explores_views_fields') }} as me
        left join explore_owner as eo
            on
                lower(me.model_name) = eo.explore_model
                and me.explore_name = eo.explore_name
                and me.explore_label = eo.explore_label
    {{ dbt_utils.group_by(n=8) }}
)

select *
from final
