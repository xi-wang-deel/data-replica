--stg_ga_legalpad__product_events.sql

{{
  config(
    materialized = 'view',
    schema = 'google_analytics_legalpad',
    tags = ['legalpad']
  )
}}

with source as (
    select
        -- IDs
        _fivetran_id as lp_product_event_id,
        case
            when custom_user_app_2_id = 'undefined' then NULL
            when custom_user_app_2_id = '(not set)' then NULL
            else custom_user_app_2_id
        end as lp_user_id,

        -- Strings
        property as ga_property,
        event_name,
        page_path,

        -- Numerics
        event_count as num_events,

        -- Dates / Timestamps
        date as event_date,
        _fivetran_synced as fivetran_sync_timestamp
    from {{ source('google_analytics_legalpad', 'product_analytics_events_by_user') }}
    )

select *
from source
