-- int_salesforce_partner_relationship.sql

{{ config(
    schema = 'salesforce',
    materialized = 'table',
    tags = ['salesforce']
) }}

with partner_relationship as (
    select * from {{ ref('stg_salesforce_deel__partner_relationship') }}
),

accounts as (
    select * from {{ ref('stg_salesforce_deel__accounts') }}
),

users as (
    select * from {{ ref('stg_salesforce_deel__users') }}
),

opportunities as (
    select * from {{ ref('stg_salesforce_deel__opportunities') }}
),

final as (
    select
        pr.partner_relationship_id,
        pr.opportunity_id,
        pr.account_id,
        pr.original_partner_account_owner_manager_id,
        pr.original_partner_account_owner_id,
        pr.credited_partner_account_owner_id,
        u.user_id as partner_account_owner_id,
        u.manager_id as partner_account_owner_manager_id,
        pr.partner_account_id,
        o.opportunity_owner_id as opportunity_partner_owner_id,

        -- Strings
        a.account_name as partner_account_name,
        pr.partner_relationship_name,
        a.partner_channel,
        a.partner_sub_channel,
        a.partner_lead_source,
        a.partner_priority,
        pr.partner_type,
        pr.type,
        pr.partner_attribution_value,
        pr.partner_manager_attribution_value,
        a.account_domain,
        a.partner_tier,

        -- Numerics
        case
            when pr.type = 'Partner - Direct' then 1
            when pr.type = 'Partner - Re-attribution' then 2
            when pr.type = 'Partner - Expansion' then 3
            when pr.type = 'Partner - Opportunity Support' then 4
            when pr.type = 'Partner - Support - Expansion' then 5
        end as partner_type_order,

        -- Booleans
        pr.is_partner_qualifying_source,


        -- Dates
        pr.pro_created_date
    from
        partner_relationship as pr
        left join accounts as a
            on pr.partner_account_id = a.account_id
        left join users as u
            on a.account_owner_id = u.user_id
        left join opportunities as o
            on pr.opportunity_id = o.opportunity_id
)


select * from final
