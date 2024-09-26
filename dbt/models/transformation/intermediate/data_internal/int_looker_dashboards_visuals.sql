-- int_looker_dashboard_visuals.sql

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
    qualify row_number() over (partition by query_id order by history_created_date asc) = 1

),

dashboards as (
    select *
    from {{ ref('stg_looker_deel__dashboards') }}
),

dashboards_elements as ( --filters only visualizations elements in a dash
    select
        *,
        result_maker_query_id + 1 as result_maker_query_id_plus_1
    from {{ ref('base_looker__dashboard_elements') }}
    where element_type = 'vis'
),

folders as (
    select *
    from {{ ref('stg_looker_deel__folders') }}
),

looker_users as (
    select *
    from {{ ref('stg_looker_deel__users') }}
),

board_items as ( -- filters dash metadata from boards table until we can get this from fivetran
    select
        dashboard_id,
        item_view_count,
        item_favorite_count
    from
        {{ ref('stg_looker_deel__board_items') }}
    where dashboard_id is not null
    -- some dashboards (e.g. ID 574) have board items with different view count, we need to dedupe them.
    -- taking the higher view count is arbitrary. at some point this CTE will need to be replaced by proper
    -- dashboard metadata (instead of board metadata here)
    qualify row_number() over (partition by dashboard_id order by item_view_count desc, item_favorite_count desc) = 1
),

final as (
    select

        -- Primary Key
        {{ dbt_utils.generate_surrogate_key(['d.dashboard_id', 'de.dashboard_element_id', 'lh.query_id']) }} as pk,

        -- IDs
        d.dashboard_id,
        f.folder_id,
        f.folder_creator_id,
        f.folder_parent_id,
        d.model_id,
        d.content_metadata_id,
        d.dashboard_slug,
        de.dashboard_element_id,
        de.look_id,
        iff(lh.query_id is not null, de.result_maker_query_id, de.result_maker_query_id_plus_1) as result_maker_query_id,
        coalesce(lh.query_id, lh2.query_id) as query_id,


        -- strings
        f.folder_name,
        f.folder_path,
        f.folder_category,
        u.user_email as folder_creator_email,
        d.dashboard_title,
        d.dashboard_description,
        de.element_title,
        de.element_note_text,
        de.element_note_state,
        de.element_note_display_location,
        de.element_url,
        de.element_model as query_model,
        de.element_explore as query_explore,

        -- Numerics
        coalesce(bi.item_view_count, 0) as item_view_count,
        coalesce(bi.item_favorite_count, 0) as item_favorite_count,
        -- dates

        -- timestamps
        de._fivetran_synced,
        coalesce(lh.history_created_date, lh2.history_created_date) as query_created_date,

        -- Semi-structured Data
        de.element_fields as query_fields,
        de.element_filters as query_filters,
        de.element_pivots as query_pivots


    from dashboards as d
        left join dashboards_elements as de
            on d.dashboard_id::string = de.dashboard_id::string
        left join folders as f
            on d.folder_id = f.folder_id
        left join board_items as bi
            on bi.dashboard_id::string = d.dashboard_id::string
        left join looker_users as u
            on f.folder_creator_id = u.user_id
        left join query_history as lh
            on de.result_maker_query_id = lh.query_id
        left join query_history as lh2
            on
                de.result_maker_query_id_plus_1 = lh2.query_id
                and lh.query_id is null

)

select *
from final
