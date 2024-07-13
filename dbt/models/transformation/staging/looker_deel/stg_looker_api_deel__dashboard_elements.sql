-- stg_looker_api_deel__dashboard_elements.sql

{{ config(
    materialized = 'view',
    schema = 'looker_deel',
    tags = ['hourly']
) }}

with dashboard_elements as (
    select
        * exclude look,
        parse_json(look) as look
    from {{ source('api', 'looker_dashboard_elements') }}
),

final as (
    select

        -- Primary Key
        id as dashboard_element_id,

        -- IDs
        dashboard_id,
        look_id,
        result_maker_id,
        coalesce(query_id, query:id)::string as result_maker_query_id,
        result_maker:merge_result_id::string as result_maker_merge_result_id,


        -- strings
        coalesce(query:model, query:model)::string as element_model,
        coalesce(
            query:vis_config:query_fields:dimensions[0]:suggest_explore, query:vis_config:query_fields:measures[0]:suggest_explore,
            query:vis_config:query_fields:dimensions[0]:suggest_explore, query:vis_config:query_fields:measures[0]:suggest_explore
        )
        ::string as element_explore,
        coalesce(query:slug, query:slug)::string as element_slug,
        coalesce(query:url, query:url)::string as element_url,



        -- Numerics

        -- Booleans



        -- timestamps

        -- Semi-structured Data
        coalesce(query:fields, query:fields) as element_fields,
        parse_json(coalesce(query:filters, query:filters))::array as element_filters,
        parse_json(coalesce(query:pivots, query:pivots))::array as element_pivots



    from dashboard_elements
)

select *
from final
