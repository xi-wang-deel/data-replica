-- stg_looker_api_deel__dashboard_elements.sql

{{ config(
    materialized = 'view',
    schema = 'looker_deel',
    tags = ['hourly'],
    enabled = false
) }}

with final as (
    select

        -- Primary Key
        id as dashboard_element_id,

        -- IDs
        dashboard_id,
        look_id,
        result_maker_id,
        coalesce(query_id, look:query:id)::string as result_maker_query_id,
        result_maker:merge_result_id::string as result_maker_merge_result_id,


        -- strings
        coalesce(query:model, look:query:model)::string as element_model,
        coalesce(
            query:vis_config:query_fields:dimensions[0]:suggest_explore, query:vis_config:query_fields:measures[0]:suggest_explore,
            look:query:vis_config:query_fields:dimensions[0]:suggest_explore, look:query:vis_config:query_fields:measures[0]:suggest_explore
        )
        ::string as element_explore,
        coalesce(query:slug, look:query:slug)::string as element_slug,
        coalesce(query:url, look:query:url)::string as element_url,



        -- Numerics

        -- Booleans



        -- timestamps

        -- Semi-structured Data
        coalesce(query:fields, look:query:fields) as element_fields,
        parse_json(coalesce(query:filters, look:query:filters))::array as element_filters,
        coalesce(query:pivots, look:query:pivots)::string as element_pivots



    from {{ source('api', 'looker_dashboard_elements') }}
)

select *
from final
