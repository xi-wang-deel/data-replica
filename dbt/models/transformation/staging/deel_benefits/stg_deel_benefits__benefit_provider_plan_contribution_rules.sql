-- stg_deel_benefits__benefit_provider_plan_contribution_rules.sql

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
        id as ba_benefit_provider_plan_contribution_rule_id,
        benefit_provider_plan_id,
        -- Strings
        coverage_group,
        -- Booleans
        -- Dates
        -- Timestamps
        created_at::timestamp_tz as created_at,
        updated_at::timestamp_tz as updated_at
        -- Semi-structured data
    from {{ source('deel_benefits_stream', 'benefit_provider_plan_contribution_rules') }}
    where "_meta/op" != 'd'
)

select *
from final
