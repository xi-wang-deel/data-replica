-- fact_us_registrations.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    unique_key = 'middesk_registration_id',
    schema = 'payroll',
    tags = ['hourly']
) }}

with lateral_flatten_items as (
    -- since I am flattening, it only captures records where item is not null
    select
        r.middesk_registration_id,
        item.value:"agency"::string as agency,
        item.value:"key"::string as agency_key,
        item.value:"label"::string as agency_label,
        item.value:"state"::string as agency_state,
        item.value:"status"::string as agency_status,
        item.value:"updated_at"::timestamp as agency_updated_at,
        item.value:"value"::string as agency_value
    from {{ ref('stg_deel_managed_hr__middesk_registrations') }} as r,
        lateral flatten(input => r.items) as item
),

final as (
    select -- IDs
        {{ dbt_utils.generate_surrogate_key(['mr.middesk_registration_id', 'lfi.agency', 'lfi.agency_key']) }} as unique_key,
        mr.middesk_registration_id,
        mr.middesk_registration_oid,
        mr.legal_entity_id,
        mr.organization_id,
        mr.deel_profile_id,
        mr.jira_issue_id,

        -- Strings
        mr.jira_issue_key,
        mr.middesk_registration_state,
        mr.middesk_registration_status,
        mr.registration_url,
        mr.city,
        lfi.agency,
        lfi.agency_key,
        lfi.agency_label,
        lfi.agency_state,
        lfi.agency_status,
        lfi.agency_updated_at,
        lfi.agency_value,

        --Booleans
        mr.wants_foreign_reg,
        mr.wants_sui,
        mr.wants_swh,
        mr.wants_local_reg,
        mr.is_peo,
        mr.has_jira_ticket_open,

        -- Timestamps
        mr.created_at,
        mr.updated_at

    from {{ ref('stg_deel_managed_hr__middesk_registrations') }} as mr
        left join lateral_flatten_items as lfi
            on mr.middesk_registration_id = lfi.middesk_registration_id
)

select *
from final
