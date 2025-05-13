-- stg_deel_employments_stream__payroll_settings

{{
  config(
    materialized = 'view',
    schema = 'deel_employments_stream',
    tags = ['ddd_source', 'estuary_staging']
  )
}}

with final as (
    select
        -- Primary Key
        id as payroll_setting_id,

        -- IDs
        payroll_submission_policy_id,
        payroll_legal_entity_id,
        payroll_package_policy_id,
        icp_id,
        legal_entity_internal_id,

        -- Strings
        cycle_type,
        experience_type,
        name,
        "_meta/op" as meta_op,
        deactivation_subreason,
        deactivation_reason,
        deactivation_reason_additional_details,

        -- Numerics
        deactivated_by,

        -- Booleans
        is_external_icp,
        is_soft_gp_enabled,
        is_active,
        embedded_payroll_enabled,

        -- Dates

        -- Timestamps

        -- Semi-structured data
        last_payroll_event,

        -- Other
        created_at,
        deactivated_at,
        updated_at,
        flow_published_at

    from {{ source('deel_employment_stream', 'payroll_settings_live') }}
    where "_meta/op" != 'D'
)

SELECT *
FROM FINAL
