-- stg_deel_public__payroll_adjustments.sql

{{
  config(
    materialized = 'view',
    schema = 'deel_public',
    tags = ['hourly']
  )
}}

with final as (
    select
        -- Ids
        id as payroll_adjustments_id,
        public_id as payroll_adjustments_public_id,
        contract_id,
        category_id,
        payroll_event_id,


        -- Strings
        title,
        description,
        status,
        app_name,
        logo_url,

        -- Numerics
        amount,

        -- Booleans

        -- Timestamps
        date_of_adjustment,
        created_at,
        updated_at

        -- Semi structured data

    from {{ source('deel_public', 'payroll_adjustments') }}
    where _fivetran_deleted = false
)

select *
from final
