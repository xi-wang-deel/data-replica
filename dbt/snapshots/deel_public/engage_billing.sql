{% snapshot deel_public__engage_billing_snapshot %}

{{ config(
    tags = 'hourly',
    target_schema = 'deel_public',
    unique_key = 'id',
    strategy = 'check',
    check_cols = ['status', 'planned_stop_on_cycle', 'committed_until_cycle', 'committed_billable_seats', 'platform_enabled', 'legacy_enabled', 'has_used_trial', 'trial_end_date', 'trial_start_date', 'package_type', '_fivetran_deleted']
  )
}}

select
    {{ dbt_utils.star(source('deel_public', 'engage_billings')) }}
from
    {{ source('deel_public', 'engage_billings') }}

{% endsnapshot %}
