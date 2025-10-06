-- stg_deel_public__employee_tax_document_approvals.sql

{{
  config(
    materialized = 'view',
    schema = 'deel_public',
    tags = ['hourly']
  )
}}

with final as (
    select
        -- IDs
        {{ dbt_utils.generate_surrogate_key(['user_id', 'employee_tax_document_id']) }} as employee_tax_document_approval_id,
        user_id,
        employee_tax_document_id,

        -- Strings

        -- Numerics

        -- Booleans

        -- Dates

        -- Timestamps
        created_at::timestamp_tz as approved_at

        -- Semi-structured data

    from {{ source('deel_public_stream', 'employee_tax_document_approvals') }}
    where "_meta/op" != 'd'
)

select *
from final
