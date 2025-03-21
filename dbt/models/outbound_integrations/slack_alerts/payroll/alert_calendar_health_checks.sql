-- alert_calendar_health_checks.sql

{{ config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_OUTBOUND_INTEGRATIONS_DB'),
    schema = 'slack_alerts',
    tags = ['slack_alerts']
) }}

with fact_payroll_cycles as (
    select * from {{ ref('fact_payroll_cycles') }}
),

-- cte to identify if it is the CSM or OBM responsible to fix calendar
cycle_owner as (
    select distinct
        payroll_legal_entity_id,
        -- After the first live payroll cycle it gets handed over to the CSM
        date_trunc(month, current_date) <= date_trunc(month, cycle_start_date) as is_obm_cycle_owner
    from fact_payroll_cycles
    where is_first_regular_cycle = true
),

-- cte to get cycle with calendar issues
payroll_cycle_enriched as (
    select
        org.organization_id,
        org.csm_email,
        org.name as organization_name,
        pc.payroll_legal_entity_id as entity_id,
        le.legal_entity_name as entity_name,
        pc.payroll_legal_entity_country_code as entity_country_code,
        pc.payroll_cycle_reference as cycle_reference,
        pc.cycle_start_date,
        pc.is_first_regular_cycle,
        case
            when pc.is_missing_payroll_calendar then 'Calendar is missing'
            when pc.has_calendar_date_above_threshold then 'Calendar date 61+ days after cycle start date'
            when pc.has_calendar_date_before_start_date then 'Calendar date 30+ days before cycle start date'
            when pc.is_payroll_calendar_wrong_order then 'Calendar date in incorrect order'
        end as calendar_health_check,
        -- creating link to access calendar data in admin
        'https://admin.deel.network/organizations/'
        || le.organization_id
        || '/entities/'
        || pc.payroll_legal_entity_id
        || '/payroll-group/'
        || pc.payroll_settings_id
        || '/calendar'
            as calendar_link
    from fact_payroll_cycles as pc
        inner join {{ ref('dim_legal_entity') }} as le
            on pc.payroll_legal_entity_id = le.legal_entity_id
        inner join {{ ref('dim_organization') }} as org
            on le.organization_id = org.organization_id
    where
        -- getting the cycle for the next three months as requested by stakeholder
        -- and cycle with calendar issue
        pc.cycle_start_date between current_date and current_date + interval '3 month'
        and pc.has_payroll_calendar_issue
),

org_csms as (
    select distinct csm_email
    from payroll_cycle_enriched
),

-- not all entities have OBM therefore I am getting the entity OBM and org OBM both in case one is missing
entity_obms as (
    select
        entity_id,
        owner_email as obm_email
    from {{ ref('cs_onboarding') }}
    -- GP, USP and PEO have one success plan for each entity. Not the same for other products
    qualify row_number() over (partition by entity_id order by created_date desc) = 1
),

org_obms as (
    select
        organization_id,
        owner_email as obm_email
    from {{ ref('cs_onboarding') }}
    -- one org could have more than one sucess plan, especially if it has multiples entities
    qualify row_number() over (partition by organization_id order by created_date desc) = 1
),

csm_slack_user_id as (
    select
        ddc.manager_work_email as csm_manager_work_email,
        ddc.manager_slack_user_id as csm_manager_slack_user_id,
        ddc.work_email as csm_work_email,
        ddc.slack_user_id as csm_slack_user_id
    from {{ ref('dim_deelers_categorization') }} as ddc
        inner join org_csms
            on ddc.work_email = org_csms.csm_email
),

entity_obm_slack_user_id as (
    select
        entity_obms.entity_id,
        entity_obms.obm_email,
        ddc.manager_work_email as obm_manager_work_email,
        ddc.manager_slack_user_id as obm_manager_slack_user_id,
        ddc.slack_user_id as obm_slack_user_id
    from {{ ref('dim_deelers_categorization') }} as ddc
        inner join entity_obms
            on ddc.work_email = entity_obms.obm_email
),

org_obm_slack_user_id as (
    select
        org_obms.organization_id,
        org_obms.obm_email,
        ddc.manager_work_email as obm_manager_work_email,
        ddc.manager_slack_user_id as obm_manager_slack_user_id,
        ddc.slack_user_id as obm_slack_user_id
    from {{ ref('dim_deelers_categorization') }} as ddc
        inner join org_obms
            on ddc.work_email = org_obms.obm_email
),

final as (
    select
        -- Org OBM for entities without Entity OBM. In case OBM or CSM are missing, Charles will be the default value
        coalesce(
            iff(co.is_obm_cycle_owner = false, csm.csm_manager_work_email, coalesce(eobm.obm_manager_work_email, oobm.obm_manager_work_email)),
            'charles.phillips@deel.com'
        ) as manager_work_email,
        -- Org OBM for entities without Entity OBM. In case OBM or CSM are missing, Charles will be the default value
        coalesce(
            iff(
                co.is_obm_cycle_owner = false, csm.csm_manager_slack_user_id, coalesce(eobm.obm_manager_slack_user_id, oobm.obm_manager_slack_user_id)
            ),
            'U05LDLHSC05'
        )
            as manager_slack_user_id,
        -- Org OBM for entities without Entity OBM. In case OBM or CSM are missing, Charles will be the default value
        coalesce(iff(co.is_obm_cycle_owner = false, pc.csm_email, coalesce(eobm.obm_email, oobm.obm_email)), 'charles.phillips@deel.com')
            as action_owner_email,
        pc.entity_id,
        pc.entity_country_code,
        pc.entity_name,
        pc.organization_id,
        pc.organization_name,
        pc.cycle_reference,
        pc.cycle_start_date,
        pc.calendar_link,
        pc.calendar_health_check

    from payroll_cycle_enriched as pc
        left join csm_slack_user_id as csm
            on pc.csm_email = csm.csm_work_email
        left join entity_obm_slack_user_id as eobm
            on pc.entity_id = eobm.entity_id
        left join org_obm_slack_user_id as oobm
            on pc.organization_id = oobm.organization_id
        left join cycle_owner as co
            on pc.entity_id = co.payroll_legal_entity_id
)

select *
from final
