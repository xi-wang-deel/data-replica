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
active_payroll_types as (
    select
        payroll_legal_entity_id,
        listagg(
            case
                when (experience_type = 'GP' and is_soft_gp_enabled) then 'PAYROLL_CONNECT'
                when (experience_type = 'GP' and has_embedded_payroll_enabled) then 'US_PAYROLL'
                else experience_type
            end,
            ', '
        ) as active_payroll_type
    from {{ ref('stg_deel_employment__payroll_settings') }}
    where is_payroll_entity_setting_active = true
    group by 1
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

/* CTE to calculate the ops fields in PAM - https://admin.deel.network/ticket-assignment-manager/gp-entities?includeDeelEntities=false&term=95482 -  */
{% set ops_prm_roles = {
    'eor prm': 'eor_prm',
    'gp prm': 'gp_prm',
    'prm': 'prm',
    'prm backup': 'prm_backup',
    'sgp prm': 'sgp_prm'
    }
%}

{% set ops_csm_roles = {
    'customer success manager (csm)': 'csm',
    'peo csm': 'peo_csm'
    }
%}

ops_assigned_people as (
    select
        legal_entity_id,

        {% for key, alias in ops_prm_roles.items() %}
            nullif(listagg(
                case when lower(assigned_role) = '{{ key }}' then assigned_email end, ' - '
            ) within group (order by assigned_email asc), '') as list_{{ alias }}_email,
        {% endfor %}

        {% for key, alias in ops_csm_roles.items() %}
            nullif(listagg(
                case when lower(assigned_role) = '{{ key }}' then assigned_email end, ' - '
            ) within group (order by assigned_email asc), '') as list_{{ alias }}_email
            {%- if not loop.last %},{% endif %}
        {% endfor %}

    from {{ ref('int_entity_assignments_activity') }}
    where is_current_state = true
    group by 1
),
/* END of CTE to calculate PAM fields */

product_admin_entity_tags as (
    select
        legal_entity_id,
        nullif(listagg(tag_name, ' - ') within group (order by tag_name asc), '') as list_tag_name
    from {{ ref('product_admin_tags') }}
    group by 1
),

final as (
    select
        -- IDs
        pe.payroll_legal_entity_id,
        le.organization_id as payroll_organization_id,
        flpc.first_payroll_event_id,
        flppc.first_parallel_payroll_event_id,
        flrpc.first_regular_payroll_event_id,
        flpc.last_payroll_event_id,
        flrpc.last_regular_payroll_event_id,
        ecm.expenses_categories_last_updated_by_id,
        peo__ed.prism_client_id as peo__prism_client_id,

        -- Strings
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

        case
            when apt.active_payroll_type like 'GP' or apt.active_payroll_type like 'PAYROLL_CONNECT' or apt.active_payroll_type like 'US_PAYROLL' then
                case
                    when gp__rcce.payroll_legal_entity_id is not null then 'PRM'
                    else 'PIM'
                end
        end as gp__pam_entity_ownership,

        {% for key, alias in ops_prm_roles.items() %}
            ops.list_{{ alias }}_email,
        {% endfor %}

        {% for key, alias in ops_csm_roles.items() %}
            ops.list_{{ alias }}_email,
        {% endfor %}

        paet.list_tag_name,

        -- Numerics
        le.count_gp_contracts_active,
        le.count_peo_contracts_active,
        le.count_eor_contracts_active,
        ecm.count_expenses_categories_mapped,

        -- Booleans
        aps.payroll_legal_entity_id is not null as has_active_payroll_settings,
        ce.payroll_legal_entity_id is not null as has_cycle_last_complete_day,
        g2n.client_legal_entity_id is not null as has_g2n_cycle_last_complete_day,
        le.is_fx_config_enabled,
        neec.country_code is not null as is_entity_country_deel_local_enabled,

        -- Dates
        flpc.first_cycle_start_date,
        flppc.first_parallel_cycle_start_date,
        flrpc.first_regular_cycle_start_date,
        flpc.last_cycle_start_date,
        flrpc.last_regular_cycle_start_date,

        -- Timestamps
        le.created_at as payroll_entity_created_at,
        ecm.expenses_categories_last_updated_at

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
        left join ops_assigned_people as ops
            on pe.payroll_legal_entity_id = ops.legal_entity_id
        left join product_admin_entity_tags as paet
            on pe.payroll_legal_entity_id = paet.legal_entity_id
        left join {{ ref('stg_google_sheets_deel__native_engine_enabled_countries') }} as neec
            on le.country_code = neec.country_code
)

select *
from final
