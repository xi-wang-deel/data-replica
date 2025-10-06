-- stg_deel_public__worker_document_views.sql

{{
  config(
    materialized = 'view',
    schema = 'deel_public',
    tags = ['hourly']
  )
}}

with final as (
    select

        --IDs
        id as worker_document_views_id,
        worker_document_requirement_id,
        hris_profile_id,
        contract_id,

        -- Strings

        -- Numerics
        ip,


        -- Booeleans

        -- Dates

        -- Timestamps
        view_date_time::timestamp_tz as view_date_time

    from {{ source('deel_public_stream', 'worker_document_views') }}
    where "_meta/op" != 'd'
)

select *
from final
