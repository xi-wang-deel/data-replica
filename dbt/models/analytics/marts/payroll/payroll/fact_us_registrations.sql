-- fact_us_registrations.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    unique_key = 'middesk_registration_id',
    schema = 'payroll',
    tags = ['hourly']
) }}

with final as (
    select -- IDs
        {{ dbt_utils.generate_surrogate_key(['r.middesk_registration_id', ' item.value:"agency"::string', 'item.value:"key"::string', 'item.value:"value"::string']) }} as unique_key,
        r.middesk_registration_id,
        r.middesk_registration_oid,
        r.legal_entity_id,
        r.organization_id,
        r.deel_profile_id,

        -- Strings
        r.middesk_registration_state,
        r.middesk_registration_status,
        r.registration_url,
        r.city,
        item.value:"agency"::string as agency,
        item.value:"key"::string as agency_key,
        item.value:"label"::string as agency_label,
        item.value:"state"::string as agency_state,
        item.value:"status"::string as agency_status,
        item.value:"updated_at"::timestamp as agency_updated_at,
        item.value:"value"::string as agency_value,

        --Booleans
        r.wants_foreign_reg,
        r.wants_sui,
        r.wants_swh,
        r.wants_local_reg,
        r.is_peo,

        -- Timestamps
        r.created_at,
        r.updated_at

    from {{ ref('stg_deel_managed_hr__middesk_registrations') }} as r,
        lateral flatten(input => r.items) as item
)

select *
from final
