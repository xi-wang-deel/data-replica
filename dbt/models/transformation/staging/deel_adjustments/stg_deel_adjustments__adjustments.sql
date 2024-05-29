-- stg_deel_adjustments__adjustments.sql

{{
  config(
    materialized = 'view',
    schema = 'deel_adjustments',
    tags = ['hourly']
  )
}}

with final as (
    select
        -- IDs
        id as adjustments_id,
        contract_oid,
        adjuster_profile_id,
        adjustment_category_id,
        recurring_adjustment_id,
        legacy_adjustment_id,
        integration_id,
        -- Strings
        contract_type,
        status as adjustment_status,
        title as adjustment_title,
        description,
        cycle_reference,
        adjuster_type,
        original_currency,
        vendor_name,
        integration_name,
        -- Numerics
        original_currency_amount
            as adjustment_amount,
        -- Booleans

        -- Dates

        -- Timestamps
        created_at,
        updated_at,
        date_of_adjustment as adjustment_at
        -- Semi-structured data
    from
        {{ source('deel_adjustments', 'adjustments') }}
    where
        _fivetran_deleted = false
        and deleted_at is null
)

select *
from final
