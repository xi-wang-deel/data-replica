{% snapshot health_plans_snapshot %}

{{ config(
    tags = ['deel_snapshot', 'snapshot'],
    target_schema = 'deel_public',
    unique_key = 'health_plan_id',
    strategy = 'check',
    check_cols = ['_fivetran_synced', 'health_plan_group']
  )
}}

select 
    hp.id as health_plan_id,
    hp.name,
    hp.price,
    hp.currency,
    hp.index,
    hpg.name as health_plan_group,
    hp.created_at,
    hp.updated_at,
    hp.deleted_at,
    hp._fivetran_deleted,
    hp._fivetran_synced,
    current_timestamp() as dbt_snapshot_at
from 
    {{ source('postgres_rds_public', 'health_plans') }} hp
    left join {{ source('postgres_rds_public', 'health_plan_groups') }} hpg
        on hpg.id = hp.health_plan_group_id

{% endsnapshot %}