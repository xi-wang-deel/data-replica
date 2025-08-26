-- outbound_customer_conversation_interaction_user_pairs.sql

{{ config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_OUTBOUND_INTEGRATIONS_DB'),
    schema = 'customer_conversations',
    tags = ['daily']
) }}

with

final as (

    select
        unique_key,
        interaction_key,
        conversation_key,
        channel,
        client_organization_id,
        deel_participant_email,
        client_participant_email,
        deel_participant_profile_id,
        deel_participant_profile_type,
        deel_participant_profile_category,
        deel_participant_contract_oid,
        deel_participant_job_title,
        client_participant_profile_id,
        client_participant_profile_type,
        client_participant_profile_category,
        client_participant_contract_oid,
        client_participant_job_title
    from {{ ref('fact_customer_conversation_interaction_user_pairs') }}

)

select *
from final
