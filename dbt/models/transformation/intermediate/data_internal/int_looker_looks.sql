-- int_looker_looks.sql

{{ config(
    materialized = 'table',
    schema = 'data_internal',
    tags = ['hourly']
) }}

with query_history as ( --filters last query_id run to get one row per query_id
    select
        query_id,
        history_created_date,
        query_model,
        query_explore,
        query_fields,
        query_filters,
        query_pivots
    from {{ ref('stg_data_observability__looker_query_history') }}
    qualify row_number() over (partition by query_id order by history_created_date desc) = 1

),

looks as (
    select *
    from {{ ref('stg_looker_deel__looks') }}
),

folders as (
    select *
    from {{ ref('stg_looker_deel__folders') }}
),

looker_users as (
    select *
    from {{ ref('stg_looker_deel__users') }}
),

final as (
    select

        -- Primary Key
        {{ dbt_utils.generate_surrogate_key(['l.look_id', 'lh.query_id']) }} as pk,

        -- IDs
        l.look_id,
        f.folder_id,
        f.folder_creator_id,
        f.folder_parent_id,
        l.model_id,
        l.content_metadata_id,
        l.query_id,


        -- strings
        f.folder_name,
        f.folder_path,
        f.folder_category,
        u.user_email as folder_creator_email,
        l.look_title,
        l.look_description,
        lh.query_model,
        lh.query_explore,

        -- Numerics
        coalesce(l.view_count, 0) as look_view_count,
        coalesce(l.favorite_count, 0) as look_favorite_count,
        datediff('day', l.last_accessed_at, current_date()) as days_since_last_accessed,
        -- dates

        -- timestamps-
        l._fivetran_synced,
        l.last_accessed_at,

        -- Semi-structured Data
        lh.query_fields,
        lh.query_filters,
        parse_json(to_varchar(lh.query_pivots)) as query_pivots


    from looks as l
        left join folders as f
            on l.folder_id::string = f.folder_id::string
        left join looker_users as u
            on f.folder_creator_id = u.user_id
        left join query_history as lh
            on l.query_id::string = lh.query_id::string

)

select *
from final
