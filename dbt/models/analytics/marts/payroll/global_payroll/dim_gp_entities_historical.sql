-- dim_gp_entities_historical.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    unique_key = 'payroll_settings_id',
    schema = 'payroll',
    tags = ['hourly']
) }}

with gp_entity_settings as (
    select *
    from {{ ref('stg_deel_employment__payroll_settings') }}
    where experience_type = 'GP'
),

agg_entity_settings as (
    select
        payroll_legal_entity_id,
        min(created_at) as first_payroll_setting_created_at,
        max(created_at) as last_payroll_setting_created_at
    from gp_entity_settings
    group by 1
),

icp as (
    select *
    from {{ ref('stg_deel_public__icps') }}
),

gp_enabled_date as (
    select
        payroll_legal_entity_id,
        min(created_at) as gp_enabled_at
    from gp_entity_settings
    group by 1
),

active_contracts as (
    select
        payroll_legal_entity_id,
        count(distinct contract_oid) as count_active_gp_contracts
    from {{ ref('fact_gp_employments_activity') }}
    where activity_date = current_date()
    group by 1
),

entities as (
    select *
    from {{ ref('dim_legal_entity') }}
),

active_entities as (
    select distinct payroll_legal_entity_id
    from {{ ref('fact_payroll_entities_activity') }}
    where
        experience_type in ('GP')
        --just incase there is a delay in refresh at midnight
        and date = current_date - 1
),

entities_w_active_payroll_event as (
    select
        payroll_legal_entity_id,
        count(distinct payroll_event_id) as open_payroll_events
    from {{ ref('int_payroll_events') }}
    where
        cycle_state in ('LOCKED', 'OPEN')
        and experience_type = 'GP'
    group by 1
),

first_payroll_cycle_by_entity as (
    select
        payroll_legal_entity_id,
        min(cycle_start_date) as first_payroll_cycle_generated_at,
        min(cycle_end_date) as first_payroll_cycle_completed_at,
        min(first_payroll_submitted_at) as first_payroll_submitted_at
    from {{ ref('int_payroll_calendar_steps_mapped') }}
    group by 1
),

first_parallel_cycle_date_by_entity as (
    select
        payroll_legal_entity_id,
        min(cycle_start_date) as first_parallel_payroll_cycle_generated_at,
        min(cycle_end_date) as first_parallel_payroll_cycle_completed_at,
        min(first_payroll_submitted_at) as first_parallel_payroll_submitted_at,
        min(first_payroll_approved_at) as first_parallel_payroll_approved_at
    from {{ ref('int_payroll_calendar_steps_mapped') }}
    where is_first_parallel_cycle = true
    group by 1
),

first_regular_cycle_date_by_entity as (
    -- CTE to get timestamps based in the payroll event steps
    -- for payment step, the timestamp in payroll event steps is useful for SELF (CLIENT) payroll cycle payments
    select
        payroll_legal_entity_id,
        min(cycle_start_date) as first_regular_payroll_cycle_generated_at,
        min(iff(is_payroll_entity_setting_active = true, cycle_start_date, null)) as first_regular_active_pg_cycle_start_date,
        min(cycle_end_date) as first_regular_payroll_cycle_completed_at,
        min(first_payroll_submitted_at) as first_regular_payroll_submitted_at,
        min(first_payroll_approved_at) as first_regular_payroll_approved_at,
        min(first_payroll_mark_paid_at) as first_regular_payroll_mark_paid_at, -- useful for SELF payment cycles
        min(first_payroll_mark_completed_at) as first_regular_payroll_mark_completed_at
    from {{ ref('int_payroll_calendar_steps_mapped') }}
    where payroll_event_type = 'REGULAR'
    group by 1
),

first_regular_cycle_dimensions as (
    select
        payroll_legal_entity_id,
        cycle_action_state as first_regular_cycle_action_state,
        payroll_payment_method as first_regular_payroll_payment_method
    from {{ ref('int_payroll_calendar_steps_mapped') }}
    where is_first_regular_cycle
),

first_regular_cycle_payout_packages as (
    /*
        CTE to get 1st regular cycle for DEEL payment. If the 1st REGULAR cycle is DEEL payment, the CTE will return records
        For SELF payment for 1st REGULAR cycle, the return will be null meaning that the first payment timestamp should
            come from payroll event steps
    */
    select
        pp.legal_entity_id,
        min(pp.updated_at) as first_regular_payroll_paid_at
    from {{ ref('stg_deel_employment__payout_packages') }} as pp
        inner join {{ ref('int_payroll_entities_enriched') }} as pee
            -- join to check only the first regular cycle
            on pp.payroll_event_id = pee.first_regular_payroll_event_id
    where
        pp.deleted_at is null
        and pp.is_completed
        and pp.informational_status != 'INFORMATIONAL' --INFORMATIONAL = SELF = CLIENT pays third-parties and salaries
    group by 1
),

payment_method_update as (
    select
        legal_entity_id,
        min(case when payment_method = 'DEEL' then updated_at::date end) as switched_to_deel_payment_at
    from entities
    group by 1
),

chart_accounts as (
    select
        payroll_legal_entity_id,
        count(gp_gl_chart_account_id) as number_chart_account
    from {{ ref('stg_deel_employment__global_ledger_chart_accounts') }}
    group by 1
),

customer_deliverables as (
    select
        legal_entity_id,
        count(distinct customer_deliverable_id) as count_customer_deliverables
    from {{ ref('int_gp_customer_deliverables') }}
    group by 1
),

cost_centers as (
    select
        client_legal_entity_id,
        count(distinct cost_centers_id) as count_cost_centers
    from {{ ref('stg_deel_public__cost_centers') }}
    group by 1
),

gp_pricing as (
    select distinct legal_entity_id
    from {{ ref('int_gp_pricing') }}
),

funding_request_g2n_feature as (
    select
        legal_entity_id,
        max(created_at) as funding_request_g2n_feature_enabled_at
    from {{ ref('stg_deel_public__legal_entity_settings') }}
    where key = 'IS_THIRD_PARTY_FUNDING_ENABLED'
    group by 1
),

most_recent_approved_cycle_by_entity as (
    select
        payroll_legal_entity_id,
        max(cycle_start_date) as most_recent_approved_cycle_start_date,
        max(cycle_end_date) as most_recent_approved_cycle_end_date
    from {{ ref('int_payroll_calendar_steps_mapped') }}
    where
        --removes current month and future cycles
        cycle_start_date < date_trunc(month, current_date())
        and experience_type = 'GP'
        and first_payroll_approved_at is not null
    group by 1
),

ee_in_last_approved_regular_cycles as ( --g2n employees in last approved regular gp cycles
    select
        pc.payroll_legal_entity_id,
        pc.payroll_event_id,
        pc.cycle_start_date,
        sum(pc.g2n_total_employees) as count_gp_employees_in_last_approved_cycle
    from {{ ref('fact_payroll_cycles') }} as pc
    where
        pc.payroll_event_type = 'REGULAR'
        and pc.experience_type = 'GP'
        --gets only approved gp cycles
        and pc.first_payroll_approved_at is not null
        --removes future regular cycles
        and pc.cycle_start_date <= current_date
    group by all
    -- selecting the last approved regular cycle per entity
    qualify row_number() over (partition by pc.payroll_legal_entity_id order by pc.cycle_start_date desc) = 1
),

gp_app_access as (
    select
        legal_entity_id,
        value,
        created_at as gp_employee_app_access_allowed_at
    from {{ ref('stg_deel_public__legal_entity_settings') }}
    where key = 'ALLOW_GP_EMPLOYEE_APP_ACCESS'
),

gainsight_projects as (
    select
        organization_id,
        min(created_at) as first_gainsight_project_created_at
    from {{ ref('gainsight_success_plan') }}
    where
        success_plan_type = 'GP'
    group by all
),

deel_fin_account_factory_accounts_deduped as (
    select *
    from {{ ref('stg_deel_fin_account_factory__accounts') }}
    qualify row_number() over (partition by legal_entity_id order by status asc) = 1 --TODO: hotfix to unblock dag. ticket for real fix: https://letsdeel.atlassian.net/browse/DTP-297
),

alivere_screening as (
    select
        a.legal_entity_id,
        a.status,
        f.created_at as alivere_screening_submitted_at
    from {{ ref('stg_deel_payroll_processing_api__sub_ledger_account') }} as a
        left join deel_fin_account_factory_accounts_deduped as f
            on a.legal_entity_id = f.legal_entity_id
),

/* int_entity_assignments is the model to identify the PRMs and PIMs at entity level for GP entities */
entity_assignments as (
    select distinct
        legal_entity_id,
        assigned_role,
        listagg(distinct assigned_email, ' | ') within group (order by assigned_email)
            over (partition by legal_entity_id, assigned_role)
            as list_emails
    from {{ ref('int_entity_assignments_activity') }}
    where
        is_most_recent_non_deleted = true
        and is_month_last_day_or_now = 1
),

/* getting the CFM assigned to each country. The CFM for an specific entity will be the CFM of the entity's country  */
country_cfms as (
    select
        ca.country_code,
        listagg(distinct u.email, ' | ') within group (order by u.email) as country_cfm
    from {{ ref('int_country_assignments_activity') }} as ca
        left join {{ ref('stg_deel_public__admin_profile') }} as ap -- to get user IDs
            on ca.admin_profile_id = ap.admin_profile_id
        left join {{ ref('stg_deel_public__users') }} as u
            on ap.user_id = u.user_id
    where
        ca.assigned_role in ('CFM', 'CFM Backup', 'CFM Regional Controller', 'CFM Team Lead')
        and ca.calendar_activity_date = current_date()
    group by 1
),

first_regular_approved_cycle_start_dates as (
    select
        pe.payroll_legal_entity_id,
        min(pe.cycle_start_date) as first_regular_approved_cycle_start_date
    from {{ ref('int_payroll_events') }} as pe
        inner join {{ ref('int_payroll_calendar_steps_mapped') }} as c
            on pe.payroll_event_id = c.payroll_event_id
    where
        c.first_payroll_approved_at is not null
        and pe.payroll_event_type = 'REGULAR'
    group by all
),

regular_complete_cycle_entities as (
    select payroll_legal_entity_id
    from {{ ref('int_payroll_events') }}
    where
        experience_type = 'GP'
        and payroll_event_type = 'REGULAR'
        and cycle_action_state = 'COMPLETE'
    group by 1
    having min(cycle_start_date) is not null
),

most_recent_submitted_by_entity as (
    select
        payroll_legal_entity_id,
        max(last_payroll_submitted_at) as last_payroll_submitted_at
    from {{ ref('int_payroll_calendar_steps_mapped') }}
    where
        --removes current month and future cycles
        cycle_start_date < date_trunc(month, current_date())
        and experience_type = 'GP'
    group by 1
),

last_gl_report as (
    select
        payroll_legal_entity_id,
        max(created_at) as last_gl_report_created_at
    from {{ ref('stg_deel_employment__global_ledger_reports') }}
    group by all
),

prm_handover as (
    select *
    from {{ ref('stg_google_sheets_deel__prm_entity_handover_feedbacks') }}
),

final as (
    select
        -- IDs
        settings.payroll_settings_id,
        settings.payroll_legal_entity_id,
        settings.icp_id,
        entities.organization_id,
        stg_entities.payroll_implementation_tracker_board_id,

        -- Strings
        settings.cycle_type,
        entities.legal_entity_name,
        entities.country_code,
        entities.payment_method,
        icp.name as icp_name,
        alivere.status as alivere_screening_status,
        entity_prm.list_emails as entity_prm,
        entity_pim.list_emails as entity_pim,
        country_cfms.country_cfm,
        settings.deactivation_reason,
        settings.deactivation_subreason,
        settings.deactivation_reason_additional_details,
        frcd.first_regular_cycle_action_state,
        frcd.first_regular_payroll_payment_method,
        /*
            The entity ownership for GP and USP entities follows the following rule since June 10th 2025:
            - PRM: owns all the entity cycles after the entity's first COMPLETED REGULAR cycle
            - PIM: owns the entity until the first COMPLETED REGULAR cycle

            Admin link with Ownership data point following the same logic:
            https://admin.deel.network/ticket-assignment-manager/gp-entities?includeDeelEntities=false
        */
        case
            when rcce.payroll_legal_entity_id is not null then 'PRM'
            else 'PIM'
        end as pam_entity_ownership,
        ph.prm_email,
        ph.pim_email,
        ph.comments as handover_comment,


        -- Booleans
        gp_pricing.legal_entity_id is not null as has_pricing_set,
        cd.count_customer_deliverables is not null as has_customer_deliverable_document,
        settings.is_payroll_entity_setting_active,
        settings.has_embedded_payroll_enabled,
        settings.is_soft_gp_enabled,
        entities.was_onboarded_with_existing_payroll_provider,

        /* by default, all entities have the value TRUE for the ALLOW_GP_EMPLOYEE_APP_ACCESS key and
            it is not stored in the datasource if it has not been changed  */
        coalesce(gp_app_access.value, true) as has_allowed_gp_employee_app_access,

        entities.is_gp_customer_deliverables_enabled,
        active_entities.payroll_legal_entity_id is not null as is_payroll_entity_active,
        active_payroll_event.payroll_legal_entity_id is not null as has_active_payroll_events,
        settings.deactivated_at is not null as is_deactivated_entity,
        coalesce(
            row_number() over (partition by entities.organization_id order by first_cycle.first_payroll_cycle_generated_at asc) = 1,
            false
        ) as is_first_onboarded_entity, -- first entity to onboard logic
        fr.legal_entity_id is not null as has_funding_request_g2n_enabled,

        -- Numerics
        active_payroll_event.open_payroll_events,
        coalesce(chart_accounts.number_chart_account, 0) as number_chart_account,
        cd.count_customer_deliverables,
        coalesce(active_contracts.count_active_gp_contracts, 0) as count_active_gp_contracts,
        coalesce(cc.count_cost_centers, 0) as count_cost_centers,
        eelc.count_gp_employees_in_last_approved_cycle,
        frce.first_regular_active_pg_cycle_start_date,
        regular_approved.first_regular_approved_cycle_start_date,
        datediff(day, mrs.last_payroll_submitted_at, current_date()) as days_since_last_submission,
        ph.handover_rating,
        ph.implementation_rating,

        -- Timestamps

        /* in case the entity does not have an entry in datasource bc it is a true by default
            the gp_employee_app_access_allowed_at will be the date when gp was enabled
        */
        case
            when gp_app_access.value = false then null
            else coalesce(gp_app_access.gp_employee_app_access_allowed_at, gp_enabled_date.gp_enabled_at)
        end as gp_employee_app_access_allowed_at,

        entities.gp_customer_deliverables_enabled_at,
        payment_method_update.switched_to_deel_payment_at,
        gp_enabled_date.gp_enabled_at,
        first_cycle.first_payroll_cycle_generated_at,
        first_cycle.first_payroll_cycle_completed_at,
        first_cycle.first_payroll_submitted_at,
        gain.first_gainsight_project_created_at,
        iff(
            gain.first_gainsight_project_created_at > frce.first_regular_payroll_cycle_completed_at,
            entities.created_at,
            greatest_ignore_nulls(entities.created_at, gain.first_gainsight_project_created_at)
        ) as entity_created_at_adj,
        -- definition time from entity creation to first regular cycle end date
        case
            when frce.first_regular_payroll_cycle_completed_at is not null
                then timestampdiff(hour, entity_created_at_adj, frce.first_regular_payroll_cycle_completed_at)
        end as time_to_onboard_entity_hours_raw,
        round(case
            when time_to_onboard_entity_hours_raw >= 0
                then time_to_onboard_entity_hours_raw / 24
            else 0
        end, 2) as time_to_onboard_entity_days,
        entities.created_at,
        entities.updated_at,
        settings.created_at as entity_setting_created_at,
        aes.first_payroll_setting_created_at,
        aes.last_payroll_setting_created_at,
        settings.deactivated_at,
        frce.first_regular_payroll_cycle_generated_at,
        frce.first_regular_payroll_cycle_completed_at,
        frce.first_regular_payroll_submitted_at,
        mrs.last_payroll_submitted_at,
        frce.first_regular_payroll_approved_at,
        /*
           To get the first regular payment timestamp, should check payout request for DEEL payments (EXECUTIONAL payout packages)
            and payroll event steps for SELF payments
         */
        coalesce(payout_packages.first_regular_payroll_paid_at, frce.first_regular_payroll_mark_paid_at)
            as first_regular_payroll_paid_at,
        frce.first_regular_payroll_mark_completed_at,
        fpce.first_parallel_payroll_cycle_generated_at,
        fpce.first_parallel_payroll_cycle_completed_at,
        fpce.first_parallel_payroll_submitted_at,
        fpce.first_parallel_payroll_approved_at,
        alivere.alivere_screening_submitted_at,
        gl.last_gl_report_created_at,
        case
            when mrc.most_recent_approved_cycle_start_date is null then null
            when
                --entity run at least one approved regular cycle (already onboarded) before the previous complete month
                frce.first_regular_payroll_approved_at::date < date_trunc(month, current_date()) - interval '1 months'
                --entity has no approved cycle run in the previous complete month
                and mrc.most_recent_approved_cycle_start_date < date_trunc(month, current_date()) - interval '1 months'
                then true
            else false
        end as is_gp_soft_churn,
        case
            --we identify an entity as soft churn a month after the last approved cycle
            when is_gp_soft_churn then mrc.most_recent_approved_cycle_end_date + interval '1 months'
        end as gp_soft_churn_date,
        case
            when mrc.most_recent_approved_cycle_start_date is null then null
            when
                --entity run at least one approved regular cycle (already onboarded) before the previous 2 complete month
                frce.first_regular_payroll_approved_at::date < date_trunc(month, current_date()) - interval '2 months'
                and (
                    -- entity deactivated
                    not settings.is_payroll_entity_setting_active
                    --entity has no approved cycle run in the previous 2 complete month
                    or mrc.most_recent_approved_cycle_start_date < date_trunc(month, current_date()) - interval '2 months'
                )
                then true
            else false
        end as is_gp_hard_churn,
        case
            /*
            --use the earliest of "deactivated date" or "when entity was identified as hard churn"
            --we identify an entity as hard churn 2 months after the last approved cycle
            */
            when is_gp_hard_churn then to_date(
                array_min(
                    array_construct(settings.deactivated_at::date, mrc.most_recent_approved_cycle_end_date + interval '2 months')
                )
            )
        -- coalesce(settings.deactivated_at::date, mrc.most_recent_approved_cycle_end_date + interval '2 months')
        end as gp_hard_churn_date,
        mrc.most_recent_approved_cycle_start_date,

        fr.funding_request_g2n_feature_enabled_at,
        coalesce(
            gl.last_gl_report_created_at is not null
            and chart_accounts.number_chart_account > 0
            and cc.count_cost_centers > 0, false
        ) as is_gl_configured_with_cost_centers,

        coalesce(
            gl.last_gl_report_created_at is not null
            and chart_accounts.number_chart_account > 0, false
        ) as is_gl_configured

    from gp_entity_settings as settings
        inner join entities
            on settings.payroll_legal_entity_id = entities.legal_entity_id
        left join agg_entity_settings as aes
            on settings.payroll_legal_entity_id = aes.payroll_legal_entity_id
        left join active_entities
            on settings.payroll_legal_entity_id = active_entities.payroll_legal_entity_id
        left join active_contracts
            on settings.payroll_legal_entity_id = active_contracts.payroll_legal_entity_id
        left join payment_method_update
            on settings.payroll_legal_entity_id = payment_method_update.legal_entity_id
        left join first_payroll_cycle_by_entity as first_cycle
            on settings.payroll_legal_entity_id = first_cycle.payroll_legal_entity_id
        left join entities_w_active_payroll_event as active_payroll_event
            on settings.payroll_legal_entity_id = active_payroll_event.payroll_legal_entity_id
        left join chart_accounts
            on settings.payroll_legal_entity_id = chart_accounts.payroll_legal_entity_id
        left join first_parallel_cycle_date_by_entity as fpce
            on settings.payroll_legal_entity_id = fpce.payroll_legal_entity_id
        left join first_regular_cycle_date_by_entity as frce
            on settings.payroll_legal_entity_id = frce.payroll_legal_entity_id
        left join first_regular_cycle_dimensions as frcd
            on settings.payroll_legal_entity_id = frcd.payroll_legal_entity_id
        left join customer_deliverables as cd
            on settings.payroll_legal_entity_id = cd.legal_entity_id
        left join gp_pricing
            on settings.payroll_legal_entity_id = gp_pricing.legal_entity_id
        left join funding_request_g2n_feature as fr
            on settings.payroll_legal_entity_id = fr.legal_entity_id
        left join icp
            on settings.icp_id = icp.icp_id
        left join most_recent_approved_cycle_by_entity as mrc
            on settings.payroll_legal_entity_id = mrc.payroll_legal_entity_id
        left join most_recent_submitted_by_entity as mrs
            on settings.payroll_legal_entity_id = mrs.payroll_legal_entity_id
        left join cost_centers as cc
            on settings.payroll_legal_entity_id = cc.client_legal_entity_id
        left join gp_enabled_date
            on settings.payroll_legal_entity_id = gp_enabled_date.payroll_legal_entity_id
        left join gp_app_access
            on settings.payroll_legal_entity_id = gp_app_access.legal_entity_id
        left join ee_in_last_approved_regular_cycles as eelc
            on settings.payroll_legal_entity_id = eelc.payroll_legal_entity_id
        left join gainsight_projects as gain
            on entities.organization_id = gain.organization_id
        left join alivere_screening as alivere
            on settings.payroll_legal_entity_id = alivere.legal_entity_id
        left join first_regular_cycle_payout_packages as payout_packages
            on settings.payroll_legal_entity_id = payout_packages.legal_entity_id

        /* adding list as string of PRM and PIMs assigned to GP entities */
        left join entity_assignments as entity_prm
            on
                settings.payroll_legal_entity_id = entity_prm.legal_entity_id
                and entity_prm.assigned_role = 'PRM'
        left join entity_assignments as entity_pim
            on
                settings.payroll_legal_entity_id = entity_pim.legal_entity_id
                and entity_pim.assigned_role = 'PIM'

        /* adding list as string of CFMs assigned to GP entity's country */
        left join country_cfms
            on entities.country_code = country_cfms.country_code

        left join {{ ref('stg_deel_public__legal_entities') }} as stg_entities
            on settings.payroll_legal_entity_id = stg_entities.legal_entity_id
        left join first_regular_approved_cycle_start_dates as regular_approved
            on settings.payroll_legal_entity_id = regular_approved.payroll_legal_entity_id
        left join regular_complete_cycle_entities as rcce
            on settings.payroll_legal_entity_id = rcce.payroll_legal_entity_id
        left join last_gl_report as gl
            on settings.payroll_legal_entity_id = gl.payroll_legal_entity_id
        left join prm_handover as ph
            on settings.payroll_legal_entity_id = ph.entity_id
)

select *
from final

--pipeline_error : https://letsdeel.atlassian.net/browse/DR-28954
qualify row_number() over (partition by payroll_settings_id order by created_at asc) = 1
