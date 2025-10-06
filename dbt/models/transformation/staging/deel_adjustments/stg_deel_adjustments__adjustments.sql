-- stg_deel_adjustments__adjustments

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
        legacy_eor_adjustment_id,
        public_id as adjustment_request_oid,
        integration_id,
        fixed_adjustment_id,
        on_demand_payroll_id,
        adjustment_group_id,
        -- Strings
        contract_type,
        status as adjustment_status,
        title as adjustment_title,
        description,
        cycle_reference as payroll_event_reference,
        adjuster_type,
        adjustment_type,
        original_currency,
        vendor_name,
        integration_name,
        payroll_verification_status,
        country,
        -- Numerics
        amount as contract_currency_amount,
        original_currency_amount,
        -- Booleans
        recurring_adjustment_id is not null as is_recurring,
        compliance_check_executed as is_compliance_check_executed,
        -- Dates

        -- Timestamps
        created_at::timestamp_tz as created_at,
        updated_at::timestamp_tz as updated_at,
        date_of_adjustment::timestamp_tz as adjustment_at,
        deleted_at::timestamp_tz as deleted_at
        -- Semi-structured data
    from
        {{ source('deel_adjustments_stream', 'adjustments') }}
    where
        "_meta/op" != 'd'
        and deleted_at is null
)

select *
from final
