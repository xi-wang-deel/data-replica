-- stg_front_deel__conversation

{{ config(
    materialized = 'view',
    schema = 'front',
    tags = ['front'],
    enabled = false
) }}

{% set conversation_subject_mapping = {
    'queue for assignment': 'ready_for_assignment',
    'ready for assignment': 'ready_for_assignment',
    'get you started': 'welcome',
    'welcome to legalpad': 'automatic_legalpad_invite',
    'case initiation': 'case_initiation_production',
    'kind reminder on completing': 'automatic_followup',
    'meet your immigration team': 'immigration_team_intro',
    'pending our team': 'pending_team_review',
    'review notes': 'post_intake_review',
    'complete questionnaire': 'automatic_legalpad_collaborator_invite',
    're:': 'client_response'
} %}

with final as (
    select
        -- IDs
        a.id as conversation_id,
        a.teammate_id,
        a.last_message_id,

        -- Strings
        a.recipient_handle as conversation_recipient,
        a.recipient_role as conversation_recipient_role,
        a.status as conversation_status,
        a.subject as conversation_subject,
        -- case statement to assign a subject type to the conversation. The mapping for this is at the top of the file.
        case
            {% for search_term, subject_type in conversation_subject_mapping.items() %}
                when contains(lower(conversation_subject), '{{ search_term }}')
                    then '{{ subject_type }}'
            {% endfor %}
            else 'other'
        end as conversation_subject_type,

        -- Numerics

        -- Booleans

        -- Dates

        -- Timestamps
        a.created_at as conversation_created_at,
        a._fivetran_synced as fivetran_synced,
        a._fivetran_deleted as fivetran_deleted

        -- Semi-structured data

    from {{ source('front_deel', 'conversation') }} as a
)

select *
from final
where fivetran_deleted = false
