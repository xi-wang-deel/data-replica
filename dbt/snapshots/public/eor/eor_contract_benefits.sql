{% snapshot eor_contract_benefits_snapshot %}

{{ config(
    tags = ['hourly', 'deel_snapshot', 'snapshot'],
    target_schema = 'deel_public',
    unique_key = 'eor_contract_benefit_id',
    strategy = 'check',
    check_cols = 'all',
    enabled = false,
  )
}}

-- disabling the snapshot as this table is no longer active in production

select
    id as eor_contract_benefit_id,
    eor_contract_id,
    status,
    try_to_number(client_contribution_total::varchar) as client_contribution_total,
    try_to_number(final_employee_contribution::varchar) as final_employee_contribution,
    registration_number,
    client_selected_provider_id,
    client_selected_plan_id,
    employee_selected_provider_id,
    employee_selected_plan_id,
    offered_by_client,
    offered_at,
    number_of_dependents,
    client_contribution_type,
    try_to_number(client_selection_monthly_cost::varchar) as client_selection_monthly_cost,
    try_to_number(employee_selection_monthly_cost::varchar) as employee_selection_monthly_cost,
    try_to_number(final_client_contribution::varchar) as final_client_contribution,
    cover_all,
    cover_dependents,

    last_ingest_at,
    ended_at,
    created_at,
    updated_at,
    null as deleted_at,

    "_meta/op" = 'd' as _fivetran_deleted,
    _record_merged_at::timestamp_tz as _fivetran_synced
from
    {{ source('deel_public_stream', 'eor_contract_benefits') }}

{% endsnapshot %}
