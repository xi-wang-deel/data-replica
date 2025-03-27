-- fact_deel_engage_linked_urls

{{
  config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'engage',
    tags = ['daily', 'engage']
  )
}}

with final as (
    select
        linked_url_id,
        url_linkable_linked_url_id,
        linked_url_updated_at,
        linked_url_created_at,
        name,
        url,
        url_linkable_id,
        url_linkable_type,
        url_linked_url_created_at,
        url_linked_url_updated_at

    from {{ ref('int_deel_engage_linked_urls') }}
)

select *
from final
