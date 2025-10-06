-- int_deel_engage_linked_urls

{{ config(
    materialized = 'table',
    schema = 'engage',
    unique_key = 'linked_url_id',
    tags = ['daily', 'engage']
) }}

with final as (
    select
        lu.linked_url_id,
        ullu.url_linkable_linked_url_id,
        lu.updated_at as linked_url_updated_at,
        lu.updated_at as linked_url_created_at,
        lu.name,
        lu.url,
        ullu.url_linkable_id,
        ullu.url_linkable_type,
        ullu.created_at as url_linked_url_created_at,
        ullu.updated_at as url_linked_url_updated_at
    from {{ ref('stg_deel_hr_suite__linked_urls') }} as lu
        left join {{ ref('stg_deel_hr_suite__url_linkable_linked_urls') }} as ullu
            on lu.linked_url_id = ullu.linked_url_id
    qualify row_number() over (partition by lu.linked_url_id order by ullu.updated_at desc) = 1
)

select *
from final
