{% snapshot automation_rules_snapshot %}

{{ config(
    tags = ['hourly', 'deel_snapshot', 'snapshot'],
    target_schema = 'deel_public',
    unique_key = 'automation_rule_id',
    strategy = 'check',
    check_cols = 'all',
    enabled = false
  )
}}

-- this snapshot is disabled

select
    id as automation_rule_id,
    rulename as name,
    type,
    active as is_active,
    
    _fivetran_deleted,
    _fivetran_synced
from
    {{ source('deel_public', 'automationrules') }}

{% endsnapshot %}
