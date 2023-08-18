-- stg_deel_public__hris_change_request_fields.sql

{{
  config(
    materialized = 'view',
    schema = 'deel_public',
    tags = ['daily']
  )
}}

with final as (
    select
        -- IDs
        id as hris_change_request_id,
        created_by_id,
        processed_by_id,
        hris_profile_id,
        transaction_id,

        -- Strings
        status,
        name,
        value,
        previous_value,
        type,
        on_deny_comment,

        -- Numerics

        -- Booleans

        -- Timestamps
        email_sent_to_employee as email_sent_to_employee_at,
        email_sent_to_creator as email_sent_to_creator_at,
        email_sent_to_approvers as email_sent_to_approvers_at,
        processed_at,
        created_at,
        updated_at

        -- Semi-structured data

    from {{ source('deel_public', 'hris_change_request_fields') }}
    where _fivetran_deleted = false
)

select *
from final
