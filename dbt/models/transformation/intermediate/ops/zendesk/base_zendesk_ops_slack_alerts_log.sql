--base_zendesk_ops_slack_alerts_log.sql

{{ config(
    materialized = 'table',
    schema = 'ops',
    tags = ['zendesk_support']
) }}

with sent_results as (
    select

        r.unique_key,
        r.run_id,
        r.dag_name,
        f.value['SLACK_MESSAGE']::varchar as slack_message,
        f.value['TICKET_ID']::int as zendesk_ticket_id,
        f.value['OPS_ALERT_TYPE']::varchar as ops_alert_type,
        f.value['OPS_PLATFORM']::varchar as ops_platform,
        r.created_at
    from {{ ref('stg_deel_airflow__slack_alert_results') }} as r,
        lateral flatten(input => r.query_results) as f
),

final as (
    select

        -- IDs
        {{ dbt_utils.generate_surrogate_key(['unique_key', 'zendesk_ticket_id', 'ops_alert_type']) }} as unique_key,
        run_id,
        zendesk_ticket_id,

        -- Strings
        dag_name,
        slack_message,
        ops_alert_type,
        ops_platform,

        -- Timestamps
        created_at

    from sent_results
    where ops_platform = 'zendesk'
    qualify row_number() over (partition by unique_key order by created_at) = 1
)

select * from final
