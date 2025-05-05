-- test_active_contracts_monthly_count_snapshot

-- Note that this is a temporary model and will be dropped after the the investigation are completed.

{% snapshot test_active_contracts_monthly_count_snapshot %}
{{
    config(
        unique_key='unique_key',
        target_schema = 'contracts',
        strategy='check',
        check_cols=['active_contract_count'],
        tags = ['daily'],
    )
}}

select *
from {{ ref('int_test_monthly_active_contract_count') }}

{% endsnapshot %}