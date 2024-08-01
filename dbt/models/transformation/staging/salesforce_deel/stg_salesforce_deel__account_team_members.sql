-- stg_salesforce_deel__account_team_members.sql

{{ config(
    materialized = 'view',
    schema = 'salesforce_deel',
    tags = ['salesforce']
  )
}}


with final as (
    select
        id as account_team_member_id,
        account_id,
        user_id,
        team_member_role,
        created_date as account_team_member_created_at
    from {{ source('salesforce', 'account_team_member') }}
    where not is_deleted
        and not _fivetran_deleted
)

select * from final
