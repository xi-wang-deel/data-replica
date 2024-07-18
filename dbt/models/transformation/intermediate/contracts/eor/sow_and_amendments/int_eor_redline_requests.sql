-- int_eor_redline_requests.sql

{{
  config(
    materialized = 'table',
    unique_key = 'termination_id',
    schema = 'deel_eor_experience',
    tags = ['hourly']
  )
}}

-- Use Staging tables to replicate the exact logic used for the status filters on Admin Platform.
-- Subject to change when the logic for these filters change.
with onboarding_statuses as (

    select
        eeof.eor_contract_id, -- Aggregate to guarantee uniqueness, but this should be default be unique already
        min(eeos.name) as onboarding_status
    from {{ ref('stg_deel_public__eor_employee_onboarding_flows') }} as eeof
        inner join {{ ref('stg_deel_public__eor_employee_flow_statuses') }} as eefs
            on eeof.onboarding_id = eefs.eor_employee_onboarding_flow_id
        inner join {{ ref('stg_deel_public__eor_employee_onboarding_statuses') }} as eeos
            on eefs.eor_employee_onboarding_status_id = eeos.status_id
    where eeos.name in ('Onboarding.EA.EASigning.Paused', 'Onboarding.EA.EASigning.AwaitingToSendEA')
    group by 1

),

final as (

    select
        -- IDs
        {{ dbt_utils.generate_surrogate_key(['r.redline_request_id', 'r.eor_contract_id', 'ri.redline_request_item_id']) }} as unique_key,
        r.redline_request_id,
        r.eor_contract_id,
        r.creator_profile_id,
        r.jira_issue_id,
        ri.redline_request_item_id,
        ris.redline_request_item_settings_id,

        -- Strings
        r.status as redline_request_status,
        ri.status as redline_request_item_status,
        case
            when r.status != 'IN_REVIEW' then null
            when onb.onboarding_status = 'Onboarding.EA.EASigning.Paused' then 'Preparing Documents - Pending legal review'
            when onb.onboarding_status = 'Onboarding.EA.EASigning.AwaitingToSendEA' then 'Preparing Documents - Awaiting EA send'
        --             else 'Preparing Documents' -- Commenting this out while we are unable to confirm exact logic
        end as redline_request_status_on_admin_platform,
        r.current_step,
        ris.redline_request_type,
        ri.redline_request_reason_type,
        ri.custom_redline_request_reason_type,

        -- Numerics
        -- Booleans
        r.is_confirmed_completed,
        r.is_applied_to_all_eor_employees,
        ris.is_advanced,
        ris.is_enabled,
        -- Dates
        -- Timestamps
        r.created_at,
        r.resolution_at,
        r.cancellation_at,
        r.updated_at
        -- Semi-structured data

    from {{ ref('stg_deel_eor_experience__contract_redline_request') }} as r
        left join {{ ref('stg_deel_eor_experience__contract_redline_request_item') }} as ri
            on r.redline_request_id = ri.contract_redline_request_id
        left join {{ ref('stg_deel_eor_experience__contract_redline_request_item_settings') }} as ris
            on ri.item_settings_id = ris.redline_request_item_settings_id
        left join onboarding_statuses as onb
            on r.eor_contract_id = onb.eor_contract_id

)

select *
from final
