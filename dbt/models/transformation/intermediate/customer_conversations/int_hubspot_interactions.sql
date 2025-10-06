-- int_hubspot_interactions.sql

{{ config(
    materialized = 'table',
    schema = 'customer_conversations',
    tags = ['daily']
) }}

with last_org_id as (

    select
        account_user_email,
        deel_client_profile_id,
        organization_id
    from {{ ref('int_account_users') }}
    qualify row_number() over (partition by account_user_email order by coalesce(lead_created_at, contact_created_at) desc) = 1

),

final as (

    select
        {{ dbt_utils.generate_surrogate_key(['a.email_id', 'b.organization_id', "'hubspot'"]) }} as interaction_key,
        a.email_id::string as conversation_key,
        'hubspot' as channel,
        a.email_subject as subject,
        b.organization_id as organization_id,
        a.email_address as participants,
        [a.email_address] as participants_array,
        to_timestamp_ntz(a.email_created_at) as start_at,
        to_timestamp_ntz(a.email_created_at) as end_at,
        null as interaction
    from {{ ref('stg_hubspot_emails') }} as a
        left join last_org_id as b
            on a.email_address = b.account_user_email
    where b.organization_id is not null

)

select *
from final
