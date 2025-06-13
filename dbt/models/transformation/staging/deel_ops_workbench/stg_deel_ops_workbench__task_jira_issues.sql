-- stg_deel_ops_workbench__task_jira_issues

{{ 
  config(
    materialized = 'view',
    schema = 'deel_ops_workbench',
    tags = ['hourly']
  ) 
}}

with final as (

    select
        id as unique_key,
        task_id,
        jira_issue_id,

        is_following as is_following_jira_updates,

        created_at,
        updated_at

    from {{ source('deel_ops_workbench', 'task_jira_issues') }}
    where _fivetran_deleted = false

)

select *
from final
