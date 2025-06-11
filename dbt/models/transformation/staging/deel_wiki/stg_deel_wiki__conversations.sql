-- stg_deel_wiki__conversations.sql

{{
  config(
    materialized = 'table',
    schema = 'deel_wiki',
    tags = ['hourly']
  )
}}

with final as (

    select

        -- IDs
        id::varchar as conversation_id,
        user_ref::varchar as user_id,

        -- internal users mapped to org_id 0
        iff(lower(user_type) in ('deel_admin', 'deel_slack', 'zapier_user', 'extension_user', 'slack_community_user'), 0, organization_id)::varchar
            as organization_id,

        -- no profile_id before 2024-03-10 in the source, filling in with last non-null value
        case
            when profile_id is null then last_value(profile_id ignore nulls) over (partition by user_id order by created_at)::varchar
            else profile_id::varchar
        end as profile_id,
        sunshine_conversation_id,

        -- Strings
        user_type,
        lower(user_email) as user_email,
        title,
        nullif(profile_type, 'missing') as profile_type_nullified,  -- returns null if 'missing'
        case
            when profile_type_nullified is null then last_value(profile_type_nullified ignore nulls) over (partition by user_id order by created_at)
            else profile_type
        end as profile_type_filled,

        case
            when lower(user_type) in ('deel_user', 'slack_external_user')
                then
                    case
                        when profile_type_filled is null or profile_type_filled = 'client' then 'client'
                        when profile_type_filled in ('employee', 'direct_employee', 'peo_employee', 'contractor') then 'worker'
                        when profile_type_filled = 'deel' then 'deel_internal'
                        else 'unknown'
                    end
            when lower(user_type) = 'support_user'
                then
                    case
                        when profile_type_filled in ('client', 'client_temporary') then 'chat_support_client'
                        when
                            profile_type_filled in ('employee', 'direct_employee', 'hris_direct_employee', 'peo_employee', 'contractor')
                            then 'chat_support_worker'
                        else 'chat_support_other'
                    end
            when lower(user_type) in ('deel_admin', 'deel_slack', 'zapier_user', 'extension_user', 'deel_user') then 'deel_internal'
            when lower(user_type) = 'deel_people_slack' then 'internal_slack_ask_people'
            when lower(user_type) in ('slack_community_user', 'deel_web', 'deel_everywhere') then lower(user_type)
            else 'unknown'
        end as user_category,

        case
            when lower(user_type) = 'slack_external_user' then 'slack integration'
            when contains(lower(user_type), 'slack') then 'slack'
            when contains(lower(user_type), 'zapier') then 'zapier'
            when lower(user_type) = 'chrome_extension' then 'chrome extension'
            when lower(user_type) = 'support_user' then 'chat support user'
            else 'app'
        end as channel,

        case
            when profile_type_filled in ('client', 'client_temporary') then 'client'
            when profile_type_filled = 'deel' or user_category = 'deel_internal' then 'deel_internal'
            when profile_type_filled = 'direct_employee' then 'gp'
            when profile_type_filled = 'hris_direct_employee' then 'hris_direct_employee'
            when profile_type_filled = 'employee' then 'eor'
            when profile_type_filled = 'peo_employee' then 'peo_employee'
            when profile_type_filled = 'contractor' then 'ic'
            else 'unknown'
        end as worker_type,

        -- Numerics
        -- Booleans
        -- Dates

        -- Timestamps
        created_at::timestamp as created_at

    from {{ source('wikijs_deel_stream', 'conversations') }}
    where "_meta/op" != 'd'

)

select
    *
    exclude (profile_type_nullified)
    rename (profile_type_filled as profile_type)
from final
