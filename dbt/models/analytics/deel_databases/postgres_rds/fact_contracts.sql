-- fact_contracts

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'postgres_rds',
    tags = ['hourly', 'postgres_rds_dimensions', 'transform']
) }}

with contracts_with_last_info as (
    select
        *,
        iff(row_number() over (partition by contractor_profile_id order by created_at desc) = 1, true, false) as is_latest_contract_for_contractor
    from {{ ref('stg_deel_public__contract') }}
    where
        {{ filter_out_test_profile_id('contractor_profile_id') }} -- TODO: this should be only in one place before/after snapshot
        and {{ filter_out_test_profile_id('client_profile_id') }} -- TODO: this should be only in one place before/after snapshot
        and {{ filter_out_test_contract_id('contract_id') }} -- TODO: this should be only in one place before/after snapshot
),

update_of_contractor_signed_date as (
    select
        contract_id,
        min(updated_at) as contractor_signed_at_updated_date
    from {{ ref('contract_snapshot') }}
    where contractor_signed_at is not null
    group by 1
),

salary_missing_country as (
    select distinct
        job_title,
        seniority_level
    from {{ ref('fact_salary_insights') }}
),

salary_missing_seniority as (
    select distinct
        job_title,
        country
    from {{ ref('fact_salary_insights') }}
),

salary_missing_jobtitle as (
    select distinct
        seniority_level,
        country
    from {{ ref('fact_salary_insights') }}
),

conversion as (
    select
        conversion_date,
        from_currency,
        to_currency,
        fx_rate
    from {{ ref('int_forex') }}
),

inv_first_last as (
    select
        contract_id,
        min(paid_at) as first_payment_at,
        max(paid_at) as last_payment_at
    from {{ ref('base_invoices') }}
    where
        is_paid = true
    group by 1
),

payment_cycle_status as (
    select
        contract_id,
        due_at as next_payment_due_at,
        status as payment_cycle_status
    from {{ ref('stg_deel_public__payment_cycle') }}
    qualify row_number() over (partition by contract_id order by created_at desc, start_at desc) = 1
),

last_status_change as (
    select
        contract_id,
        max(status_updated_at) as last_status_updated_at
    from {{ ref('fact_contract_statuses_history') }}
    group by 1
),

-- Note: There is no need to have an aditional CTE if there are no aggregations
start_date_buffer as (
    select
        country_code,
        start_date_buffer
    from {{ ref('dim_eor_country_data') }}
    where start_date_buffer is not null
    qualify row_number() over (partition by country_code order by start_date_buffer desc) = 1
),

tags as (
    select
        entity_tags.contract_id,
        array_agg(public_tags.name) as current_tags
    from {{ ref('stg_deel_public__entity_tags') }} as entity_tags
        left join {{ ref('stg_deel_public__tags') }} as public_tags on entity_tags.tag_id = public_tags.id
    where entity_tags.contract_id is not null
    group by 1
),

contract_first_version as (
    select
        contract_id,
        effective_date as start_date_on_creation,
        completion_date as end_date_on_creation
    from {{ ref('contract_snapshot') }}
    qualify row_number() over (partition by contract_id order by dbt_valid_from asc) = 1
),

payg_work_submitted as (
    select distinct contract_id
    from
        {{ ref('fact_hourly_report') }}
    where
        date_trunc(month, reported_at) >= date_trunc(month, current_date)
        and status not in ('new', 'not_payable', 'declined')
        and type not in ('deduction', 'time_off')
),

-- this is the timestamp of the last invitation sent by the creator of the contract (i.e. client or contractor)
-- to the other signing party (i.e. client or contractor)
invitation_sent_at as (
    select
        contract_id,

        -- taking the last invitation in case of multiple invitations sent
        max(case
            when invited_contractor_email is not null
                then created_at
        end) as contractor_invited_at,
        max(case
            when invited_client_email is not null
                then created_at
        end) as client_invited_at

    from {{ ref('int_contract_action_events') }}

    -- INVITE_CONTRACT can refer both to the invitation sent to the contractor or the invitation sent to the client
    where event_action = 'INVITE_CONTRACTOR'
    group by 1
),

premium_contracts as (
    -- removing duplicates (there should not be any with the below filters in place,
    -- but adding anyway to ensure the DAG will not fail (fact_contracts has a test on unique contract_id))
    select distinct contract_id

    -- taking from Guarantees rather than guarantees_snapshot rather than deel_premium
    -- because otherwise it creates a circular logic and it does not compile
    from {{ ref('stg_deel_public__guarantees') }}

    -- filters indicating Premium contracts
    where eligible = 'TRUE' and assessment = 'APPROVED' and plan is not null
),

ic_paid_work_last_complete_month as (
    select
        fact_hourly_report.contract_id,
        sum(fact_hourly_report.total_usd) as ic_paid_work_last_complete_month

    from {{ ref('fact_hourly_report') }} as fact_hourly_report
        left join contracts_with_last_info as contracts_with_last_info
            on fact_hourly_report.contract_id = contracts_with_last_info.contract_id

    where
        1 = 1
        -- filtering for IC contracts only
        and contracts_with_last_info.contract_type in ('ongoing_time_based', 'pay_as_you_go_time_based', 'payg_tasks', 'payg_milestones')
        -- filtering for work submissions for fixed, payg fixed, payg task and milestone contracts
        and fact_hourly_report.type in ('work', 'task', 'milestone')
        -- filtering for work submitted in the last completed month
        and fact_hourly_report.created_at between add_months(date_trunc('month', current_date()), -1) and date_trunc('month', current_date())
        -- that has been paid
        and fact_hourly_report.status = 'paid'
    group by
        1
),

w9_required_contracts as (
    select
        contract_id,
        true as is_w9_tax_form_required,
        has_w9_tax_form_uploaded
    from {{ ref('int_w9_required_profiles') }}
),

has_benefit_flag as (
    select distinct
        contract.contract_id,
        coalesce(eor_healthcare.contract_id is not null, false) as has_benefits
    from
        {{ ref('stg_deel_public__contract') }} as contract
        left join {{ ref('base_eor_healthcare_events') }} as eor_healthcare
            on contract.contract_id = eor_healthcare.contract_id
),

was_mass_upload_contract_flag as (
    select distinct
        contract.contract_id,
        coalesce(import_jobs.contract_id is not null, false) as was_in_mass_upload
    from
        {{ ref('stg_deel_public__contract') }} as contract
        left join {{ ref('stg_deel_public__spreadsheet_import_jobs') }} as import_jobs
            on contract.contract_id = import_jobs.contract_id
),

has_background_check as (
    select distinct
        contract.contract_oid,
        coalesce(background_checks.contract_oid is not null, false) as has_background_check
    from
        {{ ref('stg_deel_public__contract') }} as contract
        left join {{ ref('stg_deel_public__background_checks') }} as background_checks
            on contract.contract_oid = background_checks.contract_oid
),

gp_contract_start_date as (
    select
        employments.contract_oid,
        employment_terms.start_date as gp_start_date,
        employment_terms.rate
    from
        {{ ref('stg_deel_employment__employments') }} as employments
        left join {{ ref('stg_deel_employment__employment_terms') }} as employment_terms
            on employments.employment_id = employment_terms.employment_id
    where
        employments.gp_contract_id is not null
        and employment_terms.status = 'ACTIVE'
    qualify row_number() over (partition by employments.contract_oid order by employment_terms.created_at desc) = 1
),

eligible_for_advance as (
    select distinct
        contractor_id,
        validity_start_at::date as validity_start_date,
        validity_end_at::date as validity_end_date
    from {{ ref('fact_advance_eligibility_intervals') }}
    where validity_end_at is null
),

salesforce_owner as (
    select
        account_owner_id,
        try_to_numeric(organization_id) as organization_id
    from {{ ref('stg_salesforce_deel__accounts') }}
    qualify row_number() over (partition by try_to_numeric(organization_id) order by account_created_at desc) = 1
),

employee_organization as (
    select
        cs_employee.contract_id,
        base_team.team_id,
        base_team.organization_id
    from contracts_with_last_info as cs_employee
        left join {{ ref('base_eor_contracts') }} as base_eor
            on cs_employee.contract_id = base_eor.employee_contract_id
        left join contracts_with_last_info as contracts_eor
            on base_eor.contract_id = contracts_eor.contract_id
        left join {{ ref('base_team') }} as base_team
            on contracts_eor.team_id = base_team.team_id
    where cs_employee.contract_type = 'employee'
),

final as (
    select
        contracts.contract_id,
        contracts.client_profile_id,
        contracts.contractor_profile_id,
        contracts.hris_profile_id,
        contracts.client_legal_entity_id,
        contracts.creator_profile_id,
        coalesce(contracts.team_id, employee_org.team_id) as team_id,
        contracts.eor_team_id,
        coalesce(base_team.organization_id, employee_org.organization_id) as organization_id,
        sf_owner.account_owner_id as owner_id,

        contracts.template_id,
        contracts.job_title_id,
        contracts.seniority_id,

        contracts.contract_oid,
        'https://admin.deel.network/contracts/' || contracts.contract_oid as admin_dash_link,
        contracts.name,
        contracts.state,
        contracts.job_title_name,
        seniority.seniority_level as seniority_level,
        seniority.seniority_name as seniority_name,
        contracts.contract_type,
        contracts.contract_type_group,
        contracts.contract_type_main,

        contracts.is_latest_contract_for_contractor,
        contracts.completed_at,
        contracts.completion_date,

        base_eors.eor_expected_pay_date,
        contracts.effective_date,
        contracts.initial_effective_date,
        contracts.client_signed_at,
        contracts.contractor_signed_at,
        contracts.first_sign,
        gp_contracts.gp_start_date,
        contracts.status,
        shield_contracts.contract_id is not null as is_shielded,
        shield_aggreements.msa_contract_id as shield_msa_contract_id,
        premium_contracts.contract_id is not null as is_premium,

        contracts.currency,
        contracts.country,
        contracts.timezone,

        contracts.termination_notice_days,

        contracts.withholding_tax_percentage,
        contracts.invited_client_email,
        invitation.client_invited_at,
        contracts.note,
        contracts.who_reports,
        contracts.approves,

        contracts.invited_contractor_email,
        invitation.contractor_invited_at,
        -- For EOR type take this info from employee contract
        coalesce(cs_employee.invited_contractor_email, contracts.invited_contractor_email) as invited_employee_or_contractor_email,
        coalesce(cs_employee.name, contracts.name) as employee_or_contractor_name, -- For EOR type take this info from employee contract
        case
            when contracts.invited_contractor_email is not null then 1
            else 0
        end as is_contractor_invited,
        contracts.may_have_equity,
        contracts.description,
        contracts.special_clause,
        contracts.client_signature,
        contracts.pdf,
        contracts.attachment,
        contracts.additional_information_reviewed_at,
        contracts.signed_completion_date,
        contracts.contractor_signature,
        contracts.is_main_income,
        contracts.country_specific_check_items_done,
        base_eors.has_work_visa,
        base_eors.has_mobility_management_fee_subscription,
        contracts.national_register_number,
        contracts.created_at,
        contracts.updated_at,
        inv_first_last.first_payment_at,
        inv_first_last.last_payment_at,
        case
            when inv_first_last.contract_id is null then 'no_payment'
            when date_trunc('month', inv_first_last.first_payment_at) = date_trunc('month', current_date) then 'new'
            else 'renewal'
        end as new_or_renewal_payment,
        contracts.termination_notice_days_group,
        contracts.time_to_countersign,
        contracts.days_to_start,
        contracts.days_to_start_bucket,
        payment_cycle.next_payment_due_at,
        payment_cycle.payment_cycle_status,
        case
            when datediff('day', contracts.created_at, current_date()) > 30 then ' 30 days +'
            else to_char(contracts.created_at, 'yyyy-mm-dd')
        end as created_date_category,
        uocsd.contractor_signed_at_updated_date,

        -- Salary Insights
        case
            when date(contracts.created_at) < '2021-11-29' then null  -- not in product before this date
            else iff(salary_insights.job_title is not null, true, false)
        end as is_salary_insight_match,
        salary_insights.confidence,
        iff(salary_missing_country.job_title is not null, true, false) as is_only_missing_country,
        iff(salary_missing_seniority.job_title is not null, true, false) as is_only_missing_seniority,
        iff(salary_missing_jobtitle.seniority_level is not null, true, false) as is_only_missing_jobtitle,
        case
            when work_statments.scale = 'hourly' then 240
            when work_statments.scale = 'daily' then 30
            when work_statments.scale = 'weekly' then 4
            when work_statments.scale = 'biweekly' then 2
            when work_statments.scale = 'semimonthly' then 2
            when work_statments.scale = 'monthly' then 1
        end as month_scaling,
        work_statments.cycle_scale as payment_cycle_scale,
        case
            when (work_statments.rate / frxcs.fx_rate) * month_scaling * 12 < ((salary_insights.d1 / frxsn.fx_rate) / frxsn.fx_rate) then 0
            when
                (work_statments.rate / frxcs.fx_rate) * month_scaling * 12
                <= (salary_insights.d1 / frxsn.fx_rate) + (((salary_insights.d9 / frxsn.fx_rate) - (salary_insights.d1 / frxsn.fx_rate)) / 10)
                then 1
            when
                (work_statments.rate / frxcs.fx_rate) * month_scaling * 12
                <= (salary_insights.d1 / frxsn.fx_rate) + (2 * ((salary_insights.d9 / frxsn.fx_rate) - (salary_insights.d1 / frxsn.fx_rate)) / 10)
                then 2
            when
                (work_statments.rate / frxcs.fx_rate) * month_scaling * 12
                <= (salary_insights.d1 / frxsn.fx_rate) + (4 * ((salary_insights.d9 / frxsn.fx_rate) - (salary_insights.d1 / frxsn.fx_rate)) / 10)
                then 4
            when
                (work_statments.rate / frxcs.fx_rate) * month_scaling * 12
                <= (salary_insights.d1 / frxsn.fx_rate) + (5 * ((salary_insights.d9 / frxsn.fx_rate) - (salary_insights.d1 / frxsn.fx_rate)) / 10)
                then 5
            when
                (work_statments.rate / frxcs.fx_rate) * month_scaling * 12
                <= (salary_insights.d1 / frxsn.fx_rate) + (6 * ((salary_insights.d9 / frxsn.fx_rate) - (salary_insights.d1 / frxsn.fx_rate)) / 10)
                then 6
            when
                (work_statments.rate / frxcs.fx_rate) * month_scaling * 12
                <= (salary_insights.d1 / frxsn.fx_rate) + (7 * ((salary_insights.d9 / frxsn.fx_rate) - (salary_insights.d1 / frxsn.fx_rate)) / 10)
                then 7
            when
                (work_statments.rate / frxcs.fx_rate) * month_scaling * 12
                <= (salary_insights.d1 / frxsn.fx_rate) + (8 * ((salary_insights.d9 / frxsn.fx_rate) - (salary_insights.d1 / frxsn.fx_rate)) / 10)
                then 8
            when
                (work_statments.rate / frxcs.fx_rate) * month_scaling * 12
                <= (salary_insights.d1 / frxsn.fx_rate) + (9 * ((salary_insights.d9 / frxsn.fx_rate) - (salary_insights.d1 / frxsn.fx_rate)) / 10)
                then 9
            when (work_statments.rate / frxcs.fx_rate) * month_scaling * 12 <= (salary_insights.d9 / frxsn.fx_rate) then 10
            when (work_statments.rate / frxcs.fx_rate) * month_scaling * 12 > (salary_insights.d9 / frxsn.fx_rate) then 11
        end as salary_histogram_bucket,
        gp_contracts.rate,
        -- Other Columns
        last_stat_change.last_status_updated_at,
        start_date_buffer.start_date_buffer as eor_start_date_buffer,
        ws_pending.contract_id is not null as has_pending_ws,
        tags_cte.current_tags,
        iff(contract_first_version.start_date_on_creation is not null, true, false) as has_start_date_on_creation,
        iff(contract_first_version.end_date_on_creation is not null, true, false) as has_end_date_on_creation,
        iff(contracts.contract_type_group in ('payg'), payg_work_submitted.contract_id is not null, null) as has_work_submitted_payg,
        coalesce(ic_paid_work.ic_paid_work_last_complete_month, 0) as ic_paid_work_last_complete_month,
        coalesce(required_contracts.is_w9_tax_form_required, false) as is_w9_tax_form_required,
        coalesce(required_contracts.has_w9_tax_form_uploaded, false) as has_w9_tax_form_uploaded,
        coalesce(has_benefit_flag.has_benefits, false) as has_benefits,
        coalesce(was_mass_upload.was_in_mass_upload, false) as was_in_mass_upload,
        coalesce(has_background_check.has_background_check, false) as has_background_check,
        --     case
        --         when contracts.created_at < '2023-10-01'
        --             and base_orgs.legal_entity_country_code not in ('US', 'CA')
        --             and contracts.contract_type not in ('eor', 'payg_milestones', 'milestones', 'ongoing_time_based',
        --                     'payg_tasks', 'pay_as_you_go_time_based', 'time_based')
        --             and contracts.country not in macro(list_bgc_eligible_countries())
        --             then false
        --         else true
        --     end as is_background_check_eligible_at_creation
        contracts.custom_template_id,
        -- Activity info for contracts
        activation_dates.activated_at,
        activation_dates.deactivated_at,
        activation_dates.is_active_now, -- this includes internal eors as well
        -- I9 statuses
        i9_sections_2.status as i9_sections_2_status,
        i9_sections_1.status as i9_sections_1_status,
        eligible_for_advance.contractor_id is not null as is_eligible_for_advance

    from
        contracts_with_last_info as contracts
        left join {{ ref('base_team') }} as base_team
            on contracts.team_id = base_team.team_id
        left join {{ ref('base_eor_contracts') }} as base_eors
            on contracts.contract_id = base_eors.contract_id
        left join contracts_with_last_info as cs_employee
            on base_eors.employee_contract_id = cs_employee.contract_id
        left join inv_first_last as inv_first_last
            on contracts.contract_id = inv_first_last.contract_id
        left join payment_cycle_status as payment_cycle
            on contracts.contract_id = payment_cycle.contract_id
        left join {{ ref('stg_deel_public__seniority') }} as seniority
            on contracts.seniority_id = seniority.seniority_id
        left join update_of_contractor_signed_date as uocsd
            on contracts.contract_id = uocsd.contract_id
        left join employee_organization as employee_org
            on contracts.contract_id = employee_org.contract_id

        -- Salary insight joins
        left join {{ ref('fact_salary_insights') }} as salary_insights
            on
                lower(salary_insights.job_title) = lower(contracts.job_title_name)
                and salary_insights.seniority_level = iff(contracts.seniority_id = 34, 2, contracts.seniority_id)
                and contracts.country = salary_insights.country
                and date(contracts.created_at) >= '2021-11-29'
                and contracts.created_at >= salary_insights.created_at
        -- coverage increases over time for salary insights but we take all-time for missing 1 field
        left join salary_missing_country as salary_missing_country
            on
                lower(salary_missing_country.job_title) = lower(contracts.job_title_name)
                and contracts.seniority_id = salary_missing_country.seniority_level
                and date(contracts.created_at) >= '2021-11-29'
        left join salary_missing_seniority as salary_missing_seniority
            on
                lower(salary_missing_seniority.job_title) = lower(contracts.job_title_name)
                and contracts.country = salary_missing_seniority.country
                and date(contracts.created_at) >= '2021-11-29'
        left join salary_missing_jobtitle as salary_missing_jobtitle
            on
                contracts.seniority_id = salary_missing_jobtitle.seniority_level
                and contracts.country = salary_missing_jobtitle.country
                and date(contracts.created_at) >= '2021-11-29'
        left join {{ ref('stg_deel_public__work_statements') }} as work_statments
            on
                contracts.contract_id = work_statments.contract_id
                and work_statments.status = 'active'
        left join conversion as frxcs
            on
                contracts.currency = frxcs.to_currency
                and frxcs.conversion_date = contracts.created_at::date
        left join conversion as frxsn
            on
                salary_insights.currency = frxsn.to_currency
                and frxsn.conversion_date = '2021-11-29'
        left join salesforce_owner as sf_owner
            on base_team.organization_id = sf_owner.organization_id
        left join last_status_change as last_stat_change
            on contracts.contract_id = last_stat_change.contract_id
        left join {{ ref('stg_deel_public__shield_contracts') }} as shield_contracts
            on contracts.contract_id = shield_contracts.contract_id
        left join {{ ref('stg_deel_public__shield_agreements') }} as shield_aggreements
            on shield_contracts.shield_agreement_datum_id = shield_aggreements.shield_agreement_id
        left join start_date_buffer as start_date_buffer
            on
                contracts.country = start_date_buffer.country_code
                and contracts.contract_type in ('eor', 'employee')
        left join {{ ref('stg_deel_public__work_statements') }} as ws_pending
            on
                contracts.contract_id = ws_pending.contract_id
                and ws_pending.status = 'pending'
        --and ws_pending.client_signature is null
        left join tags as tags_cte
            on contracts.contract_id = tags_cte.contract_id
        left join contract_first_version as contract_first_version
            on contracts.contract_id = contract_first_version.contract_id
        left join payg_work_submitted as payg_work_submitted
            on contracts.contract_id = payg_work_submitted.contract_id
        left join invitation_sent_at as invitation
            on contracts.contract_id = invitation.contract_id
        left join premium_contracts as premium_contracts
            on contracts.contract_id = premium_contracts.contract_id
        left join ic_paid_work_last_complete_month as ic_paid_work
            on contracts.contract_id = ic_paid_work.contract_id
        left join w9_required_contracts as required_contracts
            on contracts.contract_id = required_contracts.contract_id
        left join has_benefit_flag as has_benefit_flag
            on contracts.contract_id = has_benefit_flag.contract_id
        left join was_mass_upload_contract_flag as was_mass_upload
            on contracts.contract_id = was_mass_upload.contract_id
        left join has_background_check as has_background_check
            on contracts.contract_oid = has_background_check.contract_oid
        left join {{ ref('int_all_contracts_activation_dates') }} as activation_dates
            on contracts.contract_oid = activation_dates.contract_oid
        left join {{ ref('i9_sections_2') }} as i9_sections_2
            on contracts.contract_id = i9_sections_2.contract_id
        left join {{ ref('i9_sections_1') }} as i9_sections_1
            on contracts.contract_id = i9_sections_1.contract_id
        left join gp_contract_start_date as gp_contracts
            on contracts.contract_oid = gp_contracts.contract_oid
        left join eligible_for_advance as eligible_for_advance
            on contracts.contractor_profile_id = eligible_for_advance.contractor_id
        left join {{ ref('base_organization') }} as base_orgs
            on coalesce(base_team.organization_id, employee_org.organization_id) = base_orgs.organization_id
)

select *
from final
