-- stg_deel_eor_experience__contract_change_requests.sql

{{
  config(
    materialized = 'view',
    schema = 'deel_eor_experience',
    tags = ['hourly']
  )
}}


with final as (

    select
        -- IDs
        id as contract_change_request_id,
        amendment_flow_id,
        eor_contract_id,
        redline_request_id,
        confirmed_by as confirmed_by_client_profile_id,
        created_by as created_by_client_profile_id,
        amendment_approval_invitee_id,
        amendment_approval_inviter_id,

        -- Strings
        client_confirm_signature,
        note_to_employee,

        -- Timestamps
        created_at,
        updated_at,
        amendment_approval_invited_at,

        -- Semi-structured data
        change_reasons

    from
        {{ source('deel_eor_experience', 'contract_change_requests') }}
    where _fivetran_deleted = false

)

select *
from final
