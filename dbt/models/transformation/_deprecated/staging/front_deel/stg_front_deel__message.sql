-- stg_front_deel__message

{{ config(
    materialized = 'view',
    schema = 'front',
    tags = ['front'],
    enabled = false
) }}

{% set first_step_string = 'you should have received a separate invitation to access your' %}
{% set last_step_string = 'your case is now in the queue for assignment to the production team who will oversee the next steps.' %}

with final as (
    select
        -- IDs
        a.id as message_id,
        a.conversation_id,
        a.author_id,

        -- Strings
        a.type as message_type,
        a.blurb as message_blurb,
        a.body as message_body,

        -- Numerics

        -- Booleans
        a.is_inbound as is_message_inbound,
        contains(replace(lower(message_blurb), 'invitations', 'invitation'), '{{ first_step_string }}') as is_first_message_in_onboarding_case,
        contains(lower(message_blurb), '{{ last_step_string }}') as is_last_message_in_onboarding_case,

        -- Dates

        -- Timestamps
        a.created_at as message_created_at,
        a._fivetran_synced as fivetran_synced

        -- Semi-structured data

    from {{ source('front_deel', 'message') }} as a
)

select *
from final
