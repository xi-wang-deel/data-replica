{% snapshot contracts_activity_snapshot %}

{{ config(
    tags = ['hourly', 'deel_snapshot', 'snapshot'],
    target_schema = 'deel_public',
    unique_key = 'contract_id',
    strategy = 'check',
    check_cols = 'all',
  )
}}

    select
        unique_key,
        date,
        contract_id,
        contract_oid,
        contract_type_main,
        contract_type_group,
        contract_status,
        admin_dash_link,
        is_active_on_date,
        created_at,
        actual_end_date,
        expected_end_date,
        end_date,
        activated_at,
        deactivated_at
    from
        {{ ref('fact_contracts_activity') }}
    where
        date between '2025-03-01' and '2025-03-10'
        and contract_type_main = 'eor'
{% endsnapshot %}
