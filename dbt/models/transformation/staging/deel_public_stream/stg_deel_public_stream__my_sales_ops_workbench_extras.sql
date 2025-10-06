-- stg_deel_public_stream__my_sales_ops_workbench_extras.sql

{{
  config(
    materialized = 'view',
    schema = 'deel_public_stream',
    tags = ['workbench_live']
  )
}}

with final as (
    select
        -- IDs
        id as my_sales_ops_workbench_extra_id,
        credit_id,
        source_id,

        -- Strings
        lower(source) as my_sales_source,
        lower(source_type) as source_type,

        -- Numerics
        -- Booleans
        -- Dates

        -- Timestamps
        created_at,
        updated_at,

        -- Semi-structured data
        meta_data

    from {{ source('deel_public_stream', 'my_sales_ops_workbench_extras_live') }}
    where "_meta/op" != 'd'
)

select *
from final
