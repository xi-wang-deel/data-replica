-- stg_deel_public__customer_deliverables.sql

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
        id as customer_deliverable_id,
        document_type_id,

        -- Strings
        country_code,
        region_code,
        name,
        name_locale,
        description,
        cadence,
        delivery_method,
        document_status,
        days_after_approval,

        -- Booleans

        -- Timestamps
        created_at,
        updated_at

    from {{ source('deel_public', 'customer_deliverables') }}
    where _fivetran_deleted = false
)

select *
from final
