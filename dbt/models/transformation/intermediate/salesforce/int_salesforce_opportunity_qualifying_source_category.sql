-- int_salesforce_opportunity_qualifying_source_category

{{ config(
    schema = 'salesforce',
    materialized = 'table',
    tags = ['salesforce']
) }}

with opportunities as (
    select * from {{ ref('stg_salesforce_deel__opportunities') }}
    where sales_qualified_date is not null
),

opportunity_history as (
    select * from {{ ref('stg_salesforce_deel__opportunities_daily') }}
),

users as (
    select * from {{ ref('stg_salesforce_deel__users') }}
),

account_users as (
    select * from {{ ref('int_account_users') }}
),

property_assignments as (
    select * from {{ ref('int_account_user_property_assignment') }}
),

opportunity_type as (
    select
        opportunity_id,
        min(opportunity_type_gtm) as opportunity_type_gtm
    from {{ ref('int_salesforce_opportunity_type_gtm') }}
    group by 1
),

-- Marketing Qualified Date & Reason of the contact gets overwritten, we need history to get the last one before sales qualification
mql_record as (
    select
        au.contact_id,
        pa.property_assigned_at as marketing_qualified_at,
        pa.property_assigned_at::date as marketing_qualified_date,
        pa.property_value as marketing_qualified_reason
    from property_assignments as pa
        inner join account_users as au
            on pa.account_user_id = au.account_user_id
    where pa.property = 'marketing_qualified_reason'
        and au.contact_id is not null
),

-- currently only new logo opportunity logic is defined
new_logo_opportunities as (
    select
        o.opportunity_id,
        o.opportunity_sdr_owner_id,
        o.opportunity_created_by_id,
        o.sales_qualified_date,
        ot.opportunity_type_gtm
    from opportunities as o
        inner join opportunity_type as ot
            on o.opportunity_id = ot.opportunity_id
    where ot.opportunity_type_gtm = 'new_logo'
),

base as (
    select
        nlo.opportunity_id,
        nlo.opportunity_sdr_owner_id,
        nlo.sales_qualified_date,
        oh.main_poc_c as opportunity_main_poc_contact_id,
        oh.method_of_booking_c as method_of_booking,
        u.role_group as opportunity_created_by_role_group,
        max(mqr.marketing_qualified_date) as last_marketing_qualified_date, -- before qualification
        max_by(mqr.marketing_qualified_reason, mqr.marketing_qualified_at) as last_marketing_qualified_reason, -- before qualification
        coalesce(datediff(day, last_marketing_qualified_date, nlo.sales_qualified_date) between 0 and 90, false) as is_marketing_qualified_to_sqo_within_90d,
    from
        new_logo_opportunities as nlo
            -- main POC and the method of booking of the opportunity gets overwritten, take them at the time of sales qualification
            left join opportunity_history as oh
                on nlo.opportunity_id = oh.id
                and nlo.sales_qualified_date = oh.partition_date
            left join users as u
                on nlo.opportunity_created_by_id = u.user_id
            -- get the last Marketing Qualified date& reason before qualification
            left join mql_record as mqr
                on opportunity_main_poc_contact_id = mqr.contact_id
                and nlo.sales_qualified_date > mqr.marketing_qualified_date
    group by all
),

final as (
    select
        opportunity_id,
        opportunity_main_poc_contact_id,
        sales_qualified_date,
        last_marketing_qualified_date,
        -- Determine qualifying source category
        case
            -- Partner Influenced
            when
                opportunity_sdr_owner_id is not null
                and (opportunity_created_by_role_group = 'Partner Manager'
                    or (is_marketing_qualified_to_sqo_within_90d = true
                        and last_marketing_qualified_reason in ('Partner Tradeshow', 'Partner Hosted Webinar', 'Partner Hosted Event', 'Partner Sponsored Event')
                        )
                    )
                    then 'Partner Influenced'

            -- Partner Demo
            when
                is_marketing_qualified_to_sqo_within_90d = true and last_marketing_qualified_reason = 'Partner Demo'
                    then 'Partner Demo'

            -- Partner Referral
            when
                opportunity_created_by_role_group = 'Partner Manager'
                    then 'Partner Referral'

            -- In-App Demo
            when
                is_marketing_qualified_to_sqo_within_90d = true and last_marketing_qualified_reason = 'In App Demo'
                    then 'In-App Demo'

            -- Self Signup
            when
                is_marketing_qualified_to_sqo_within_90d = true and last_marketing_qualified_reason = 'Free Account Sign Up'
                    then 'Self Sign Up'

            -- Direct Website Demo
            when
                (is_marketing_qualified_to_sqo_within_90d = true and last_marketing_qualified_reason = 'Website Direct Demo')
                or method_of_booking = 'Inbound'
                    then 'Direct Website Demo'

            -- Marketing Influence
            when
                is_marketing_qualified_to_sqo_within_90d = true
                and last_marketing_qualified_reason is not null
                and (opportunity_created_by_role_group = 'SDR' or opportunity_sdr_owner_id is not null)
                    then 'Marketing Influenced'

            -- SDR Outbound
            when
                opportunity_created_by_role_group = 'SDR'
                or opportunity_sdr_owner_id is not null
                or (is_marketing_qualified_to_sqo_within_90d = true and last_marketing_qualified_reason = 'SDR Outbound Demo')
                    then 'SDR Outbound'

            -- AE Outbound
            when
                opportunity_created_by_role_group = 'AE'
                then 'AE Outbound'

            -- 'CS Influenced' and 'CS Referral' TBD

            else 'Other'
        end as qualifying_source_category_gtm
    from base
)

select * from final
