-- int_outreach_emails.sql

{{ config(
    materialized = 'table',
    schema = 'sales',
    tags = ['daily']
) }}

with outreach_emails as (

    select * from {{ ref('stg_outreach_emails') }}

),

outreach_team as (

    select * from {{ ref('stg_outreach_team') }}

),

outreach_user_team as (

    select * from {{ ref('stg_outreach_user_team') }}

),

outreach_users as (

    select
        u.*,
        listagg(distinct t.team_name, ', ') as team_list
    from {{ ref('stg_outreach_users') }} as u
        left join outreach_user_team as ut
            on u.outreach_user_id = ut.user_id
        left join outreach_team as t
            on ut.team_id = t.team_id
    group by all

),


outreach_mailbox as (

    select * from {{ ref('stg_outreach_mailbox') }}

),

outreach_user_mailbox as (

    select
        mb.*,
        u.*
    from outreach_mailbox as mb
        left join outreach_users as u
            on mb.mailbox_user_id = u.outreach_user_id
),

prospects as (select * from {{ ref('stg_outreach_prospects') }}),

data_connections as (select * from {{ ref('stg_outreach_data_connection') }}),

final as (
    select
        ml.*,
        um.*,
        split_part(um.mailbox_email,'@',2) as mailbox_domain,
        account.outreach_data_connection_id as salesforce_account_id,
        p.outreach_prospect_id,
        p.prospect_company,
        p.prospect_name,
        p.prospect_job_title
    from outreach_emails as ml
        left join outreach_user_mailbox as um
            on ml.relationship_mailbox_id = um.mailbox_id
        left join prospects as p
            on ml.relationship_prospect_id = p.outreach_prospect_id
        left join data_connections as account
            on
                p.relationship_account_id = account.outreach_data_connection_parent_id
                and account.outreach_data_connection_parent_type = 'account'
)

select * from final
