with ba_contract_benefits as (

    select
    -- IDs
        ba_contract_benefit.ba_contract_benefit_id,
        csm.provider_id as client_selected_provider_id,
        csm.plan_id as client_selected_plan_id,
        csm.ended_at as offering_ended_at,
        ba_contract_benefit.selected_benefit_provider_id as employee_selected_provider_id,
        ba_contract_benefit.selected_benefit_provider_plan_id as employee_selected_plan_id,
        ba_contract_benefit.contract_id,
        ba_contract_benefit.offered_through_qle_id,
        ba_contract_benefit.offered_through_oe_id,
        -- Strings
        ba_contract_benefit.contract_type,
        ba_contract_benefit.rejection_reason,
        ba_contract_benefit.status,
        ba_contract_benefit.employee_gender,
        ba_contract_benefit.employee_contribution_type,
        ba_contract_benefit.contribution_period,
        ba_contract_benefit.client_contribution_type,
        -- Numerics
        ba_contract_benefit.client_contribution_value,
        ba_contract_benefit.client_min_contribution,
        ba_contract_benefit.client_max_contribution,
        ba_contract_benefit.employee_period_contribution,
        ba_contract_benefit.client_period_contribution,
        ba_contract_benefit.employee_coverage_cost,
        ba_contract_benefit.dependents_coverage_cost,
        ba_contract_benefit.employee_total_contribution,
        ba_contract_benefit.employee_contribution_value,
        ba_contract_benefit.employee_max_contribution,
        ba_contract_benefit.employee_min_contribution,
        ba_contract_benefit.client_total_contribution,
        ba_contract_benefit.employee_age,
        ba_contract_benefit.employee_period_contribution + ba_contract_benefit.client_period_contribution as total_period_contribution,
        -- Booleans
        ba_contract_benefit.is_employee_tobacco_user,
        ba_contract_benefit.has_employee_disability,
        ba_contract_benefit.cover_all,
        ba_contract_benefit.cover_dependents,
        -- Dates
        -- Timestamps
        ba_contract_benefit.ended_at,
        ba_contract_benefit.created_at,
        ba_contract_benefit.updated_at,
        ba_contract_benefit.enrolled_at,
        ba_contract_benefit.deleted_at,
        ba_contract_benefit.benefit_enrollment_window_starts_at,
        ba_contract_benefit.benefit_enrollment_window_ends_at,
        ba_contract_benefit.first_billing_at,
        ba_contract_benefit.coverage_start_at,
        ba_contract_benefit.billing_ended_at,
        csm.offered_at,
        ba_contract_benefit.effective_from,
        ba_contract_benefit.effective_to
        -- Semi-structured data
    from TRANSFORMATION.stg_deel_public.stg_deel_public__ba_contract_benefits as ba_contract_benefit
        left join TRANSFORMATION.stg_deel_public.stg_deel_public__ba_contract_benefit_offerings as csm
            on ba_contract_benefit.ba_contract_benefit_id = csm.ba_contract_benefit_id
    -- Use this qualify to work-around a recent re-factor by Benefits engineers, where the ba_contract_benefit_id for a single enrollment
    -- changes as details (e.g. status) also change. A single enrollment can be identified with contract_id, benefit_id, coverage_start_at
    qualify row_number() over (
        partition by
            ba_contract_benefit.contract_id,
            ba_contract_benefit.benefit_id,
            case
                when ba_contract_benefit.contract_type = 'EOR' then csm.offered_at::string
                else ba_contract_benefit.offered_through_oe_id::string
            end,
            ba_contract_benefit.selected_benefit_provider_id,
            ba_contract_benefit.selected_benefit_provider_plan_id
        order by ba_contract_benefit.effective_from desc, ba_contract_benefit.effective_to desc nulls first
    ) = 1

),

ba_benefit_providers as (

    select
        -- IDs
        p.ba_benefit_provider_id,
        p.benefit_id,
        p.legal_entity_id,
        -- Strings
        p.benefit_type,
        replace(upper(b.name), ' ', '_') as benefit_name,
        p.benefit_provider_name,
        p.country,
        p.currency,
        -- Numerics
        p.billing_period_rule,
        p.eligibility_rule,
        p.eligibility_value,
        -- Booleans
        p.is_administered_by_deel
        -- Dates
        -- Timestamps
        -- Semi-structured data

    from TRANSFORMATION.stg_deel_public.stg_deel_public__ba_benefit_providers as p
        left join TRANSFORMATION.stg_deel_public.stg_deel_public__benefits as b
            on p.benefit_id = b.benefit_id

),


ba_benefit_provider_plans as (

    select
        -- IDs
        ba_benefit_provider_plan_id,
        -- Strings
        name,
        policy_number,
        description,
        -- Numerics
        -- Booleans
        does_allow_dependents,
        is_hsa_compatible
        -- Dates
        -- Timestamps
        -- Semi-structured data
    from TRANSFORMATION.stg_deel_public.stg_deel_public__ba_benefit_provider_plans
),

time_tracking as (

    select
        contract_oid,
        schedule_employment_type,
        work_hours_per_week
    from TRANSFORMATION.deel_hr.int_deel_time_tracking_new
    qualify row_number() over (partition by contract_oid order by schedule_created_at desc) = 1

),

contracts as (

    select
        contract.contract_id,
        eor_contract.eor_contract_id,
        contract.effective_date as contract_effective_date,
        mile.first_work_date as actual_start_date,
        contract.status,
        mile.actual_end_date,
        mile.client_signed_at as client_sign_sow_at,
        eor_contract.eor_signed_sow_at as deel_sign_sow_at,
        eor_contract.eor_signed_ea_at as deel_countersign_ea_at,
        mile.worker_signed_at as employee_sign_ea_at,
        mile.end_date as contract_end_date,
        org.legal_company_name_clean,
        coalesce(tt.schedule_employment_type = 'PART_TIME' or sow_contract.employment_type = 'part time', false) as is_part_time,
        coalesce(tt.work_hours_per_week, sow_contract.work_hours_per_week) as work_hours_per_week
    from TRANSFORMATION.stg_deel_public.stg_deel_public__contract as contract
        left join TRANSFORMATION.contracts.int_eor_contract_mapping as eor_contract
            on contract.contract_id = eor_contract.contract_id
        left join TRANSFORMATION.contracts.int_contract_milestone_dates as mile
            on contract.contract_id = mile.contract_id
        left join TRANSFORMATION.stg_deel_public.stg_deel_public_eor__eor_sow as sow_contract
            on eor_contract.eor_contract_id = sow_contract.eor_contract_id and sow_contract.status = 'active'
        left join TRANSFORMATION.stg_deel_eor_experience.stg_deel_eor_experience__termination_flows as termination
            on eor_contract.eor_contract_id = termination.eor_contract_id and termination.status != 'CANCELLED'
        left join TRANSFORMATION.contracts.int_eor_contract_org_referential as ref
            on eor_contract.eor_contract_id = ref.eor_contract_id
        left join TRANSFORMATION.core.base_organization as org
            on ref.organization_id = org.organization_id
        left join time_tracking as tt
            on contract.contract_oid = tt.contract_oid
),

final as (

    select
        ba_contract_benefits.ba_contract_benefit_id,
        ba_contract_benefits.contract_id,
        iff(contracts.eor_contract_id is not null, 'EOR', ba_contract_benefits.contract_type) as contract_type,
        ba_contract_benefits.rejection_reason,
        case
            when ba_contract_benefits.status = 'ENROLLED' and ba_contract_benefits.effective_to is not null then 'NOT_ENROLLED'
            else ba_contract_benefits.status
        end as status,
        ba_contract_benefits.client_selected_provider_id,
        ba_contract_benefits.client_selected_plan_id,
        iff(
            contracts.eor_contract_id is not null or ba_contract_benefits.contract_type = 'EOR',
            csp.benefit_name,
            csp.benefit_type
        ) as benefit_type,
        csp.benefit_provider_name as client_selected_provider_name,
        csp.is_administered_by_deel as is_client_selected_provider_administered_by_deel,
        csp.currency as client_selected_provider_currency,
        csp.country as provider_country,
        csp.billing_period_rule as client_selected_provider_billing_period_rule,
        csp.eligibility_rule as client_selected_provider_eligibility_rule,
        csp.eligibility_value as client_selected_provider_eligibility_value,
        csp_plan.name as client_selected_plan_name,
        csp_plan.policy_number as client_selected_plan_policy_number,
        csp_plan.description as client_selected_plan_description,
        csp_plan.does_allow_dependents,
        csp_plan.is_hsa_compatible,
        ba_contract_benefits.cover_all,
        ba_contract_benefits.cover_dependents,
        ba_contract_benefits.employee_selected_provider_id,
        ba_contract_benefits.employee_selected_plan_id,
        iff(
            contracts.eor_contract_id is not null or ba_contract_benefits.contract_type = 'EOR',
            esp.benefit_name,
            esp.benefit_type
        ) as employee_selected_benefit_type,
        esp.benefit_provider_name as employee_selected_provider_name,
        esp.is_administered_by_deel as is_employee_selected_provider_administered_by_deel,
        esp.currency as employee_selected_provider_currency,
        esp_plan.name as employee_selected_plan_name,
        esp_plan.policy_number as employee_selected_plan_policy_number,
        esp_plan.description as employee_selected_plan_description,
        ba_contract_benefits.employee_gender,
        ba_contract_benefits.employee_contribution_type,
        ba_contract_benefits.contribution_period,
        ba_contract_benefits.client_contribution_type,
        ba_contract_benefits.client_contribution_value,
        ba_contract_benefits.client_min_contribution,
        ba_contract_benefits.client_max_contribution,
        ba_contract_benefits.employee_period_contribution,
        ba_contract_benefits.client_period_contribution,
        ba_contract_benefits.employee_coverage_cost,
        ba_contract_benefits.dependents_coverage_cost,
        ba_contract_benefits.employee_total_contribution,
        ba_contract_benefits.employee_total_contribution + ba_contract_benefits.client_total_contribution as total_annual_contribution,
        ba_contract_benefits.employee_contribution_value,
        ba_contract_benefits.employee_max_contribution,
        ba_contract_benefits.employee_min_contribution,
        ba_contract_benefits.client_total_contribution,
        ba_contract_benefits.total_period_contribution,

        -- To-do: Properly deprecate these fields, including Looker dimensions
        null as coverage_group,
        null as client_employee_contribution_type,
        null as client_dependent_contribution_type,
        null as client_employee_contribution_value,
        null as client_dependent_contribution_value,

        ba_contract_benefits.employee_age,
        ba_contract_benefits.is_employee_tobacco_user,
        ba_contract_benefits.has_employee_disability,
        ba_contract_benefits.ended_at,
        ba_contract_benefits.created_at,
        ba_contract_benefits.updated_at,
        ba_contract_benefits.enrolled_at,
        ba_contract_benefits.deleted_at,
        iff(
            ba_contract_benefits.contract_type = 'EOR' or contracts.eor_contract_id is not null,
            case
                when
                    row_number() over (
                        partition by ba_contract_benefits.contract_id, csp.benefit_type, csp.benefit_name
                        order by ba_contract_benefits.offered_at asc
                    ) > 1
                    and ba_contract_benefits.offered_at <= to_timestamp_ntz(contracts.actual_start_date)
                    then to_timestamp_ntz(contracts.actual_start_date) --if admin change before actual start date
                when
                    row_number() over (
                        partition by ba_contract_benefits.contract_id, csp.benefit_type, csp.benefit_name
                        order by ba_contract_benefits.offered_at asc
                    ) > 1
                    then ba_contract_benefits.offered_at --if admin change after start date
                when
                    ba_contract_benefits.offered_at >= to_timestamp_ntz(contracts.actual_start_date)
                    then ba_contract_benefits.offered_at
                else to_timestamp_ntz(contracts.actual_start_date)
            end,
            case --logic for GP contracts
                when
                    ba_contract_benefits.offered_at >= to_timestamp_ntz(contracts.contract_effective_date)
                    then ba_contract_benefits.offered_at
                else to_timestamp_ntz(contracts.contract_effective_date)
            end
        ) as start_at,
        least_ignore_nulls(ba_contract_benefits.offering_ended_at, ba_contract_benefits.effective_to, contracts.contract_end_date) as end_at,
        least_ignore_nulls(
            ba_contract_benefits.offering_ended_at, ba_contract_benefits.effective_to, contracts.contract_end_date, ba_contract_benefits.ended_at
        ) as ended_or_opted_out_at,
        to_char(contracts.actual_start_date, 'DD-MM-YYYY') as confirmed_end_date_dd_mm_yyyy,
        case
            when end_at is null or end_at > current_date() then 'Active'
            when end_at <= current_date() then 'Terminated'
            else 'Inactive'
        end as provider_custom_status,
        ba_contract_benefits.benefit_enrollment_window_starts_at,
        ba_contract_benefits.benefit_enrollment_window_ends_at,
        ba_contract_benefits.first_billing_at,
        ba_contract_benefits.coverage_start_at,
        ba_contract_benefits.billing_ended_at,
        iff(
            max(ba_contract_benefits.deleted_at) over (
                partition by ba_contract_benefits.contract_id, csp.benefit_type, csp.benefit_name
                order by ba_contract_benefits.created_at asc
            ) is not null, true, false
        ) as has_admin_benefit_change,
        iff(
            ba_contract_benefits.deleted_at < to_timestamp_ntz(contracts.actual_start_date), true, false
        ) as is_admin_benefit_change_pre_contract_start_date,
        ba_contract_benefits.offered_through_qle_id,
        concat(coalesce(contracts.legal_company_name_clean, ''), ' - ', coalesce(split_part(client_selected_plan_name, ' ', 1), ''))
            as benefit_class,
        ba_contract_benefits.offered_through_oe_id,
        (
            end_at >= current_date() - interval '3 month'
            or contracts.status in ('in_progress', 'processing_payment')
            or (
                contracts.status in ('completed', 'cancelled', 'user_cancelled')
                and contracts.actual_end_date >= current_date() - interval '3 month'
            )
        )
        and contracts.client_sign_sow_at is not null
        and contracts.deel_sign_sow_at is not null
        and contracts.deel_countersign_ea_at is not null
        and contracts.employee_sign_ea_at is not null
            as is_insurer_list_3_months,
        (
            end_at >= current_date()
            or contracts.status in ('in_progress', 'processing_payment')
            or (
                contracts.status in ('completed', 'cancelled', 'user_cancelled')
                and contracts.actual_end_date >= current_date()
            )
        )
        and contracts.client_sign_sow_at is not null
        and contracts.deel_sign_sow_at is not null
        and contracts.deel_countersign_ea_at is not null
        and contracts.employee_sign_ea_at is not null
            as is_insurer_list,

        coalesce(
            ba_contract_benefits.contract_type != 'EOR'
            or csp.is_administered_by_deel = true
            or esp.is_administered_by_deel = true, false
        ) as is_ben_admin,

        case
            when date_part(day, start_at) = 1 then start_at::date
            else date_trunc(month, dateadd(month, 1, start_at))::date
        end as eligibility_start_date,
        last_day(least_ignore_nulls(ba_contract_benefits.offering_ended_at, contracts.contract_end_date), month)::date as eligibility_end_date,

        -- If both participation fields are null, keep this boolean as null
        case
            when cbs.participation is null and ebs.participation is null then null
            when cbs.participation = 'MANDATORY' then true
            when ebs.participation = 'MANDATORY' then true
            else false
        end as is_benefit_mandatory,
        cbs.participation,
        ebs.participation as employee_participation

    from ba_contract_benefits
        left join ba_benefit_providers as csp
            on ba_contract_benefits.client_selected_provider_id = csp.ba_benefit_provider_id
        left join ba_benefit_provider_plans as csp_plan
            on ba_contract_benefits.client_selected_plan_id = csp_plan.ba_benefit_provider_plan_id
        left join ba_benefit_providers as esp
            on ba_contract_benefits.employee_selected_provider_id = esp.ba_benefit_provider_id
        left join ba_benefit_provider_plans as esp_plan
            on ba_contract_benefits.employee_selected_plan_id = esp_plan.ba_benefit_provider_plan_id
        inner join contracts
        --using inner join as getting benefits from contracts that are filtered out in staging contracts model e.g. test ones
            on ba_contract_benefits.contract_id = contracts.contract_id
        left join TRANSFORMATION.stg_deel_benefits.stg_deel_benefits__benefit_settings as cbs
            on
                csp.benefit_id = cbs.benefit_id
                and csp.legal_entity_id = cbs.legal_entity_id
                and contracts.is_part_time = cbs.is_for_part_time_contracts
                and contracts.work_hours_per_week between cbs.from_work_hours_per_week and cbs.to_work_hours_per_week
                and cbs.participation != 'DISABLED'
        left join TRANSFORMATION.stg_deel_benefits.stg_deel_benefits__benefit_settings as ebs
            on
                esp.benefit_id = ebs.benefit_id
                and esp.legal_entity_id = ebs.legal_entity_id
                and contracts.is_part_time = ebs.is_for_part_time_contracts
                and contracts.work_hours_per_week between ebs.from_work_hours_per_week and ebs.to_work_hours_per_week
                and ebs.participation != 'DISABLED'
),

dim_organization AS (select *
        from
         dev_analytics.core.dim_organization
        -- if prod -- analytics.core.dim_organization

        where
            total_contracts_ever > 0  -- in BI show only organizations with at least 1 contract or SF account
            or account_id is not null
            or is_deel_it_enabled  -- Historic Hofy customers won't have contracts but still have revenue
        )
SELECT
    contract.contract_oid  AS "Employee ID",
    contractor.first_name_english_characters  AS "First Name English Characters",
    contractor."MIDDLE_NAME"  AS "Middle Name",
    contractor.last_name_english_characters  AS "Last Name English Characters",
    contract_personal_information.dob::varchar   AS "Birth Date",
    employee_contract_additional_info."GENDER"  AS "Gender",
    contractor."STREET"  AS "Street",
    case
          when (contractor."RESIDENTIAL_COUNTRY") = 'CA' then
            insert(replace(replace(upper(contractor."ZIP"), ' ', ''), 'AB,', ''), 4, 0, ' ')
          else contractor."ZIP"
        end  AS "Zip",
    contractor."CITY"  AS "City",
    eor_contracts_base.worker_citizen_country  AS "Employee Nationality",
    eor_contracts_base.employment_country  AS "Country",
    contractor."EMAIL"  AS "Email",
    contractor."PHONE_NUMBER"  AS "Phone Number",
    coalesce(employee_contract_additional_info."NATIONAL_INSURANCE_NUMBER", employee_contract_additional_info."TAX_PAYER_NUMBER", employee_contract_additional_info."CPR_SOCIAL_SECURITY_NUMBER", employee_contract_additional_info."CPR_SOCIAL_SECURITY_NUMBER", employee_contract_additional_info."ID_NUMBER")  AS "National Insurance Number",
    contract_personal_information.bank_information_tax_id  AS "Fiscal Number",
    contract.compensation_currency  AS "Compensation Currency",
    case
        when eor_contracts_base.is_internal = false then eor_contracts_base."COMPENSATION_RATE"
        else

            -1

        end AS "Compensation Rate",
        (TO_CHAR(TO_DATE(eor_contracts_base.compensation_effective_date ), 'YYYY-MM-DD')) AS "Compensation Effective Date",
contract_personal_information.bank_information_account_number  AS "Account Number",
contract_personal_information.bank_information_account_number_type  AS "Account Number Type",
    contract_personal_information.bank_information_bank_code_1  AS "Bank Code 1",
    contract_personal_information.bank_information_bank_code_1_type  AS "Bank Code 1 Type",
    contract_personal_information.bank_information_bank_name  AS "Bank Name",
    organization."NAME"  AS "Company Name",
    eor_contracts_base.job_title  AS "Job Title",
    fact_ba_benefits."BENEFIT_TYPE"  AS "Benefit Type",
    fact_ba_benefits."CLIENT_SELECTED_PLAN_NAME"  AS "Client Selected Plan Name",
        (TO_CHAR(TO_DATE(CAST(fact_ba_benefits."START_AT" AS TIMESTAMP_NTZ) ), 'YYYY-MM-DD')) AS "Start At Date",
        (TO_CHAR(TO_DATE(CAST(fact_ba_benefits."END_AT" AS TIMESTAMP_NTZ) ), 'YYYY-MM-DD')) AS "End At Date",
    contract_personal_information.bank_information_full_name   AS "Full Name",
    eor_contracts_base.eor_legal_entity_name  AS "Eor Legal Entity Name"


FROM  dev_analytics.eor.dim_eor_contracts
    -- if prod -- analytics.eor.dim_eor_contracts
     AS eor_contracts_base
LEFT JOIN  dev_analytics.core.dim_contracts
   -- if prod -- analytics.core.dim_contracts
    AS contract ON eor_contracts_base.contract_id = contract.contract_id
LEFT JOIN  dev_analytics.core.dim_profile
    -- if prod -- analytics.core.dim_profile
     AS contract_creator ON contract.creator_profile_id = (contract_creator."PROFILE_ID")
LEFT JOIN  dev_analytics.core.dim_profile
    -- if prod -- analytics.core.dim_profile
     AS contractor ON eor_contracts_base.worker_profile_id = (contractor."PROFILE_ID")
LEFT JOIN dim_organization AS organization ON (organization."ORGANIZATION_ID") = contract.organization_id
LEFT JOIN  dev_analytics.benefits.fact_ba_benefits
    -- if prod -- analytics.benefits.fact_ba_benefits
     AS fact_ba_benefits ON (fact_ba_benefits."CONTRACT_ID") = eor_contracts_base.contract_id
LEFT JOIN  dev_analytics.core.contract_personal_information
    -- if prod -- analytics.core.contract_personal_information
     AS contract_personal_information ON contract_personal_information.contract_id = eor_contracts_base.contract_id
LEFT JOIN  dev_analytics.eor.dim_employee_contract_additional_info
    -- if prod -- analytics.eor.dim_employee_contract_additional_info
     AS employee_contract_additional_info ON eor_contracts_base.eor_employee_contract_id = (employee_contract_additional_info."EMPLOYEE_CONTRACT_ID")
WHERE (eor_contracts_base.eor_type ) IN ('affiliate', 'deel') AND ((((CASE WHEN eor_contracts_base.is_internal  THEN 1 ELSE 0 END
) = 0) OR eor_contracts_base.is_internal)) AND ((eor_contracts_base.is_fully_countersigned ) AND ((NOT (eor_contracts_base.is_duplicate ) OR (eor_contracts_base.is_duplicate ) IS NULL) AND (NOT (eor_contracts_base."IS_PROBABLE_FAKE_QUOTE" ) OR (eor_contracts_base."IS_PROBABLE_FAKE_QUOTE" ) IS NULL))) AND ((contract.status ) = 'in_progress' AND ((fact_ba_benefits."BENEFIT_TYPE" ) IN ('HEALTHCARE', 'LIFE_INSURANCE') AND ((fact_ba_benefits."CLIENT_SELECTED_PROVIDER_NAME" ) IN ('AdvanceCare', 'Allianz', 'Allianz China', 'Canada Life', 'Freedom - Ben', 'Great Eastern Life Insurance', 'Tokio Marine - Health and Life Insurance') AND (contract_creator."PROFILE_ID" ) IS NOT NULL)))
GROUP BY all
ORDER BY
    1 DESC;
