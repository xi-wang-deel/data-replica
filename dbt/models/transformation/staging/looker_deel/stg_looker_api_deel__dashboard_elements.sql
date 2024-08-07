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
        coalesce(query_id, query['id'])::string as result_maker_query_id,
        result_maker['merge_result_id']::string as result_maker_merge_result_id,


        -- strings
        query['model']::string as element_model,
        substring(
            split_part(query['url'], '/', 4),
            1,
            position('?fields=', split_part(query['url'], '/', 4)) - 1
        )::string as element_explore,
        query['slug']::string as element_slug,
        query['url']::string as element_url,



        -- Numerics

        -- Booleans



        -- timestamps

        -- Semi-structured Data
        query['fields'] as element_fields,
        parse_json(query['filters'])::array as element_filters,
        parse_json(query['pivots'])::array as element_pivots



    from dashboard_elements
)

select *
from final
