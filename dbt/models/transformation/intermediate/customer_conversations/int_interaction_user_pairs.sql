-- int_interaction_user_pairs.sql

{{ config(
    materialized = 'table',
    schema = 'customer_conversations',
    tags = ['daily']
) }}

with

final as (

    select
        {{ dbt_utils.generate_surrogate_key(['a.interaction_key', 'a.participant_email', 'b.participant_email']) }} as unique_key,
        a.interaction_key,
        a.conversation_key,
        a.channel,
        a.organization_id as client_organization_id,
        a.participant_email as deel_participant_email,
        b.participant_email as client_participant_email,
        a.last_profile_id as deel_participant_profile_id,
        a.profile_type as deel_participant_profile_type,
        a.profile_category as deel_participant_profile_category,
        a.contract_oid as deel_participant_contract_oid,
        a.job_title as deel_participant_job_title,
        b.last_profile_id as client_participant_profile_id,
        b.profile_type as client_participant_profile_type,
        b.profile_category as client_participant_profile_category,
        b.contract_oid as client_participant_contract_oid,
        b.job_title as client_participant_job_title
    from {{ ref('int_interaction_participants') }} as a
        inner join {{ ref('int_interaction_participants') }} as b
            on
                a.interaction_key = b.interaction_key
                and a.is_deel = true
                and b.is_deel = false

)

select *
from final
