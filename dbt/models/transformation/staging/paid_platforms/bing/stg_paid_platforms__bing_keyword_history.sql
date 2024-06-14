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
        name as keyword,
        modified_time,
        rank() over (partition by id order by modified_time desc) as rank_descending
    from {{ source('bing_ads', 'keyword_history') }}
)

select * from final
