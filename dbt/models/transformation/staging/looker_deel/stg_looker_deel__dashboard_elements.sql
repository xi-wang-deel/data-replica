-- stg_looker_deel__dashboard_elements.sql

{{ config(
    materialized = 'view',
    schema = 'looker_deel',
    tags = ['hourly']
) }}

with final as (
    select

        -- Primary Key
        id as dashboard_element_id,

        -- IDs
        dashboard_id,
        look_id,
        result_maker_id,
        result_maker_query_id,
        result_maker_merge_result_id,


        -- strings
        title as element_title,
        body_text as element_body_text,
        subtitle_text as element_subtitle_text,
        type as element_type,
        note_display as element_note_display_location,
        note_state as element_note_state,
        note_text as element_note_text,



        -- Numerics
        alert_count as element_alert_count,
        refresh_interval_to_i,
        refresh_interval,

        -- Booleans
        can_explore,
        can_run,
        can_update,
        can_create,
        can_show_errors,
        can_index,
        can_see_aggregate_table_lookml,
        title_hidden as is_tittle_hidden,
        result_maker_total as is_result_maker_total,



        -- timestamps
        _fivetran_synced,

        -- Semi-structured Data
        result_maker_dynamic_fields,
        result_maker_sorts,
        rich_content_json



    from {{ source('looker', 'dashboard_element') }}
    where _fivetran_deleted = false
)

select *
from final
