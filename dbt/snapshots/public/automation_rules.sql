{% snapshot automation_rules_snapshot %}

{{ config(
    tags = ['deel_snapshot', 'snapshot'],
    target_schema = 'deel_public',
    unique_key = 'automation_rule_id',
    strategy = 'timestamp',
    updated_at = '_fivetran_synced',
  )
}}

select
    id as automation_rule_id,
    ruleName as name,
    type,
    active as is_active,
    
    _fivetran_deleted,
    _fivetran_synced,
    current_timestamp() as dbt_snapshot_at
from 
    {{ source('postgres_rds_public', 'automationrules') }}

{% endsnapshot %}
