{% snapshot machine_learning_deel__org_churn_prediction_snapshot %}

{{
  config(
    tags = ['daily'],
    target_schema = 'machine_learning_deel',
    unique_key = 'organization_id',
    strategy = 'check',
    check_cols = 'all',
    invalidate_hard_deletes = true
  )
}}

select
    {{ dbt_utils.star(source('machine_learning_deel', 'org_churn_prediction')) }}
from
    {{ source('machine_learning_deel', 'org_churn_prediction') }}
where 1 = 2 -- todo remove this after source records are fixed for timestamp values

{% endsnapshot %}
