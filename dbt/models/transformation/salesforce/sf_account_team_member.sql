{{ config(
    materialized = 'table',
    schema = 'salesforce',
    tags = ['salesforce']
  )
}}
    select
        atm.id as account_team_member_id,
        atm.account_id,
        atm.user_id,
        users.user_name as team_member_name,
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
        atm._fivetran_synced


    from  {{ source('salesforce','account_team_member') }} atm

    left join transformation.dbt_salesforce.active_salesforce_users as users
    on users.user_id = atm.user_id

    order by 1