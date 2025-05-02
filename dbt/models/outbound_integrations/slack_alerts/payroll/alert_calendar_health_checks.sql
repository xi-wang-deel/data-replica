-- alert_calendar_health_checks.sql

{{ config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_OUTBOUND_INTEGRATIONS_DB'),
    schema = 'slack_alerts',
    tags = ['slack_alerts']
) }}

{% set calendar_dates =
    {
        'expected_payroll_submission_date': 'submission',
        'expected_payroll_publishing_date': 'processing',
        'expected_payroll_approval_date': 'approval',
        'expected_payroll_funding_date': 'funding',
        'expected_payslips_published_date': 'payslip published',
        'expected_pay_date': 'pay date'
    } %}

{% set eor_calendar_dates =
    {
        'expected_payroll_submission_date': 'submission',
        'expected_payroll_publishing_date': 'processing',
        'expected_payslips_published_date': 'payslip published',
        'expected_pay_date': 'pay date'
    }
%}

with fact_payroll_cycles as (
    select * from {{ ref('fact_payroll_cycles') }}
),

-- store the calendar dates that is missing
missing_calendar as (
    select
        payroll_event_id,
        case
            when experience_type != 'EOR'
                then array_to_string(
                    array_construct(
                        {% for col, value in calendar_dates.items() %}
                            {% if not loop.first %}, {% endif %}
                            case when {{ col }} is null then '{{ value }}' end
                        {% endfor %}
                    ), ', '
                )
            when experience_type = 'EOR'
                then array_to_string(
                    array_construct(
                        {% for col, value in eor_calendar_dates.items() %}
                            {% if not loop.first %}, {% endif %}
                            case when {{ col }} is null then '{{ value }}' end
                        {% endfor %}
                    ), ', '
                )
        end as calendar_health_check

    from fact_payroll_cycles
    where is_missing_payroll_calendar = true
),

-- store the calendar dates that is 61 or more days ahead cycle start date
calendar_above_threshold as (
    select
        payroll_event_id,
        case
            when experience_type != 'EOR'
                then array_to_string(
                    array_construct(
                        {% for col, value in calendar_dates.items() %}
                            {% if not loop.first %}, {% endif %}
                            case when (datediff(day, cycle_start_date, {{ col }}) >= 61) then '{{ value }}' end
                        {% endfor %}
                    ), ', '
                )
            when experience_type = 'EOR'
                then array_to_string(
                    array_construct(
                        {% for col, value in eor_calendar_dates.items() %}
                            {% if not loop.first %}, {% endif %}
                            case when (datediff(day, cycle_start_date, {{ col }}) >= 61) then '{{ value }}' end
                        {% endfor %}
                    ), ', '
                )
        end as calendar_health_check
    from fact_payroll_cycles
    where has_calendar_date_above_threshold = true
),

-- store the calendar dates that is 30 or more days before cycle start date
calendar_before_cycle_start_date as (
    select
        payroll_event_id,
        case
            when experience_type != 'EOR'
                then array_to_string(
                    array_construct(
                        {% for col, value in calendar_dates.items() %}
                            {% if not loop.first %}, {% endif %}
                            case when (datediff(day, cycle_start_date, {{ col }}) <= -30) then '{{ value }}' end
                        {% endfor %}
                    ), ', '
                )
            when experience_type = 'EOR'
                then array_to_string(
                    array_construct(
                        {% for col, value in eor_calendar_dates.items() %}
                            {% if not loop.first %}, {% endif %}
                            case when (datediff(day, cycle_start_date, {{ col }}) <= -30) then '{{ value }}' end
                        {% endfor %}
                    ), ', '
                )
        end as calendar_health_check
    from fact_payroll_cycles
    where has_calendar_date_before_start_date = true
),

-- give more details about the order sequence of calendar dates
calendar_date_order as (
    select
        payroll_event_id,
        case
            when experience_type = 'EOR'
                then
                    case
                        when
                            expected_payroll_publishing_date::date < expected_payroll_submission_date::date
                            then 'Processing before submission'
                        when
                            expected_payslips_published_date::date < expected_payroll_publishing_date::date
                            then 'Payslip published before processing'
                        when expected_pay_date::date < expected_payslips_published_date::date then 'Pay date before payslip published'
                    end
            when experience_type != 'EOR' and coalesce(payroll_payment_method, 'DEEL') = 'DEEL'
                then
                    case
                        when
                            expected_payroll_publishing_date::date < expected_payroll_submission_date::date
                            then 'Processing before submission'
                        when expected_payroll_approval_date::date < expected_payroll_publishing_date::date then 'Approval before processing'
                        when expected_payroll_funding_date::date < expected_payroll_approval_date::date then 'Funding before approval'
                        when expected_payslips_published_date::date < expected_payroll_funding_date::date then 'Payslip published before funding'
                        when expected_pay_date::date < expected_payslips_published_date::date then 'Pay date before payslip published'
                    end
            when experience_type != 'EOR' and coalesce(payroll_payment_method, 'DEEL') != 'DEEL' then
                case
                    when expected_payroll_publishing_date::date < expected_payroll_submission_date::date then 'Processing before submission'
                    when expected_payroll_approval_date::date < expected_payroll_publishing_date::date then 'Approval before processing'
                    when expected_payslips_published_date::date < expected_payroll_approval_date::date then 'Payslip published before approval'
                    when expected_pay_date::date < expected_payslips_published_date::date then 'Pay date before payslip published'
                end
        end as calendar_health_check
    from fact_payroll_cycles
    where is_payroll_calendar_wrong_order = true
),

unioned_all_calendar_health_check as (
    select
        payroll_event_id,
        'MISSING CALENDAR DATES: ' || calendar_health_check as calendar_health_check
    from missing_calendar
    union all
    select
        payroll_event_id,
        'CALENDAR DATES 61 OR MORE AFTER CYCLE START DATE' || ': ' || calendar_health_check as calendar_health_check
    from calendar_above_threshold
    union all
    select
        payroll_event_id,
        'CALENDAR DATES 30 OR MORE BEFORE CYCLE START DATE' || ': ' || calendar_health_check as calendar_health_check
    from calendar_before_cycle_start_date
    union all
    select
        payroll_event_id,
        'CALENDAR DATES IN WRONG ORDER' || ': ' || calendar_health_check as calendar_health_check
    from calendar_date_order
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
        pc.payroll_settings_id,
        pc.experience_type,
        org.organization_id,
        org.csm_email,
        org.name as organization_name,
        pc.payroll_legal_entity_id as entity_id,
        le.legal_entity_name as entity_name,
        pc.payroll_legal_entity_country_code as entity_country_code,
        pc.payroll_cycle_reference as cycle_reference,
        pc.cycle_start_date,
        pc.is_first_regular_cycle,
        u.calendar_health_check,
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
        inner join unioned_all_calendar_health_check as u
            on pc.payroll_event_id = u.payroll_event_id
    where
        year(pc.calendar_cycle_start_date) in ('2025', '2026') -- 2025 and 2026 calendar dates as requested by stakeholder
        and pc.cycle_start_date >= current_date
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
        pc.payroll_settings_id,
        pc.experience_type,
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
