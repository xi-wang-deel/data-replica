--stg_legalpad_salesforce__campaign.sql

{{
  config(
    materialized = 'view',
    schema = 'salesforce_legalpad',
    tags = ['hourly', 'legalpad']
  )
}}

with source as (
    select
        -- ids
        id as campaign_id,
        parent_id as campaign_parentid,
        created_by_id as campaign_createdbyid,
        last_modified_by_id as campaign_lastmodifiedbyid,
        owner_id as campaign_owner_id,

        -- strings
        name as campaign_name,
        type as campaign_type,
        status as campaign_status,
        description,

        -- numerics
        budgeted_cost,
        actual_cost,
        expected_revenue,
        expected_response,
        number_sent,
        lead_goal_c as lead_goal,
        number_of_leads,
        number_of_contacts,
        number_of_responses,
        number_of_opportunities,
        amount_all_opportunities,
        amount_won_opportunities,
        hierarchy_number_of_leads,
        number_of_converted_leads,
        number_of_won_opportunities,
        hierarchy_number_of_contacts,
        hierarchy_number_of_opportunities,
        hierarchy_amount_all_opportunities,
        hierarchy_amount_won_opportunities,
        hierarchy_number_of_converted_leads,
        hierarchy_number_of_won_opportunities,

        -- booleans
        is_active as is_active,

        -- dates
        start_date as start_date,
        end_date as end_date,
        created_date as created_date,
        last_viewed_date as last_viewed_date,
        system_modstamp as system_modstamp,
        last_activity_date as last_activity_date,
        last_modified_date as last_modified_date
    from {{ source('salesforce_legalpad', 'campaign') }}
    where
        is_deleted = false
    )

select *
from source