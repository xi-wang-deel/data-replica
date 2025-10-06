-- int_eor_template_redline_requests.sql

{{
  config(
    materialized = 'table',
    schema = 'contracts',
    tags = ['hourly']
  )
}}

with final as (
    select
        -- IDs
        {{ dbt_utils.generate_surrogate_key(['r.template_redline_request_id', 'ri.template_redline_request_item_id']) }} as unique_key,
        r.template_redline_request_id,
        r.creator_profile_id,
        r.creator_organization_id,
        r.jira_issue_key,
        ri.template_redline_request_item_id,
        ris.template_redline_request_item_settings_id,

        -- Strings
        r.status as template_redline_request_status,
        ri.status as template_redline_request_item_status,
        r.current_step,
        ris.redline_request_type,
        ri.redline_request_reason_type,
        ri.custom_redline_request_reason_type,
        rp.requestor_email as creator_email,
        rp.requestor_full_name as creator_name,

        -- Numerics
        -- Booleans
        r.is_completed,
        ris.is_advanced,
        ris.is_enabled,
        -- Dates
        -- Timestamps
        r.created_at,
        r.resolution_at,
        r.cancellation_at,
        r.updated_at
        -- Semi-structured data

    from
        {{ ref('stg_deel_eor_experience__template_redline_requests') }} as r
        left join {{ ref('stg_deel_eor_experience__template_redline_request_items') }} as ri
            on r.template_redline_request_id = ri.template_redline_request_id
        left join {{ ref('stg_deel_eor_experience__template_redline_request_item_settings') }} as ris
            on ri.template_redline_request_item_settings_id = ris.template_redline_request_item_settings_id
        left join {{ ref('stg_deel_eor_experience__template_redline_request_participants') }} as rp
            on
                r.template_redline_request_id = rp.template_redline_request_id
                and rp.is_creator
)

select *
from final
qualify row_number() over (partition by unique_key order by updated_at) = 1
