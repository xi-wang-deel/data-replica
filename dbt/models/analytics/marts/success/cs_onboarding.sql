-- cs_onboarding.sql

{{
  config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'customer_success',
    tags = ['bi_daily']
  )
}}

with success_plan as (
    select
        *,
        date_trunc(month, actual_start_date) as actual_start_month,
        date_trunc(month, start_date) as start_month,
        date_trunc(month, closed_date) as closed_month,
        case
            when lower(success_plan_type) in ('core', 'ic', 'eor', 'cor') 
                then dateadd(day, 35, sales_expected_go_live_date)
            when lower(success_plan_type) in ('gp', 'embedded payroll', 'managed usp', 'peo')
                then dateadd(day, -1, dateadd(month, 1, date_trunc(month, sales_expected_go_live_date)))
            else null
        end as delay_cutoff_date_sales,
        case
            when lower(success_plan_type) in ('core', 'ic', 'eor', 'cor') 
                then dateadd(day, 35, current_expected_go_live_date)
            when lower(success_plan_type) in ('gp', 'embedded payroll', 'managed usp', 'peo')
                then dateadd(day, -1, dateadd(month, 1, date_trunc(month, current_expected_go_live_date)))
            else null
        end as delay_cutoff_date_current,
        coalesce(
            delay_cutoff_date_sales is not null
            and current_date > delay_cutoff_date_sales,
            false
        ) as is_included_in_delay_analysis_sales,
        coalesce(
            delay_cutoff_date_sales is not null
            and current_date > delay_cutoff_date_current,
            false
        ) as is_included_in_delay_analysis_current

    from {{ ref('int_gainsight_success_plan_by_product') }}
),

gainsight_activity_timeline as (
    select distinct
        success_plan_id,
        gainsight_latest_activity_date,
        current_notes_plain_text,
        current_onboarding_delay_reason,
        current_onboarding_timeline_update_type
    from {{ ref('gainsight_activity_timeline') }}
),

--------------------

-- Contract specific CTEs

contracts_activity as (
    select
        contract_id,
        organization_id,
        client_legal_entity_id,
        case
            when
                contract_type_main = 'ic'
                and is_shielded = true
                then 'shield'
            when is_usp_embedded_contract = true
                then 'usp'
            else contract_type_main
        end as contract_type_main,
        contract_country as country,
        date_trunc(month, activated_at::date) as activated_month
    from {{ ref('int_contracts') }}
    where activated_at is not null
),

success_plan_enriched_by_contract as (
    select
        success_plan.*,
        count(distinct contracts.contract_id) as activated_contracts

    from
        success_plan as success_plan
        left join contracts_activity as contracts
            on
                success_plan.organization_id = contracts.organization_id
                and (
                    case
                        when coalesce(success_plan.actual_start_month, success_plan.start_month) = success_plan.closed_month
                            then contracts.activated_month between dateadd(month, -1, success_plan.closed_month) and success_plan.closed_month
                        else
                            contracts.activated_month between coalesce(success_plan.actual_start_month, success_plan.start_month) and coalesce(
                                success_plan.closed_month, date_trunc(month, current_date)
                            )
                    end
                )
                /*
                 * Adjust contract activation monthly to account for minor discrepancies between the start/end dates of the success plan (SP) and the contract.
                 *
                 * In some cases, employees may be onboarded without OBMs formally starting the SP, leading to SPs being opened and closed within a few days.
                 * In these cases, we consider contract activation in both the closing month and the prior month.
                 *
                 * Otherwise, contract activation should align with the interval between the start and completion of the SP,
                 * ideally using the actual start date - the date when the OBM completed the first task.
                 * However, this date is inconsistently available as it was introduced later.
                 */
                and (
                    (
                        success_plan.product = 'gp'
                        and success_plan.product = contracts.contract_type_main
                        -- As per Daniel Ko's feedback, location_gc (success_plan_location,location_code) is more accurate than country_gc (success_plan_country,country_code). However, I am not sure if this is necessarily the case for GP specifically - do we need to adjust anything here?
                        and (success_plan.entity_id = contracts.client_legal_entity_id or success_plan.country_code = contracts.country) -- match country if the entity_id is not available in the success plan
                    )
                    or
                    (
                        success_plan.product != 'gp'
                        and success_plan.product = contracts.contract_type_main
                    )
                )
    group by all
),
--------------------

-- Entity specific CTEs
dim_legal_entity as (
    select *
    from {{ ref('dim_legal_entity') }}
),

dim_gp_entities as (
    select *
    from {{ ref('dim_gp_entities') }}
),

spec_enriched_by_entity as (
    select
        spec.*,
        case
            when lower(spec.success_plan_type) in ('gp', 'embedded payroll', 'managed usp') then dge.first_regular_payroll_cycle_generated_at::date
            when lower(spec.success_plan_type) = 'peo' then dle.first_peo_regular_cycle_start_date::date
            else spec.closed_date
        end as actual_go_live_date_corrected,

        actual_go_live_date_corrected is not null as is_onboarding_completed,

        -- Compares Sales Expected Go-live to Actual Go-live
        -- For Payroll: Both should be in the same month 
        -- For Core: Actual should be max 35 days after Initial Expected
        case
            when
                lower(spec.success_plan_type) not in ('core', 'ic', 'eor', 'cor', 'peo', 'gp', 'embedded payroll', 'managed usp')
                then null
            when
                lower(spec.success_plan_type) in ('core', 'ic', 'eor', 'cor', 'peo')
                and spec.sales_expected_go_live_date is not null
                and actual_go_live_date_corrected is not null
                and actual_go_live_date_corrected <= spec.delay_cutoff_date_sales
                then true
            when
                lower(spec.success_plan_type) in ('gp', 'embedded payroll', 'managed usp')
                and spec.sales_expected_go_live_date is not null
                and actual_go_live_date_corrected is not null
                and dge.first_regular_payroll_cycle_completed_at is not null
                and actual_go_live_date_corrected <= spec.delay_cutoff_date_sales
                then true
            else false
        end as is_completed_on_time,

        -- Compares Current Expected Go-live to Actual Go-live
        -- For Payroll: Both should be in the same month 
        -- For Core: Actual should be max 35 days after Current Expected
        case
            when
                lower(spec.success_plan_type) not in ('core', 'ic', 'eor', 'cor', 'peo', 'gp', 'embedded payroll', 'managed usp')
                then null
            when
                lower(spec.success_plan_type) in ('core', 'ic', 'eor', 'cor', 'peo')
                and spec.current_expected_go_live_date is not null
                and actual_go_live_date_corrected is not null
                and actual_go_live_date_corrected <= spec.delay_cutoff_date_current
                then true
            when
                lower(spec.success_plan_type) in ('gp', 'embedded payroll', 'managed usp')
                and spec.current_expected_go_live_date is not null
                and actual_go_live_date_corrected is not null
                and dge.first_regular_payroll_cycle_completed_at is not null
                and actual_go_live_date_corrected <= spec.delay_cutoff_date_current
                then true
            else false
        end as is_commitment_delivery,

        case
            when
                lower(spec.success_plan_type) not in ('core', 'ic', 'eor', 'cor', 'peo', 'gp', 'embedded payroll', 'managed usp')
                then null
            when 
                lower(spec.success_plan_type) in ('core', 'ic', 'eor', 'cor', 'peo')
                and coalesce(actual_go_live_date_corrected, current_date) > spec.delay_cutoff_date_sales
                then true
            when 
                lower(spec.success_plan_type) in ('gp', 'embedded payroll', 'managed usp')
                and (
                    coalesce(actual_go_live_date_corrected, current_date) > spec.delay_cutoff_date_sales
                    or (
                        actual_go_live_date_corrected is not null
                        and dge.first_regular_payroll_cycle_completed_at is null
                        and current_date > spec.delay_cutoff_date_sales
                    )
                )
                then true
            else false
        end as is_onboarding_delayed_sales,
        case
            when
                lower(spec.success_plan_type) not in ('core', 'ic', 'eor', 'cor', 'peo', 'gp', 'embedded payroll', 'managed usp')
                then null
            when 
                lower(spec.success_plan_type) in ('core', 'ic', 'eor', 'cor', 'peo')
                and coalesce(actual_go_live_date_corrected, current_date) > spec.delay_cutoff_date_current
                then true
            when 
                lower(spec.success_plan_type) in ('gp', 'embedded payroll', 'managed usp')
                and (
                    coalesce(actual_go_live_date_corrected, current_date) > spec.delay_cutoff_date_current
                    or (
                        actual_go_live_date_corrected is not null
                        and dge.first_regular_payroll_cycle_completed_at is null
                        and current_date > spec.delay_cutoff_date_current
                    )
                )
                then true
            else false
        end as is_onboarding_delayed_current,

        case
            when
                lower(spec.success_plan_type) not in ('core', 'ic', 'eor', 'cor', 'peo', 'gp', 'embedded payroll', 'managed usp')
                then null
            when lower(spec.success_plan_type) in ('core', 'ic', 'eor', 'cor', 'peo')
                then datediff(day, spec.active_date, actual_go_live_date_corrected)
            when 
                lower(spec.success_plan_type) in ('gp', 'embedded payroll', 'managed usp')
                and dge.first_regular_payroll_cycle_completed_at is not null
                then datediff(day, spec.active_date, actual_go_live_date_corrected)
            else null
        end as days_onboarding_completion,

        case
            when
                lower(spec.success_plan_type) not in ('core', 'ic', 'eor', 'cor', 'peo', 'gp', 'embedded payroll', 'managed usp')
                or not is_onboarding_delayed_sales
                then null
            when lower(spec.success_plan_type) in ('core', 'ic', 'eor', 'cor')
                then datediff(day, spec.delay_cutoff_date_sales, coalesce(actual_go_live_date_corrected, current_date))
            when lower(spec.success_plan_type) in ('gp', 'embedded payroll', 'managed usp') then
                case
                    when dge.first_regular_payroll_cycle_completed_at is not null
                        then datediff(day, spec.delay_cutoff_date_sales, coalesce(actual_go_live_date_corrected, current_date))
                    when dge.first_regular_payroll_cycle_completed_at is null
                        then datediff(day, spec.delay_cutoff_date_sales, current_date)
                end
        end as days_onboarding_delay_sales,
        case
            when
                lower(spec.success_plan_type) not in ('core', 'ic', 'eor', 'cor', 'peo', 'gp', 'embedded payroll', 'managed usp')
                or not is_onboarding_delayed_current
                then null
            when lower(spec.success_plan_type) in ('core', 'ic', 'eor', 'cor')
                then datediff(day, spec.delay_cutoff_date_current, coalesce(actual_go_live_date_corrected, current_date))
            when lower(spec.success_plan_type) in ('gp', 'embedded payroll', 'managed usp') then
                case
                    when dge.first_regular_payroll_cycle_completed_at is not null
                        then datediff(day, spec.delay_cutoff_date_current, coalesce(actual_go_live_date_corrected, current_date))
                    when dge.first_regular_payroll_cycle_completed_at is null
                        then datediff(day, spec.delay_cutoff_date_current, current_date)
                end
        end as days_onboarding_delay_current,

    from
        success_plan_enriched_by_contract as spec
        left join dim_legal_entity as dle
            on
                spec.entity_id = dle.legal_entity_id
        left join dim_gp_entities as dge
            on
                spec.entity_id = dge.payroll_legal_entity_id
),

orgs_with_obm_preventable_delays as (
    select coalesce(ic.organization_id, ijdi.ea_redlining_organization_id, ijdi.opsf_org_id) as organization_id

    from
        {{ ref('int_jira_deel__issues') }} as ijdi
        left join {{ ref('int_contracts') }} as ic
            on ijdi.contract_oid = ic.contract_oid

    where
        lower(ijdi.customfield_16781_onboarding_is_delay_preventable_by_obm) = 'yes'
),

--------------------

final as (
    select
        --IDs
        specee.unique_key,
        specee.success_plan_id,
        specee.gs_creator_id,
        specee.sf_owner_id,
        specee.gs_owner_id,
        specee.pim_id,
        specee.gs_manager_id,
        specee.success_plan_type_id,
        specee.gs_company_id,
        specee.organization_id,
        specee.sf_account_id,
        specee.entity_id,
        specee.status_id,
        specee.sf_opportunity_id,

        -- Strings
        specee.success_plan_name,
        specee.success_plan_country,
        specee.country_code,
        specee.success_plan_location,
        specee.location_code,
        specee.success_plan_type,
        specee.success_plan_status,
        specee.current_status,
        specee.entity_name,
        specee.success_plan_url,
        specee.prmpim_email,
        specee.prm_1_email,
        specee.prm_2_email,
        specee.pim_1_email,
        specee.pim_2_email,
        specee.onboarding_journey,
        specee.obm_pulse,
        specee.owner_email,
        specee.owner_name,
        specee.manager_email,
        specee.manager_name,
        specee.pim_email,
        specee.pim_name,
        specee.pim_manager_email,
        specee.pim_manager_name,
        specee.product,
        specee.onboarding_project_name,
        specee.kickoff_status,
        specee.payroll_activation_status,
        specee.payroll_discovery_call_status,
        specee.onboarding_status,
        specee.document_submission_status,
        specee.deposit_payment_status,
        specee.pay_pro_setup,
        specee.review_benefits_requirements,
        specee.future_benefits_deduction_alignment,
        specee.benefits_deduction_setup_status,
        specee.ytdparallel_data_review_status,
        specee.state_and_local_registration_status,
        specee.deel_training_status,
        specee.pim_first_payroll_status,
        specee.onboarding_internal_handover_status,
        specee.employees_onboarding_status,
        gat.current_notes_plain_text,
        gat.current_onboarding_delay_reason,
        gat.current_onboarding_timeline_update_type,
        specee.monday_com_board,

        -- Numbers
        specee.sales_expected_total_quantity,
        specee.sales_expected_first_pay_cycle_quantity,
        specee.employees_onboarded,
        specee.sales_price_cpq,
        specee.activated_contracts,
        specee.initial_mrr_sales,
        specee.initial_mrr_obm,
        specee.activated_contracts * specee.sales_price_cpq as realized_mrr,
        specee.onboarding_complexity_score,
        specee.percent_complete,
        specee.days_onboarding_extended,
        specee.days_onboarding_closure,
        specee.days_onboarding_completion,
        specee.days_onboarding_delay_sales,
        specee.days_onboarding_delay_current,

        -- Booleans
        specee.is_created,
        specee.is_open,
        specee.is_due,
        specee.is_overdue,
        specee.is_cancelled,
        specee.is_closed,
        specee.is_high_potential_account,
        specee.is_onboarding_extended,
        specee.is_included_in_delay_analysis_sales,
        specee.is_included_in_delay_analysis_current,
        specee.is_onboarding_completed,
        specee.is_completed_on_time,
        iff(owopd.organization_id is not null, true, specee.is_completed_on_time) as is_completed_on_time_excluding_delays,
        specee.is_commitment_delivery,
        iff(owopd.organization_id is not null, true, specee.is_commitment_delivery) as is_commitment_delivery_excluding_delays,
        specee.is_onboarding_delayed_sales,
        specee.is_onboarding_delayed_current,

        -- Dates
        specee.start_date,
        specee.actual_start_date,
        specee.due_date,
        specee.created_date,
        specee.active_date,
        specee.cancelled_date,
        specee.closed_date,
        specee.current_expected_go_live_date,
        specee.target_first_payment_date,
        specee.expected_first_payroll_start_date,
        specee.sales_expected_go_live_date,
        specee.latest_commitment_month,
        specee.delay_cutoff_date_sales,
        specee.delay_cutoff_date_current,
        specee.actual_go_live_date_corrected,
        gat.gainsight_latest_activity_date,

        -- Timestamps
        specee.created_at,
        specee.updated_at

    from spec_enriched_by_entity as specee
        left join gainsight_activity_timeline as gat
            on specee.success_plan_id = gat.success_plan_id
        left join orgs_with_obm_preventable_delays as owopd
            on specee.organization_id = owopd.organization_id
)

select *
from final
