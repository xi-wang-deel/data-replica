-- int_deel_hr_time_tracking_timesheet_reports

{{
  config(
    materialized = 'incremental',
    incremental_strategy='delete+insert',
    unique_key = 'unique_key',
    schema = 'deel_hr',
    tags = ['daily'],
    transient = false
  )
}}

with timesheet_reports as (
    select
        contract_id,
        payroll_cycle_id,
        interpretation_category,
        event_type,
        data_source,
        records_count,
        event_timestamp
    from {{ ref('stg_webhooks_stream__timesheet_report') }}

    {% if is_incremental() %}
        where event_timestamp >= (select dateadd(day, -3, max(event_timestamp)) from {{ this }})
    {% endif %}

    qualify event_timestamp = max(event_timestamp) over (
        partition by contract_id, payroll_cycle_id, interpretation_category
    )

),

contracts as (
    select
        contract_id,
        contract_oid,
        client_legal_entity_id as legal_entity_id,
        organization_id,
        org_country_full_name
    from {{ ref('int_contracts') }}
),

joined as (
    select
        tr.contract_id as contract_oid,
        c.contract_id,
        tr.payroll_cycle_id,
        tr.interpretation_category,
        tr.event_type,
        tr.data_source,
        tr.records_count,
        tr.event_timestamp,
        c.legal_entity_id,
        c.organization_id,
        c.org_country_full_name
    from timesheet_reports as tr
        inner join contracts as c on tr.contract_id = c.contract_oid
),

final as (
    select
        {{ dbt_utils.generate_surrogate_key(['contract_id', 'payroll_cycle_id', 'interpretation_category']) }} as unique_key,
        *
    from joined
)

select * from final
