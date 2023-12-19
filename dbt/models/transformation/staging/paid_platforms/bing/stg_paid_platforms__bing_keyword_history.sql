-- stg_paid_platforms__bing_keyword_history.sql

{{ config(
    materialized = 'view',
    schema = 'paid_platforms_deel',
    tags = ['salesforce']
  )
}}

with final as (
    select
        id as keyword_id,
        max(name) as keyword
    from {{ source('bing_ads', 'keyword_history') }}
    group by 1
)

select * from final
