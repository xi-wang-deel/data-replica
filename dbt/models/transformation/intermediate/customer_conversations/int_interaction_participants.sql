-- int_interaction_participants.sql

{{ config(
    materialized = 'table',
    schema = 'customer_conversations',
    tags = ['daily']
) }}

with interactions_flattened as (

    select
        i.interaction_key,
        i.conversation_key,
        i.channel,
        i.organization_id,
        f.value::string as participant_email,
        f.value::string ilike '%@deel.co%' as is_deel,
        false as is_sender
    from {{ ref('int_gong_interactions') }} as i,
        lateral flatten(input => i.participants_array) as f

    union all

    select
        i.interaction_key,
        i.conversation_key,
        i.channel,
        i.organization_id,
        f.value::string as participant_email,
        f.value::string ilike '%@deel.co%' as is_deel,
        f.value::string = i.sender_email as is_sender
    from {{ ref('int_zendesk_interactions') }} as i,
        lateral flatten(input => i.participants_array) as f

    union all

    select
        i.interaction_key,
        i.conversation_key,
        i.channel,
        i.organization_id,
        f.value::string as participant_email,
        f.value::string ilike '%@deel.co%' as is_deel,
        f.value::string = i.sender_email as is_sender
    from {{ ref('int_salesforce_email_interactions') }} as i,
        lateral flatten(input => i.participants_array) as f

    union all

    select
        i.interaction_key,
        i.conversation_key,
        i.channel,
        i.organization_id,
        f.value::string as participant_email,
        f.value::string ilike '%@deel.co%' as is_deel,
        false as is_sender
    from {{ ref('int_aws_email_interactions') }} as i,
        lateral flatten(input => i.participants_array) as f

    union all

    select
        i.interaction_key,
        i.conversation_key,
        i.channel,
        i.organization_id,
        f.value::string as participant_email,
        f.value::string ilike '%@deel.co%' as is_deel,
        false as is_sender
    from {{ ref('int_braze_interactions') }} as i,
        lateral flatten(input => i.participants_array) as f

    union all

    select
        i.interaction_key,
        i.conversation_key,
        i.channel,
        i.organization_id,
        f.value::string as participant_email,
        f.value::string ilike '%@deel.co%' as is_deel,
        true as is_sender
    from {{ ref('int_deel_ai_interactions') }} as i,
        lateral flatten(input => i.participants_array) as f

    union all

    select
        i.interaction_key,
        i.conversation_key,
        i.channel,
        i.organization_id,
        f.value::string as participant_email,
        f.value::string ilike '%@deel.co%' as is_deel,
        false as is_sender
    from {{ ref('int_hubspot_interactions') }} as i,
        lateral flatten(input => i.participants_array) as f

    union all

    select
        i.interaction_key,
        i.conversation_key,
        i.channel,
        i.organization_id,
        f.value::string as participant_email,
        f.value::string ilike '%@deel.co%' as is_deel,
        f.value::string = i.sender_email as is_sender
    from {{ ref('int_gainsight_interactions') }} as i,
        lateral flatten(input => i.participants_array) as f

),

final as (

    select
        {{ dbt_utils.generate_surrogate_key(['a.interaction_key', 'a.participant_email']) }} as unique_key,
        a.interaction_key,
        a.conversation_key,
        a.channel,
        a.organization_id,
        a.participant_email,
        a.is_deel,
        a.is_sender,
        max_by(p.profile_id, p.created_at) as last_profile_id,
        max_by(p.profile_type, p.created_at) as profile_type,
        max_by(p.profile_category, p.created_at) as profile_category,
        max_by(c.contract_oid, c.created_at) as contract_oid,
        max_by(c.job_title, c.created_at) as job_title
    from interactions_flattened as a
        left join {{ ref('int_email_profile_mapping') }} as epm
            on a.participant_email = epm.email
        left join {{ ref('int_profile') }} as p
            on epm.profile_id = p.profile_id
        left join {{ ref('int_contracts') }} as c
            on
                p.profile_id = c.worker_profile_id
                and (
                    (a.is_deel = false and a.organization_id::string = c.organization_id::string)
                    or (a.is_deel = true and c.organization_id = 3536)
                )
    group by all

)

select *
from final
