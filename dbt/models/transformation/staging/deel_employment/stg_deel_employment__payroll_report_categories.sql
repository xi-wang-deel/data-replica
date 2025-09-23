-- stg_deel_employment__payroll_report_categories.sql

{{
  config(
    materialized = 'view',
    schema = 'deel_employment',
    tags = ['hourly']
  )
}}

with final as (
    select
        -- ids
        id as payroll_report_category_id,

        -- strings
        category_group,
        label as category_label,

        -- numerics
        "order" as category_order,

        -- booleans
        -- dates

        -- timestamps
        created_at::timestamp_ntz as category_created_at

        -- semi-structured data
    from {{ source('deel_employment_stream', 'payroll_report_categories') }}
    where "_meta/op" != 'd'
)

select *
from final
