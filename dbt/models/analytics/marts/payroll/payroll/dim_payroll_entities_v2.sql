-- dim_payroll_entities_v2.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'payroll',
    unique_key = 'payroll_legal_entity_id',
    tags = ['hourly']
) }}

/*
    All Experience Type CTEs
*/

with payroll_entities as (
    select distinct payroll_legal_entity_id
    from {{ ref('stg_deel_employment__payroll_settings') }}
),

-- entities with at least one payroll setting (payroll group) active
has_active_payroll_settings as (
    select payroll_legal_entity_id
    from {{ ref('stg_deel_employment__payroll_settings') }}
    group by all
    having count(*) > count_if(is_payroll_entity_setting_active = false)
),

-- entities with a cycle in the last complete day
cycle_entities as (
    select distinct payroll_legal_entity_id
    from {{ ref('int_payroll_entity_activity') }}
    where date = current_date - interval '1 day' --last complete day
),

-- entities with a cycle with G2N in the last complete day
g2n_cycle_entities as (
    select distinct client_legal_entity_id
    from {{ ref('int_g2n_reports') }}
    where current_date - interval '1 day' between work_cycle_start::date and work_cycle_end::date
),

-- TODO: move payroll type logic to a macro and change here and in int_legal_entity
-- TODO: create an slack alert to send to data payroll internal channel checking the assumption one entity one distinct experience type
active_payroll_types as (
    select distinct -- one entity could have 2+ active settings but only one experience type
        payroll_legal_entity_id,
        case
            when (experience_type = 'GP' and is_soft_gp_enabled) then 'PAYROLL_CONNECT'
            when (experience_type = 'GP' and has_embedded_payroll_enabled) then 'US_PAYROLL'
            else experience_type
        end as active_payroll_type
    from {{ ref('stg_deel_employment__payroll_settings') }}
    where is_payroll_entity_setting_active = true
),

non_active_payroll_types as (
    select -- one entity could have 2+ non-active settings and with different types
        payroll_legal_entity_id,
        listagg(distinct case
            when experience_type = 'GP' and is_soft_gp_enabled then 'PAYROLL_CONNECT'
            when experience_type = 'GP' and has_embedded_payroll_enabled then 'US_PAYROLL'
            else experience_type
        end,
        ', ') as non_active_payroll_type
    from {{ ref('stg_deel_employment__payroll_settings') }}
    where is_payroll_entity_setting_active = false
    group by all
),

first_last_payroll_cycles as (
    select
        payroll_legal_entity_id,
        /* MIN values */
        min(cycle_start_date) as first_cycle_start_date,
        min_by(payroll_event_id, cycle_start_date) as first_payroll_event_id,
        /* MAX values */
        max(cycle_start_date) as last_cycle_start_date,
        max_by(payroll_event_id, cycle_start_date) as last_payroll_event_id
    from {{ ref('int_payroll_events') }}
    group by all
),

first_last_regular_payroll_cycles as (
    select
        payroll_legal_entity_id,
        /* MIN values */
        min(cycle_start_date) as first_regular_cycle_start_date,
        min_by(payroll_event_id, cycle_start_date) as first_regular_payroll_event_id,
        /* MAX values */
        max(cycle_start_date) as last_regular_cycle_start_date,
        max_by(payroll_event_id, cycle_start_date) as last_regular_payroll_event_id
    from {{ ref('int_payroll_events') }}
    where payroll_event_type = 'REGULAR'
    group by all
),

first_last_parallel_payroll_cycles as (
    select
        payroll_legal_entity_id,
        min(cycle_start_date) as first_parallel_cycle_start_date,
        min_by(payroll_event_id, cycle_start_date) as first_parallel_payroll_event_id
    from {{ ref('int_payroll_events') }}
    where payroll_event_type = 'PARALLEL'
    group by all
),

/*
    GP Experience Type CTEs
*/

-- CTE to create PAM ownership logic
gp_regular_complete_cycle_entities as (
    select payroll_legal_entity_id
    from {{ ref('int_payroll_events') }}
    where
        experience_type = 'GP'
        and payroll_event_type = 'REGULAR'
        and cycle_action_state = 'COMPLETE'
    group by 1
    having min(cycle_start_date) is not null
),

/*
    PEO Experience Type CTEs
*/
peo_entity_details as (
    select
        deel_entity_id,
        prism_client_id
    from {{ ref('stg_deel_peo__peo_clients') }}
),

expenses_component_mapping as (
    select
        lec.legal_entity_id,
        max_by(lec.last_updated_by_id, lec.updated_at) as expenses_categories_last_updated_by_id,
        max(lec.updated_at) as expenses_categories_last_updated_at,
        count(*) as count_expenses_categories_mapped,
        case
            when count_expenses_categories_mapped = 66 then 'MAPPED'
            when count_expenses_categories_mapped = 0 then 'UNMAPPED'
            else 'PARTIAL'
        end as expenses_component_mapping_status
    from {{ ref('stg_deel_adjustments__legal_entity_categories') }} as lec
    group by all
),

expenses_component_mapping_adj as (
    select
        ecm.legal_entity_id,
        ecm.expenses_categories_last_updated_by_id,
        p.email as expenses_categories_last_updated_by_email,
        p.name as expenses_categories_last_updated_by_name,
        ecm.expenses_categories_last_updated_at,
        ecm.count_expenses_categories_mapped,
        ecm.expenses_component_mapping_status
    from expenses_component_mapping as ecm
        left join {{ ref('dim_profile') }} as p
            on ecm.expenses_categories_last_updated_by_id = p.profile_id
),

final as (
    select
        -- IDs
        /* All entity types */
        pe.payroll_legal_entity_id,
        le.organization_id as payroll_organization_id,
        flpc.first_payroll_event_id,
        flppc.first_parallel_payroll_event_id,
        flrpc.first_regular_payroll_event_id,
        flpc.last_payroll_event_id,
        flrpc.last_regular_payroll_event_id,
        ecm.expenses_categories_last_updated_by_id,

        /* GP experience type specific fields - it includes the payroll types 'GP', 'PAYROLL_CONNECT', 'US_PAYROLL' */

        /* PEO experience type specific fields */
        peo__ed.prism_client_id as peo__prism_client_id,

        -- Strings
        /* All entity types */
        le.legal_entity_name as payroll_legal_entity_name,
        le.country_code as payroll_legal_entity_country_code,
        apt.active_payroll_type,
        napt.non_active_payroll_type,
        le.payment_method as payroll_legal_entity_payment_method,
        pec.payroll_region as payroll_legal_entity_region,
        pec.payroll_subregion as payroll_legal_entity_subregion,
        pec.payroll_region_tier as payroll_legal_entity_region_tier,
        ecm.expenses_categories_last_updated_by_email,
        ecm.expenses_categories_last_updated_by_name,
        ecm.expenses_component_mapping_status,

        /* GP experience type specific fields - it includes the payroll types 'GP', 'PAYROLL_CONNECT', 'US_PAYROLL' */
        case
            when apt.active_payroll_type in ('GP', 'PAYROLL_CONNECT', 'US_PAYROLL') then
                case
                    when gp__rcce.payroll_legal_entity_id is not null then 'PRM'
                    else 'PIM'
                end
        end as gp__pam_entity_ownership,

        /* PEO experience type specific fields */

        -- Numerics
        /* All entity types */
        case
            when apt.active_payroll_type in ('PAYROLL_CONNECT', 'US_PAYROLL', 'GP') then le.count_gp_contracts_active
            when apt.active_payroll_type = 'PEO' then le.count_peo_contracts_active
            when apt.active_payroll_type = 'EOR' then le.count_eor_contracts_active
        end as count_payroll_contracts_active,
        ecm.count_expenses_categories_mapped,

        /* GP experience type specific fields - it includes the payroll types 'GP', 'PAYROLL_CONNECT', 'US_PAYROLL' */
        /* PEO experience type specific fields */

        -- Booleans
        /* All entity types */
        aps.payroll_legal_entity_id is not null as has_active_payroll_settings,
        ce.payroll_legal_entity_id is not null as has_cycle_last_complete_day,
        g2n.client_legal_entity_id is not null as has_g2n_cycle_last_complete_day,

        /* Specific entity types */
        le.is_fx_config_enabled,

        /* GP experience type specific fields - it includes the payroll types 'GP', 'PAYROLL_CONNECT', 'US_PAYROLL' */
        /* PEO experience type specific fields */

        -- Dates
        /* All entity types */
        flpc.first_cycle_start_date,
        flppc.first_parallel_cycle_start_date,
        flrpc.first_regular_cycle_start_date,
        flpc.last_cycle_start_date,
        flrpc.last_regular_cycle_start_date,

        /* GP experience type specific fields - it includes the payroll types 'GP', 'PAYROLL_CONNECT', 'US_PAYROLL' */
        /* PEO experience type specific fields */

        -- Timestamps
        /* All entity types */
        le.created_at as payroll_entity_created_at,
        ecm.expenses_categories_last_updated_at

        /* GP experience type specific fields - it includes the payroll types 'GP', 'PAYROLL_CONNECT', 'US_PAYROLL' */
        /* PEO experience type specific fields */

    from payroll_entities as pe
        inner join {{ ref('int_legal_entity') }} as le --considering only entities in int legal entities pool
            on pe.payroll_legal_entity_id = le.legal_entity_id
        left join has_active_payroll_settings as aps
            on pe.payroll_legal_entity_id = aps.payroll_legal_entity_id
        left join cycle_entities as ce
            on pe.payroll_legal_entity_id = ce.payroll_legal_entity_id
        left join active_payroll_types as apt
            on pe.payroll_legal_entity_id = apt.payroll_legal_entity_id
        left join non_active_payroll_types as napt
            on pe.payroll_legal_entity_id = napt.payroll_legal_entity_id
        left join gp_regular_complete_cycle_entities as gp__rcce
            on pe.payroll_legal_entity_id = gp__rcce.payroll_legal_entity_id
        left join {{ ref('stg_seeds_countries') }} as pec
            on le.country_code = pec.alpha_2
        left join first_last_payroll_cycles as flpc
            on pe.payroll_legal_entity_id = flpc.payroll_legal_entity_id
        left join first_last_regular_payroll_cycles as flrpc
            on pe.payroll_legal_entity_id = flrpc.payroll_legal_entity_id
        left join first_last_parallel_payroll_cycles as flppc
            on pe.payroll_legal_entity_id = flppc.payroll_legal_entity_id
        left join peo_entity_details as peo__ed
            on pe.payroll_legal_entity_id = peo__ed.deel_entity_id
        left join g2n_cycle_entities as g2n
            on pe.payroll_legal_entity_id = g2n.client_legal_entity_id
        left join expenses_component_mapping_adj as ecm
            on pe.payroll_legal_entity_id = ecm.legal_entity_id

)

select *
from final

qualify -- temp hotfix
    row_number() over (partition by payroll_legal_entity_id order by payroll_entity_created_at desc) = 1
