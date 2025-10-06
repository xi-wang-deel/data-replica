-- int_deel_hr__hris_job_positions.sql

{{ config(
    materialized = 'table',
    schema = 'deel_hr',
    tags = ['daily']
) }}

with

job_position_integrations as (
    select distinct hris_job_position_id
    from {{ ref('stg_deel_public__hris_job_position_integrations') }}
    where hris_job_position_integration_status = 'active'
)

,

final as (
    select
        -- Primary Key
        jp.job_position_id,

        -- IDs
        jp.hris_job_request_id,
        jp.hris_job_profile_id,
        jp.organization_id,
        jp.seniority_id,
        jp.job_title_id,
        jp.approval_request_id,

        -- Strings
        jp.cost_range_upper_bound,
        jp.cost_range_currency,
        jp.status,
        jp.cost_range_lower_bound,
        jp.priority,
        jp.reason,
        jp.role_code,

        -- Numerics

        -- Booleans
        jp.sensitive as is_sensitive,
        coalesce(
            row_number() over (partition by jp.organization_id order by jp.created_at, jp.job_position_id) = 1,
            false
        ) as is_first_organization_job_position,
        iff(jpi.hris_job_position_id is not null, true, false) as has_active_ats_integration,
        -- Dates

        -- Timestamps
        jp.updated_at,
        jp.created_at,
        jp.start_date,

        -- Semi-structured data
        jp.employment_type

        -- Other

    from {{ ref('stg_deel_hr__hris_job_positions') }} as jp

        left join job_position_integrations as jpi
            on jp.job_position_id = jpi.hris_job_position_id

)

select *
from final
