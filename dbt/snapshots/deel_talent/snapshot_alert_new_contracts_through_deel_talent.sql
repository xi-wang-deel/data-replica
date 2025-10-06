-- snapshot_alert_new_contracts_through_deel_talent.sql
-- temp snapshot
{% snapshot snapshot_alert_new_contracts_through_deel_talent %}
{{
    config(
        target_schema='slack_alerts',
        unique_key='contract_oid',
        strategy='timestamp',
        updated_at='activated_at_date'
    )
}}

select *
from {{ ref('alert_new_contracts_through_deel_talent') }}
{% endsnapshot %}