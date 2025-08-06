-- int_braze_interactions.sql

{{ config(
    materialized = 'table',
    schema = 'customer_conversations',
    tags = ['daily']
) }}

with final as (

-- TO-DO: Check if we can use API to get email subject/content
    select
        {{ dbt_utils.generate_surrogate_key(['a.unique_key', 'c.last_organization_id', "'braze'"]) }} as interaction_key,
        a.unique_key::string as conversation_key,
        'braze' as channel,
        'WIP' as subject,
        c.last_organization_id::string as organization_id,
        listagg(distinct b.email_address, ', ') as participants,
        array_agg(distinct b.email_address) as participants_array,
        to_timestamp_ntz(min(a.minimum_campaign_traffic_date)) as start_at,
        to_timestamp_ntz(max(a.traffic_date)) as end_at,
        --         concat('Campaign with ', a.email_sends::string, ' emails sent and ', a.unique_email_opens_in_campaign_all_time::string, ' emails opened') as interaction
        'WIP' as interaction
    from {{ ref('int_braze_performance') }} as a
        inner join {{ ref('stg_braze__email_send') }} as b
            on a.campaign_id::string = b.campaign_id::string
        inner join {{ ref('int_profile') }} as c
            on b.external_user_id::string = c.user_id::string
    where
        c.last_organization_id is not null
        and a.email_sends > 0
    group by all

)

select *
from final
