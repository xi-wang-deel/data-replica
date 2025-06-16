-- stg_deel_ats__sent_candidate_emails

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
        id as sent_candidate_emails_id,
        -- IDs
        candidate_id,
        organization_id,
        application_id,
        sent_by_hris_organization_user_id,

        -- Strings
        subject,
        body,
        sender_name,

        -- Numerics

        -- Booleans

        -- Dates

        -- Timestamps
        updated_at,
        sent_at,
        created_at,
        deleted_at,

        -- Semi-structured data
        recipient_bcc,
        recipient_cc,
        recipient_to

        -- Other

    from {{ source('deel_ats', 'sent_candidate_emails') }}
    where _fivetran_deleted = false
)

select *
from final
