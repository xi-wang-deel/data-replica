-- stg_deel_public__sales_exception_requests.sql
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
        id as sales_exception_requests_id,
        requester_user_id,
        organization_id,

        -- Strings
        requester_email,
        deal_type,

        -- Numeric
        exception_days,

        -- Timestamps
        created_at

    from {{ source('deel_public', 'sale_exception_requests') }}
    where _fivetran_deleted = false
)

select *
from final
