-- stg_deel_ats__organizations

{{
  config(
    materialized = 'view',
    schema = 'deel_ats',
    tags = ['daily']
  )
}}

with final as (
    select
        -- Primary Key
        id as ats_organization_id,

        -- IDs
        candidate_id_sequence_current_value,
        is_candidate_consent_required,
        application_id_sequence_current_value,

        -- Strings
        privacy_contact_email,
        name,
        privacy_policy_url,

        -- Numerics

        -- Booleans
        _fivetran_deleted,

        -- Dates

        -- Timestamps
        departments_and_teams_sync_with_deel_hr_enabled_at,
        departments_and_teams_last_synced_with_deel_hr_at,
        locations_last_synced_with_deel_hr_at,
        locations_sync_with_deel_hr_enabled_at,
        _fivetran_synced,
        created_at,
        updated_at

        -- Semi-structured data

        -- Other

    from {{ source('deel_ats', 'organizations') }}
    where _fivetran_deleted = false
)

select *
from final
