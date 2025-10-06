-- legalpad_product_user_events.sql

{{
  config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'product_legalpad',
    enabled = false,
    tags = ['legalpad_product']
  )
}}

with product_events_raw as (
    select
        stg_ga_legalpad__product_events.lp_product_event_id,
        stg_ga_legalpad__product_events.lp_user_id,
        stg_ga_legalpad__product_events.ga_property,
        stg_ga_legalpad__product_events.event_name,
        stg_ga_legalpad__product_events.page_path,
        stg_ga_legalpad__product_events.num_events,
        stg_ga_legalpad__product_events.event_date
    from
        {{ ref("stg_ga_legalpad__product_events") }}
)

select *
from product_events_raw
order by event_date desc
