-- stg_zendesk_support_deel__groups.sql

{{ config(
    materialized = 'view',
    schema = 'zendesk_support',
    tags = ['zendesk_support']
) }}

with final as (
    select

        -- IDs
        id as group_id,

        -- Strings
        name,
        url,
        case
            when
                name in (
                    'Support L1',
                    'Watchmen',
                    'Norah',
                    'Layla',
                    'Platform',
                    'Isaac',
                    'People',
                    'Payments',
                    'Reviews',
                    'Platform - Priority',
                    'Phone Support',
                    'Premium Support'
                )
                or name like '% Support Team' or name like '%mails and Jira%' or name like '% - Priority' or name like '%Client Pod%'
                then 'L1 Support'
            when name in ('Support L2', 'L2 Country Specialists') or name like '% L2 Support' then 'L2 Support'
            when
                name like '% - NOT SUPPORT' and name not in (
                    'FinTech Support Leads - NOT SUPPORT',
                    'FinTech Support - NOT SUPPORT',
                    'Tech Ops - NOT SUPPORT'
                )
                then 'Not Support'
            when
                name in (
                    'FinTech Support Leads - NOT SUPPORT',
                    'FinTech Support - NOT SUPPORT',
                    'Tech Ops - NOT SUPPORT'
                )
                then 'L2 Tech Ops & Fintech'
            when name like '% - CSM Inbox' or name like '% - CSM inbox' or lower(name) like '%scale%' then 'CSM Scale'
            when name like '% - OBM Inbox' then 'OBM Inbox'
            when name like '% - Core Ops' then 'Core Ops'
            when lower(name) like '%testing%' then 'Testing'
            when lower(name) like '%bop%' then 'BOP'
            when lower(name) like '%temp%' then 'Temp'
            when lower(name) like '%hr experience%' or name in ('Employee Experience L2') then 'HR Experience'
            when lower(name) like '%payroll%' then 'Payroll'
            when lower(name) like '%mobility%' and name != 'Mobility Sales' then 'Mobility'
            when name = 'Mobility Sales' then 'Mobility Sales'
            when lower(name) like '%do not use%' then 'DO NOT USE'
            when lower(name) like '%sorted%' then 'Sorted'
            when name = 'Temp - GP Klarna Penny Tests' then 'Other'
            when name in (
                'People Email',
                'Payments Email',
                'Platform Emails',
                'Country team 2',
                'Core - Chats',
                'Core - Phone',
                'Country team 1',
                'Country team 4',
                'Country team 5',
                'Country team 3',
                'Country team ROW'
            ) then 'L1 Support'
            else 'Other'
        end as group_category,

        -- Numerics

        -- Booleans

        -- Dates

        -- Timestamps
        created_at,
        updated_at

        -- Semi-structured data

    /*from {{ source('zendesk_support', 'group') }}*/
    from raw.zendesk_support."GROUP" ---jinja for group fails so we use this

)

select *
from final
