{{ config(
    materialized = 'table',
    schema = 'salesforce',
    tags = ['salesforce']
  )
}}
    select
        otm.id as opportunity_team_member_id,
        otm.opportunity_id,
        otm.user_id,
        otm.name as team_member_name,
        otm.photo_url,
        otm.title,
        otm.team_member_role,
        otm.opportunity_access_level,
        otm.created_date,
        otm.created_by_id,
        otm.last_modified_date,
        otm.last_modified_by_id,
        otm.system_modstamp,
        otm.is_deleted,
        otm._fivetran_synced


    from  {{ source('salesforce','opportunity_team_member') }} otm

    order by 1