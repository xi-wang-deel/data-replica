-- cs_onboarding.sql

{{
  config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'customer_success',
    tags = ['bi_daily']
  )
}}

with

success_plan_enhanced as (
    select
        *,

        case
            when
                primary_product_code != 'gp'
                then null
            /* Express - DLP (was Express) + net-new entity contains "New" */
            when 
                opportunity_owner_segment = 'SMB'
                and obm_expected_first_pay_cycle_quantity < 20
                and deel_entity_type in ('New - EOR/IC Transfer', 'New - New Employees')
                and success_plan_location in ('Angola', 'Bahrain', 'Benin', 'Botswana', 'Brazil', 'Burkina Faso',
                'Burundi', 'Cameroon', 'Canada', 'Chad', 'Congo', 'Congo, Democratic Republic', 'Côte d''Ivoire', 'Egypt',
                'Equatorial Guinea', 'Eritrea', 'Eswatini', 'Ethiopia', 'Gabon', 'Gambia', 'Ghana', 'Guinea', 'Kenya',
                'Lesotho', 'Liberia', 'Madagascar', 'Malawi', 'Malaysia', 'Mali', 'Mauritania', 'Mauritius', 'Morocco',
                'Mozambique', 'Namibia', 'Niger', 'Nigeria', 'Oman', 'Qatar', 'Rwanda', 'Saudi Arabia', 'Senegal',
                'Sierra Leone', 'Singapore', 'South Africa', 'Tanzania', 'Togo', 'Tunisia', 'Uganda',
                'United Arab Emirates', 'United States', 'Zambia', 'Zimbabwe')
                then 'Express - DLP'
            /* Express - Standard (days_to_gl ≤ 35) */
            when
                opportunity_owner_segment in ('SMB', 'MM')
                and obm_expected_first_pay_cycle_quantity < 30
                and count_parallel_runs = 0
                and success_plan_location in ('Australia', 'Austria', 'Belgium', 'Canada', 'China', 'Colombia', 'France',
                'Germany', 'Hong Kong', 'India', 'Indonesia', 'Ireland', 'Italy', 'Japan', 'Kenya', 'Malaysia', 'Mexico',
                'Netherlands', 'New Zealand', 'Norway', 'Philippines', 'Poland', 'Singapore', 'South Africa',
                'South Korea', 'Spain', 'Sweden', 'Switzerland', 'Taiwan', 'Thailand', 'United Arab Emirates',
                'United Kingdom')
                and days_created_to_target_gld <= 35
                then 'Express - Standard'
            /* 360 - Standard (days_to_gl > 35) */
            when
                opportunity_owner_segment in ('SMB', 'MM')
                and obm_expected_first_pay_cycle_quantity < 30
                and count_parallel_runs = 0
                and success_plan_location in ('Australia', 'Austria', 'Belgium', 'Canada', 'China', 'Colombia', 'France',
                'Germany', 'Hong Kong', 'India', 'Indonesia', 'Ireland', 'Italy', 'Japan', 'Kenya', 'Malaysia', 'Mexico',
                'Netherlands', 'New Zealand', 'Norway', 'Philippines', 'Poland', 'Singapore', 'South Africa',
                'South Korea', 'Spain', 'Sweden', 'Switzerland', 'Taiwan', 'Thailand', 'United Arab Emirates',
                'United Kingdom')
                and days_created_to_target_gld > 35
                then '360 - Standard'
            /* Fallback */
            else '360 - High'
        end as gp_journey,

        iff(
            success_plan_type in ('Core', 'IC', 'EOR', 'COR', 'GP', 'Embedded Payroll', 'Managed USP', 'PEO'),
            dateadd(day, -1, dateadd(month, 1, date_trunc(month, of_expected_go_live_date))),
            null
        ) as delay_cutoff_date_sales,
        iff(
            success_plan_type in ('Core', 'IC', 'EOR', 'COR', 'GP', 'Embedded Payroll', 'Managed USP', 'PEO'),
            dateadd(day, -1, dateadd(month, 1, date_trunc(month, current_expected_go_live_date))),
            null
        ) as delay_cutoff_date_current,
        case
            when success_plan_type in ('Core', 'IC', 'EOR', 'COR', 'GP', 'Embedded Payroll', 'Managed USP', 'PEO')
                then dateadd(day, -1, dateadd(month, 1, date_trunc(month, target_go_live_date)))
            when success_plan_type in ('HRIS', 'Deel Engage', 'Deel ATS', 'WFP', 'Compensation')
                then dateadd(day, 14, target_go_live_date)
            else null
        end as delay_cutoff_date_target

    from {{ ref('int_gainsight_success_plan_by_product') }}
),

gainsight_activity_timeline as (
    select
        success_plan_id,
        activity_date as latest_onboarding_timeline_update_date,
        notes_plain_text as current_notes_plain_text,
        onboarding_delay_reason as current_onboarding_delay_reason,
        onboarding_timeline_update_type as current_onboarding_timeline_update_type

    from {{ ref('int_gainsight_activity_timeline') }}
    
    where type_name = 'Onboarding Timeline Update'

    qualify row_number() over (partition by success_plan_id order by activity_date desc) = 1
),

sp_attribution_window as (
    select
        *,
        case
            when success_plan_type in ('GP', 'Embedded Payroll', 'Managed USP', 'PEO') 
                then payroll_kickoff_date
            when success_plan_type in ('HRIS', 'Deel Engage', 'Deel ATS', 'WFP', 'Compensation')
                then closed_date
            else null
        end as actual_go_live_date,

        -- Since there is no direct way to connect success plans with contracts, we must use a date based approach

        -- For payroll success plans:
        -- * The attribution window doesn't have a beginning
        -- * The attribution window ends 4 months after the 1st day of the month of the Actual Go-Live Date 
        -- (default to Current Expected Go-Live Date / OF Expected Go-Live Date) or Closed Date - whichever is greater
        dateadd(
            month,
            4,
            date_trunc(
                month,
                greatest(
                    coalesce(
                        actual_go_live_date,
                        current_expected_go_live_date,
                        of_expected_go_live_date
                    ),
                    coalesce(
                        closed_date,
                        '1900-01-01'
                    )
                )
            )
        ) as attribution_window_end_payroll,

        -- For other success plans:
        -- * The attribution window begins on the 1st day of the month of the Created Date
        -- * The attribution window ends 4 months after the 1st day of the month of the Closed Date
        date_trunc(
            month,
            created_date
        ) as attribution_window_beginning_other,
        dateadd(
            month,
            4,
            date_trunc(
                month,
                closed_date
            )
        ) as attribution_window_end_other

    from success_plan_enhanced
),

fact_revenues as (
    select
        frb.contract_id,
        min(ici.issued_at)::date as first_saas_revenue_invoice_issued_date,
        date_trunc('month', min(ici.issued_at))::date as first_contract_cycle_date

    from
        {{ ref('fact_revenues_base') }} as frb
        left join {{ ref('int_child_invoices') }} as ici
            on frb.invoice_id = ici.invoice_id
    where
        frb.contract_id is not null
        and frb.new_revenue_type = 'SaaS Subscription'

    group by all
),

contracts_activity as (
    select
        ic.contract_id,
        ic.organization_id,
        ic.client_legal_entity_id,
        case
            when
                ic.contract_type_main = 'ic'
                and ic.is_shielded = true
                then 'shield'
            when ic.is_usp_embedded_contract = true
                then 'usp'
            else ic.contract_type_main
        end as contract_type_main_adjusted,
        ic.contract_country as country,
        ic.created_at::date as created_date,
        date_trunc(month, ic.created_at::date) as created_month,
        ic.activated_at::date as activated_date,
        date_trunc(month, ic.activated_at::date) as activated_month,
        ic.start_date::date as start_date,
        date_trunc(month, ic.start_date::date) as start_month,
        ic.first_revenue_date::date as first_revenue_date,
        date_trunc(month, ic.first_revenue_date::date) as first_revenue_month,
        fr.first_saas_revenue_invoice_issued_date,
        date_trunc(month, fr.first_saas_revenue_invoice_issued_date) as first_saas_revenue_invoice_issued_month,
        fr.first_contract_cycle_date,
        date_trunc(month, fr.first_contract_cycle_date) as first_contract_cycle_month,

        -- In order to attribute contracts to any given success plan, they must fall within the latter's
        -- attribution window.
        -- However, depending on the product, the contract dates to be taken into account will vary
        -- (reason being that different contracts for different products "start" / are activated in different ways)

        -- For payroll contracts, the most relevant date is the First Contract Cycle Date
        -- (fallback to First Revenue Date / Activated Date / Created Date)
        coalesce(
            fr.first_contract_cycle_date,
            ic.first_revenue_date::date,
            ic.activated_at::date,
            ic.created_at::date
        ) as contract_attribution_date_payroll,
        date_trunc(month, contract_attribution_date_payroll) as contract_attribution_month_payroll,

        -- For other contracts, the most relevant date is the Start Date
        -- (fallback to First Contract Cycle Date / First Revenue Date)
        coalesce(
            ic.start_date::date,
            fr.first_contract_cycle_date,
            ic.first_revenue_date::date
        ) as contract_attribution_date_other,
        date_trunc(month, contract_attribution_date_other) as contract_attribution_month_other

    from
        {{ ref('int_contracts') }} as ic
        left join fact_revenues as fr
            on ic.contract_id = fr.contract_id

    where ic.activated_at is not null
),

-- For payroll success plans:
-- * The contract attribution window depends on Actual Go-Live Date
-- * Actual Go-Live Date does NOT depend on contract attribution
-- Therefore, we can immediately calculate Activated Contracts / Activated Contracts Project Duration / Activated Contracts First Cycle
spaw_enriched_by_contract_payroll as (
    select
        spaw.* exclude (actual_go_live_date),
        spaw.actual_go_live_date,
        count(distinct contracts.contract_id) as activated_contracts,
        count(distinct case
            when
                contracts.contract_attribution_month_payroll <= date_trunc(
                    month,
                    greatest(
                        spaw.actual_go_live_date,
                        coalesce(
                            spaw.closed_date,
                            '1900-01-01'
                        )
                    )
                )
                then contracts.contract_id
        end) as activated_contracts_project_duration,
        count(distinct case
            when
                contracts.contract_attribution_month_payroll <= date_trunc(
                    month,
                    spaw.actual_go_live_date
                )
                then contracts.contract_id
        end) as activated_contracts_first_cycle

    from
        sp_attribution_window as spaw
        left join contracts_activity as contracts on
            spaw.organization_id = contracts.organization_id
            and spaw.primary_product_code = contracts.contract_type_main_adjusted
            and (
                spaw.entity_id = contracts.client_legal_entity_id
                or spaw.country_code = contracts.country
            )
            and spaw.attribution_window_end_payroll >= contracts.contract_attribution_date_payroll

    where success_plan_type in ('GP', 'Embedded Payroll', 'Managed USP', 'PEO')

    group by all
),

-- For other success plans:
-- * The contract attribution window does NOT depend on Actual Go-Live Date
-- * The sub-windows for Activated Contracts Project Duration / Activated Contracts First Cycle depend on Actual Go-Live Date
-- * Actual Go-Live Date also depends on contract attribution
-- Therefore, we must start by calculating Actual Go-Live Date 
-- by looking at the minimum Contract Attribution Date within the attribution window...
spaw_enriched_by_contract_core_stg1 as (
    select
        spaw.* exclude (actual_go_live_date),
        min(contracts.contract_attribution_date_other) as actual_go_live_date,
        count(distinct contracts.contract_id) as activated_contracts

    from
        sp_attribution_window as spaw
        left join contracts_activity as contracts
            on
                spaw.organization_id = contracts.organization_id
                and spaw.primary_product_code = contracts.contract_type_main_adjusted
                and spaw.attribution_window_beginning_other <= contracts.contract_attribution_date_other
                and spaw.attribution_window_end_other >= contracts.contract_attribution_date_other

    where spaw.success_plan_type in ('Core', 'IC', 'EOR', 'COR')

    group by all
),

-- ... and only then can we calculate Activated Contracts Project Duration / Activated Contracts First Cycle
spaw_enriched_by_contract_core_stg2 as (
    select
        spaweco1.*,
        count(distinct case
            when
                contracts.contract_attribution_month_other between date_trunc(
                    month,
                    least(
                        spaweco1.actual_go_live_date,
                        spaweco1.closed_date
                    )
                ) and date_trunc(
                    month,
                    greatest(
                        spaweco1.actual_go_live_date,
                        spaweco1.closed_date
                    )
                )
                then contracts.contract_id
        end) as activated_contracts_project_duration,
        count(distinct case
            when
                contracts.contract_attribution_month_other = date_trunc(
                    month,
                    spaweco1.actual_go_live_date
                )
                then contracts.contract_id
        end) as activated_contracts_first_cycle

    from
        spaw_enriched_by_contract_core_stg1 as spaweco1
        left join contracts_activity as contracts
            on
                spaweco1.organization_id = contracts.organization_id
                and spaweco1.primary_product_code = contracts.contract_type_main_adjusted
                and spaweco1.attribution_window_beginning_other <= contracts.contract_attribution_date_other
                and spaweco1.attribution_window_end_other >= contracts.contract_attribution_date_other

    group by all
),

spaw_enriched_by_contract_other as (
    select
        * exclude (actual_go_live_date),
        actual_go_live_date,
        null as activated_contracts,
        null as activated_contracts_project_duration,
        null as activated_contracts_first_cycle
    
    from sp_attribution_window

    where success_plan_type not in ('GP', 'Embedded Payroll', 'Managed USP', 'PEO', 'Core', 'IC', 'EOR', 'COR')
),

sp_enriched_by_contract as (
    select * from spaw_enriched_by_contract_payroll

    union all

    select * from spaw_enriched_by_contract_core_stg2

    union all

    select * from spaw_enriched_by_contract_other
),

sp_timeliness as (
    select
        * exclude (attribution_window_end_payroll, attribution_window_beginning_other, attribution_window_end_other),
        actual_go_live_date is not null as is_onboarding_completed,

        coalesce(
            delay_cutoff_date_target is not null
            and (
                current_date > delay_cutoff_date_target
                or (
                    actual_go_live_date is not null
                    and actual_go_live_date <= delay_cutoff_date_target
                )
            ),
            false
        ) as is_included_in_delay_analysis,

        -- Compares Target Expected Go-live to Actual Go-live
        case
            when 
                not is_included_in_delay_analysis
                then null
            when 
                is_included_in_delay_analysis
                and actual_go_live_date is not null
                and actual_go_live_date <= delay_cutoff_date_target
                then true
            else false
        end as is_completed_on_time,
        -- Compares Current Expected Go-live to Actual Go-live
        case
            when
                success_plan_type not in ('Core', 'IC', 'EOR', 'COR', 'PEO', 'GP', 'Embedded Payroll', 'Managed USP')
                then null
            when
                success_plan_type in ('Core', 'IC', 'EOR', 'COR', 'PEO', 'GP', 'Embedded Payroll', 'Managed USP')
                and current_expected_go_live_date is not null
                and actual_go_live_date is not null
                and actual_go_live_date <= delay_cutoff_date_current
                then true
        end as is_commitment_delivery,

        case
            when 
                not is_included_in_delay_analysis
                then null
            when
                is_included_in_delay_analysis
                and coalesce(actual_go_live_date, current_date) > delay_cutoff_date_target
                then true
            else false
        end as is_onboarding_delayed,

        case
            when
                not is_included_in_delay_analysis
                then null
            when 
                is_included_in_delay_analysis
                then datediff(day, active_date, actual_go_live_date)
        end as days_onboarding_go_live,

        case
            when
                not is_included_in_delay_analysis
                or not is_onboarding_delayed
                then 0
            when 
                is_included_in_delay_analysis
                then datediff(day, delay_cutoff_date_target, coalesce(actual_go_live_date, current_date))
        end as days_onboarding_delay,

        case
            when
                not is_included_in_delay_analysis
                or current_expected_go_live_date is null
                or current_expected_go_live_date <= delay_cutoff_date_target
                then 0
            when
                is_included_in_delay_analysis
                then datediff(day, delay_cutoff_date_target, current_expected_go_live_date)
        end as days_onboarding_delay_forecast,

        case
            when
                not is_included_in_delay_analysis
                or not is_onboarding_delayed
                then 0
            when 
                is_included_in_delay_analysis
                then datediff(day, target_go_live_date, coalesce(actual_go_live_date, current_date))
        end as days_onboarding_delay_full

    from sp_enriched_by_contract
),

orgs_with_obm_preventable_delays as (
    select coalesce(ic.organization_id, ijdi.ea_redlining_organization_id, ijdi.opsf_org_id) as organization_id

    from
        {{ ref('int_jira_deel__issues') }} as ijdi
        left join {{ ref('int_contracts') }} as ic
            on ijdi.contract_oid = ic.contract_oid

    where lower(ijdi.customfield_16781_onboarding_is_delay_preventable_by_obm) = 'yes'
),
--------------------

final as (
    select
        --IDs
        spt.unique_key,
        spt.success_plan_id,
        spt.sf_owner_id,
        spt.organization_id,
        spt.sf_account_id,
        spt.entity_id,
        spt.sf_opportunity_id,
        spt.sf_opportunity_line_item_id,
        spt.onboarding_project_id,

        -- Strings
        spt.success_plan_name,
        spt.success_plan_country,
        spt.country_code,
        spt.success_plan_location,
        spt.location_code,
        spt.success_plan_type,
        spt.success_plan_status,
        spt.entity_name,
        spt.success_plan_url,
        spt.prmpim_email,
        spt.prm_1_email,
        spt.prm_2_email,
        spt.pim_1_email,
        spt.pim_2_email,
        spt.onboarding_journey,
        spt.obm_pulse,
        spt.owner_email,
        spt.owner_name,
        spt.manager_email,
        spt.manager_name,
        spt.pim_email,
        spt.pim_name,
        spt.pim_manager_email,
        spt.pim_manager_name,
        spt.pim_implementation_type,
        spt.primary_product_code,
        spt.onboarding_project_name,
        spt.kickoff_status,
        spt.payroll_activation_status,
        spt.payroll_discovery_call_status,
        spt.onboarding_status,
        spt.document_submission_status,
        spt.deposit_payment_status,
        spt.pay_pro_setup,
        spt.review_benefits_requirements,
        spt.future_benefits_deduction_alignment,
        spt.benefits_deduction_setup_status,
        spt.ytdparallel_data_review_status,
        spt.state_and_local_registration_status,
        spt.deel_training_status,
        spt.pim_first_payroll_status,
        spt.onboarding_internal_handover_status,
        spt.employees_onboarding_status,
        spt.monday_com_board,
        spt.deel_entity_type,
        spt.opportunity_owner_segment,
        spt.gp_journey,
        gat.current_notes_plain_text,
        gat.current_onboarding_delay_reason,
        gat.current_onboarding_timeline_update_type,

        -- Numbers
        spt.initial_mrr_sales,
        spt.obm_expected_first_pay_cycle_mrr,
        spt.onboarding_complexity_score,
        spt.hours_system_sync,
        spt.days_obm_assigned_to_in_progress,
        spt.target_gld_delta,
        spt.days_onboarding_closure,
        spt.days_created_to_target_gld,
        spt.days_active_to_target_gld,
        spt.complexity_index,
        spt.count_parallel_runs,
        spt.sales_expected_first_pay_cycle_quantity,
        spt.sales_expected_total_quantity,
        spt.obm_expected_first_pay_cycle_quantity,
        spt.price,
        spt.days_obm_assigned_to_first_status_movement,
        spt.activated_contracts,
        spt.activated_contracts_project_duration,
        spt.activated_contracts_first_cycle,
        spt.days_onboarding_go_live,
        spt.days_onboarding_delay,
        spt.days_onboarding_delay_forecast,
        spt.days_onboarding_delay_full,
        spt.activated_contracts * spt.price as realized_mrr,
        spt.activated_contracts_project_duration * spt.price as realized_mrr_project_duration,
        spt.activated_contracts_first_cycle * spt.price as realized_mrr_first_cycle,

        -- Booleans
        spt.is_created,
        spt.is_open,
        spt.is_cancelled,
        spt.is_closed,
        spt.is_high_potential_account,
        spt.has_target_gld_delta,
        spt.is_rapid_implementation,
        spt.is_onboarding_completed,
        spt.is_included_in_delay_analysis,
        spt.is_completed_on_time,
        iff(owopd.organization_id is not null, true, spt.is_completed_on_time) as is_completed_on_time_excluding_delays,
        spt.is_commitment_delivery,
        iff(owopd.organization_id is not null, true, spt.is_commitment_delivery) as is_commitment_delivery_excluding_delays,
        spt.is_onboarding_delayed,
        coalesce(lower(gat.current_onboarding_delay_reason) like '%client%', false) as is_client_delay,

        -- Dates
        spt.actual_start_date,
        spt.created_date,
        spt.active_date,
        spt.cancelled_date,
        spt.closed_date,
        spt.target_first_payment_date,
        spt.of_expected_go_live_date,
        spt.current_expected_go_live_date,
        spt.target_go_live_date,
        spt.latest_commitment_month,
        spt.first_status_movement_date,
        spt.delay_cutoff_date_sales,
        spt.delay_cutoff_date_current,
        spt.delay_cutoff_date_target,
        spt.actual_go_live_date,
        gat.latest_onboarding_timeline_update_date,

        -- Timestamps
        spt.created_at,
        spt.updated_at,
        spt.onboarding_assignment_timestamp

    from sp_timeliness as spt
        left join gainsight_activity_timeline as gat
            on spt.success_plan_id = gat.success_plan_id
        left join orgs_with_obm_preventable_delays as owopd
            on spt.organization_id = owopd.organization_id
)

select *
from final