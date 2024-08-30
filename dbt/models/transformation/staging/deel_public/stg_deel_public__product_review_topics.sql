-- stg_deel_public__product_review_topics.sql

{{
  config(
    materialized = 'view',
    schema = 'deel_public',
    tags = ['hourly']
  )
}}

with final as (
    select
        _fivetran_id as product_review_topic_id,
        product_review_id,
        topic
    from {{ source('deel_public', 'product_review_topics') }}
    where
        _fivetran_deleted = false
)

select *
from final
