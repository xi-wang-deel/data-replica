-- int_eor_amendment_flows.sql

{{
  config(
    materialized = 'table',
    unique_key = 'amendment_id',
    schema = 'deel_eor_experience',
    tags = ['hourly']
  )
}}

-- Obtain timestamps for each critical amendment event. Get min and max for events that can happen multiple times
with timestamps as (

    select
        amendment_flow_id,
        max(case when amendment_transition_step = 'ACTIVATE' then next_status_timestamp end)
            as amendment_activated_timestamp,
        max(case when amendment_transition_step = 'CLIENT_CONFIRM' then next_status_timestamp end)
            as amendment_submitted_by_client_timestamp,
        min(case when amendment_transition_step = 'NEEDS_CLIENT_SIGNATURE' then next_status_timestamp end)
            as amendment_sow_sent_to_client_first_timestamp,
        max(case when amendment_transition_step = 'NEEDS_CLIENT_SIGNATURE' then next_status_timestamp end)
            as amendment_sow_sent_to_client_last_timestamp,
        max(case when amendment_transition_step = 'CLIENT_SIGN' then next_status_timestamp end)
            as amendment_sow_signed_by_client_timestamp,
        min(case when amendment_transition_step = 'NEEDS_EMPLOYEE_SIGNATURE' then next_status_timestamp end)
            as amendment_ea_sent_to_employee_first_timestamp,
        max(case when amendment_transition_step = 'NEEDS_EMPLOYEE_SIGNATURE' then next_status_timestamp end)
            as amendment_ea_sent_to_employee_last_timestamp,
        max(case when amendment_transition_step = 'EMPLOYEE_SIGN' then next_status_timestamp end)
            as amendment_ea_sent_signed_by_employee_timestamp,
        max(case when amendment_transition_step = 'REJECT' then next_status_timestamp end)
            as amendment_rejected_by_deel_timestamp,
        max(case when amendment_transition_step = 'CANCEL' then next_status_timestamp end)
            as amendment_cancelled_by_client_timestamp
    from {{ ref('int_eor_amendment_logs_aggregated') }}
    group by 1

),

final as (

    select
        flows.*,
        timestamps.amendment_activated_timestamp,
        timestamps.amendment_submitted_by_client_timestamp,
        timestamps.amendment_sow_sent_to_client_first_timestamp,
        timestamps.amendment_sow_sent_to_client_last_timestamp,
        timestamps.amendment_sow_signed_by_client_timestamp,
        timestamps.amendment_ea_sent_to_employee_first_timestamp,
        timestamps.amendment_ea_sent_to_employee_last_timestamp,
        timestamps.amendment_ea_sent_signed_by_employee_timestamp,
        timestamps.amendment_rejected_by_deel_timestamp,
        timestamps.amendment_cancelled_by_client_timestamp
    from {{ ref('stg_deel_eor_experience__amendment_flows') }} as flows
        left join timestamps
            on flows.amendment_id = timestamps.amendment_flow_id

)

select *
from final
