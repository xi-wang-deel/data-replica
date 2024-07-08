-- base_looker__dashboard_elements.sql

{{ config(
    materialized = 'table',
    schema = 'data_team',
    tags = ['hourly'],
    enabled = false
) }}

with api_elements as (
    select *
    from {{ ref('stg_looker_api_deel__dashboard_elements') }}

),

fivetran_elements as (
    select *
    from {{ ref('stg_looker_deel__dashboard_elements') }}
),

final as (
    select

        -- Primary Key
        fe.dashboard_element_id,

        -- IDs
        fe.dashboard_id,
        fe.look_id,
        coalesce(ae.result_maker_id, fe.result_maker_id) as result_maker_id,
        coalesce(ae.result_maker_query_id, fe.result_maker_query_id) as result_maker_query_id,
        coalesce(ae.result_maker_merge_result_id, fe.result_maker_merge_result_id) as result_maker_merge_result_id,


        -- strings
        fe.element_title,
        fe.element_body_text,
        fe.element_subtitle_text,
        fe.element_type,
        fe.element_note_display_location,
        fe.element_note_state,
        fe.element_note_text,
        ae.element_model,
        ae.element_explore,
        ae.element_slug,
        ae.element_url,



        -- Numerics

        -- Booleans




        -- timestamps
        fe._fivetran_synced,

        -- Semi-structured Data
        ae.element_fields,
        ae.element_filters,
        ae.element_pivots




    from fivetran_elements as fe
        left join api_elements as ae
            on fe.dashboard_element_id = ae.dashboard_element_id

)

select *
from final
