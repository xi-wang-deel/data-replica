-- stg_deel_public__my_sales_bookings_audited_multipliers.sql

{{
  config(
    materialized = 'view',
    schema = 'deel_public',
    tags = ['hourly'],
    enabled = false
  )
}}

with final as (
    select
        id,
        opportunity_id,
        crediting_month,
        multiplier as multiplier_audited,
        created_at,
        updated_at
    from {{ source('deel_public', 'my_sales_bookings_audited_multipliers') }}
    where _fivetran_deleted = false
)

select *
from final
