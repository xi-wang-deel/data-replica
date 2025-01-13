-- int_outreach_calls.sql

{{ config(
    materialized = 'table',
    schema = 'sales',
    tags = ['daily']
) }}

with call_tags as (

    select
        outreach_call_id,
        array_agg(tag_name) as tag_array
    from {{ ref('stg_outreach_call_tags') }}
    group by 1
),

calls as (select * from {{ ref('stg_outreach_calls') }}),

users as (select * from {{ ref('stg_outreach_users') }}),

prospects as (select * from {{ ref('stg_outreach_prospects') }}),

purpose as (select * from {{ ref('stg_outreach_call_purpose') }}),

disposition as (select * from {{ ref('stg_outreach_call_disposition') }}),

data_connections as (select * from {{ ref('stg_outreach_data_connection') }}),


final as (
    select
        c.outreach_call_id,
        user.outreach_data_connection_id as salesforce_user_id,
        account.outreach_data_connection_id as salesforce_account_id,
        c.call_state,
        c.call_notes,
        c.call_direction,
        u.outreach_user_name,
        u.outreach_user_email,
        u.outreach_region,
        u.outreach_sub_region,
        p.outreach_prospect_id,
        p.prospect_company,
        p.prospect_name,
        p.prospect_job_title,
        pu.call_purpose,
        d.call_disposition,
        ct.tag_array,
        c.call_dialed_at,
        c.call_answered_at,
        c.call_completed_at,
        c.call_created_at

    from calls as c

        left join users as u
            on c.relationship_user_id = u.outreach_user_id

        left join prospects as p
            on c.relationship_prospect_id = p.outreach_prospect_id

        left join purpose as pu
            on c.relationship_call_purpose_id = pu.call_purpose_id

        left join disposition as d
            on c.relationship_call_disposition_id = d.call_disposition_id

        left join call_tags as ct
            on c.outreach_call_id = ct.outreach_call_id

        left join data_connections as user
            on
                c.relationship_user_id = user.outreach_data_connection_parent_id
                and user.outreach_data_connection_parent_type = 'user'

        left join data_connections as account
            on
                p.relationship_account_id = account.outreach_data_connection_parent_id
                and account.outreach_data_connection_parent_type = 'account'
)

select * from final
