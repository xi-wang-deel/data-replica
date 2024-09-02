{{ config(
    materialized = 'table',
    schema = 'salesforce',
    tags = ['salesforce'],
    enabled = false
  )
}}
select
        atm.id as account_team_member_id,
        atm.account_id,
        atm.user_id,
        asu.user_name as team_member_name,
        atm.photo_url,
        atm.title,
        atm.team_member_role,
        atm.account_access_level,
        atm.opportunity_access_level,
        atm.case_access_level,
        atm.contact_access_level,
        atm.created_date,
        atm.created_by_id,
        atm.last_modified_date,
        atm.last_modified_by_id,
        atm.system_modstamp,
        atm.is_deleted,
        asu.department,
        atm._fivetran_synced


from
    {{ source('salesforce','account_team_member') }} as atm
    left join {{ ref('active_salesforce_users') }} as asu
        on atm.user_id = asu.user_id

order by 1
