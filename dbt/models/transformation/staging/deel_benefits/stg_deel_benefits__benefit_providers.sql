-- stg_deel_benefits__benefit_providers.sql

{{
  config(
    materialized = 'view',
    schema = 'deel_benefits',
    tags = ['hourly']
  )
}}

with final as (
    select
        -- IDs
        id as ba_benefit_provider_id,
        legal_entity_id,
        payroll_report_column_id,
        benefit_id,
        -- Strings
        benefit_type,
        name as benefit_provider_name,
        country,
        currency::text as currency,
        -- Numerics
        billing_period_rule,
        eligibility_rule,
        eligibility_value,
        -- Booleans
        coalesce(administered_by_deel, false) as is_administered_by_deel,
        is_active,
        admin_only as is_visible_to_admin_only,
        -- Dates
        -- Timestamps
        created_at,
        deleted_at,
        updated_at
        -- Semi-structured data
    from {{ source('deel_benefits', 'benefit_providers') }}
    where _fivetran_deleted = false
)

select *
from final
