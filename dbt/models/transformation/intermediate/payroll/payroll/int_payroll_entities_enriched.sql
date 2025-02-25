-- int_payroll_entities_enriched

{{
  config(
    materialized = 'table',
    unique_key = 'payroll_legal_entity_id',
    schema = 'payroll',
    tags = ['daily']
  )
}}

--TODO: move logic from dim_gp_entities_historical to this model

-- return all the experience types, aka the type of payroll
{% set experience_types = dbt_utils.get_column_values(
    table=ref('int_payroll_events'),
    where="experience_type in ('GP', 'EOR', 'PEO')",
    column='experience_type')
%}

with payroll_settings_aggregated_to_entity as (
    select
        payroll_legal_entity_id::varchar as payroll_legal_entity_id,
        sum(iff(is_payroll_entity_setting_active = true, 1, 0)) as count_active_payroll_settings,
        sum(iff(is_payroll_entity_setting_active = false, 1, 0)) as count_deactivated_payroll_settings,
        min(created_at) as first_payroll_setting_created_at,
        max(created_at) as last_payroll_setting_created_at,
        min(deactivated_at) as first_payroll_setting_deactivation_at,
        max(deactivated_at) as last_payroll_setting_deactivation_at,
        min(iff(has_embedded_payroll_enabled = true, created_at, null)) as usp_setting_created_at
    from {{ ref('stg_deel_employment__payroll_settings') }}
    group by 1
),

/*
    CTEs to identify when USP was enabled based in when the USP vendor was enabled
    USP Vendors:
        - EXECUPAY - first USP vendor, starting wo work with in April-2023
        - SYMMETRY - new USP vendor. Gradually migrating all EXECUPAY to the new vendor
 */
usp_vendor_mapping_history as (
    select
        replace(history['homeId']::varchar, '"', '') as legal_entity_id,
        min(created_at) as first_vendor_created_at
    from {{ ref('stg_deel_payroll_processing_api__vendor_mapping_history') }}
    where
        ( -- search for the USP vendors
            history['vendor']::varchar = 'SYMMETRY'
            or history['vendor']::varchar = 'EXECUPAY'
        )
        and history['homeTable']::varchar = 'BACKEND_LEGAL_ENTITY'
        and operation = 'CREATE' --only creation record in vendor mapping history table
    group by 1
),

usp_enablement as (
    select
        settings.payroll_legal_entity_id,
        -- few entities don't have EXECUPAY vendor record in data source so the payroll settings creation date is the best timestamp to track USP enablement
        case
            when vmh.first_vendor_created_at < settings.usp_setting_created_at
                then vmh.first_vendor_created_at
            else settings.usp_setting_created_at
        end as usp_enabled_at
    from payroll_settings_aggregated_to_entity as settings
        left join usp_vendor_mapping_history as vmh
            on settings.payroll_legal_entity_id = vmh.legal_entity_id
    where settings.usp_setting_created_at is not null
),

first_payroll_cycle as (
    select
        payroll_legal_entity_id,
        {% for et in experience_types %}
            min(iff(experience_type = '{{ et }}', cycle_start_date, null)) as first_{{ et | lower() }}_cycle_start_date,
            min(iff(experience_type = '{{ et }}' and payroll_event_type = 'REGULAR', cycle_start_date, null))
                as first_{{ et | lower() }}_regular_cycle_start_date
            {% if not loop.last %}, {% endif %}
        {% endfor %},
        min_by(payroll_event_id, iff(payroll_event_type = 'REGULAR', cycle_start_date, null)) as first_regular_payroll_event_id
    from {{ ref('int_payroll_events') }}
    group by 1
),

final as (
    select
        -- IDs
        ps.payroll_legal_entity_id,
        le.organization_id,

        -- Strings
        le.name as payroll_legal_entity_name,
        fpc.first_regular_payroll_event_id,

        -- Numerics
        ps.count_active_payroll_settings,
        ps.count_deactivated_payroll_settings,

        -- Booleans

        -- Dates
        {% for experience_type in experience_types %}
            first_{{ experience_type | lower() }}_cycle_start_date,
            first_{{ experience_type | lower() }}_regular_cycle_start_date,
        {% endfor %}

        -- Timestamps
        ps.first_payroll_setting_created_at,
        ps.last_payroll_setting_created_at,
        ps.first_payroll_setting_deactivation_at,
        ps.last_payroll_setting_deactivation_at,
        usp.usp_enabled_at

    from payroll_settings_aggregated_to_entity as ps
        left join {{ ref('stg_deel_public__legal_entities') }} as le
            on ps.payroll_legal_entity_id = le.legal_entity_id
        left join usp_enablement as usp
            on ps.payroll_legal_entity_id = usp.payroll_legal_entity_id
        left join first_payroll_cycle as fpc
            on ps.payroll_legal_entity_id = fpc.payroll_legal_entity_id
)

select *
from final
