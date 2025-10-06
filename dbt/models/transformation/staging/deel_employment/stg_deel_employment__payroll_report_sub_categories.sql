-- stg_deel_employment__payroll_report_sub_categories.sql

{{
  config(
    materialized = 'view',
    schema = 'deel_employment',
    tags = ['hourly']
  )
}}

with final as (
    select
        -- IDs
        id as payroll_report_sub_category_id,
        payroll_report_category_id,

        -- strings
        label as sub_category_label,
        description as sub_category_description,

        -- numerics
        "order" as sub_category_order,

        -- booleans
        -- dates
        -- timestamps
        created_at::timestamp_ntz as sub_category_created_at

        -- Semi-structured data

    from {{ source('deel_employment_stream', 'payroll_report_sub_categories') }}
    where "_meta/op" != 'd'
)

select *
from final
