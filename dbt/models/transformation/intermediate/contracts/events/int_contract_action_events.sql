{{
  config(
    materialized = 'incremental',
    transient = false,
    unique_key = 'contract_action_event_id',
    schema = 'contracts',
    tags = ['hourly']
  )
}}

select
    -- IDs
    contract_action_event_id,
    initiated_by_profile_id,
    contract_id,
    team_id,

    -- Strings
    event_type,
    event_action,
    ip,
    profile_name,
    invited_contractor_email,
    invited_client_email,

    -- Numerics

    -- Booleans

    -- Dates

    -- Timestamps
    created_at

    -- Semi-structured data

from {{ ref('stg_deel_public__contract_action_events') }}

{% if is_incremental() %}

    where created_at >= (select max(created_at) from {{ this }})

{% endif %}
