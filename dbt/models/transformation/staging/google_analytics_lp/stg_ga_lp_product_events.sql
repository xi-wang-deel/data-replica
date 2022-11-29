--stg_ga_lp_product_events.sql

{{ config(materialized='view') }}

with source as (
    select * from {{ source('google_analytics_lp', 'product_analytics_events_by_user') }}
    )
select * from source