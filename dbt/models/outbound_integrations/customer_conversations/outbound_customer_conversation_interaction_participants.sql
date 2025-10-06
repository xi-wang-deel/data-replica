-- outbound_customer_conversation_interaction_participants.sql

{{ config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_OUTBOUND_INTEGRATIONS_DB'),
    schema = 'customer_conversations',
    tags = ['daily']
) }}

with final as (

    select
        unique_key,
        interaction_key,
        conversation_key,
        channel,
        organization_id,
        participant_email,
        is_deel,
        is_sender,
        last_profile_id,
        profile_type,
        profile_category,
        contract_oid,
        job_title
    from {{ ref('fact_customer_conversation_interaction_participants') }}

)

select *
from final
