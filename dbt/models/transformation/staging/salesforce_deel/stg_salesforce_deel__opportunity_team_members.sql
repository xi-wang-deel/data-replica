-- stg_salesforce_deel__opportunity_team_members.sql

{{ config(
    materialized = 'view',
    schema = 'salesforce_deel',
    tags = ['salesforce']
  )
}}


with final as (
    select
        {{ dbt_utils.generate_surrogate_key(['user_id', 'opportunity_id', 'team_member_role']) }}
            as unique_key,
        opportunity_id,
        user_id as opportunity_team_member_id,
        team_member_role,
        created_date as opportunity_team_member_created_at
    from {{ source('salesforce', 'opportunity_team_member') }}
    where
        not is_deleted
        and not _fivetran_deleted
)

select * from final
