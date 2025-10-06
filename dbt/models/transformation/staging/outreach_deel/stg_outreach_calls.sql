-- stg_outreach_calls
{{ config(
    materialized = 'table',
    schema = 'outreach_deel',
    tags = ['daily']
) }}

select
    id as outreach_call_id,
    relationship_user_id,
    relationship_prospect_id,
    relationship_call_purpose_id,
    relationship_call_disposition_id,

    state as call_state,
    note as call_notes,
    direction as call_direction,

    dialed_at as call_dialed_at,
    answered_at as call_answered_at,
    completed_at as call_completed_at,
    created_at as call_created_at

from {{ source('outreach', 'call') }}
where _fivetran_deleted = false
