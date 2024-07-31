-- dim_eor_contracts.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'eor',
    tags = ['hourly', 'eor']
) }}

with

-- The CTEs below are in the Analytics layer because they query from sources that depend on int_eor_contracts

mobility_flags as (

    select
        contract_id,
        boolor_agg(mobility_revenue_usd > '0') as has_mobility_revenue,
        boolor_agg(mobility_management_fee_usd > '0') as has_mobility_management_fee_revenue
    from {{ ref('int_eor_revenues') }}
    group by 1

),

benefits_flags as (

    select
        contract_id,
        boolor_agg(client_selected_provider_id is not null and benefit_type = 'HEALTHCARE') as is_healthcare_benefit_offered,
        boolor_agg(client_selected_provider_id is not null and benefit_type = 'LIFE_INSURANCE') as is_life_benefit_offered,
        boolor_agg(client_selected_provider_id is not null and benefit_type = 'PENSION') as is_pension_benefit_offered,
        boolor_agg(client_selected_provider_id is not null and benefit_type = 'MEAL_VOUCHER') as is_meal_voucher_offered,
        boolor_agg(status = 'ENROLLED' and benefit_type = 'HEALTHCARE') as is_enrolled_to_healthcare_benefit,
        boolor_agg(status = 'ENROLLED' and benefit_type = 'LIFE_INSURANCE') as is_enrolled_to_life_benefit,
        boolor_agg(status = 'ENROLLED' and benefit_type = 'PENSION') as is_enrolled_to_pension_benefit,
        boolor_agg(status = 'ENROLLED' and benefit_type = 'MEAL_VOUCHER') as is_enrolled_to_meal_voucher_benefit
    from {{ ref('int_ba_benefits') }}
    group by 1
),

terminations as (
    select t.*
    from {{ ref('int_eor_termination_flows') }} as t
    where
        t.status != 'CANCELLED'
        and t.cancelled_at is null
    qualify row_number() over (partition by t.eor_contract_id order by t.created_at desc) = 1
),

org_first_eor_contract_activity as (
    select
        organization_id,
        min(deel_countersign_ea_at) as org_first_eor_contract_onboarded_at,
        min(created_at) as org_first_eor_contract_created_at
    from {{ ref('int_eor_contracts') }}
    group by 1
),

all_tags as (
    select
        ec.eor_contract_id,
        array_agg(distinct c_tags.tag_name) as contract_tags,
        array_agg(distinct p_tags.tag_name) as profile_tags,
        array_agg(distinct o_tags.tag_name) as organization_tags,
        array_distinct(array_cat(array_cat(contract_tags, profile_tags), organization_tags)) as all_tags
    from {{ ref('int_eor_contracts') }} as ec
        left join {{ ref('product_admin_tags') }} as c_tags
            on ec.contract_id = c_tags.contract_id
        left join {{ ref('product_admin_tags') }} as p_tags
            on ec.employee_profile_id = p_tags.profile_id
        left join {{ ref('product_admin_tags') }} as o_tags
            on ec.organization_id = o_tags.organization_id
    group by 1

),

final as (
    select

        ec.*,

        -- int_contracts fields
        c.is_active_now,
        array_cat(
            coalesce(c.current_tags, []),
            coalesce(empc.current_tags, [])
        ) as current_tags,
        coalesce(c.has_background_check, false) as has_background_check,
        c.was_in_mass_upload,

        -- Organization-wide Activity Fields
        org_act.org_first_eor_contract_onboarded_at,
        coalesce(ec.deel_countersign_ea_at = org_act.org_first_eor_contract_onboarded_at, false) as is_org_first_eor_contract_onboarded,
        org_act.org_first_eor_contract_created_at,
        coalesce(ec.created_at = org_act.org_first_eor_contract_created_at, false) as is_org_first_eor_contract_created,
        coalesce(min(ec.deel_countersign_ea_at) over (partition by ec.organization_id) > ec.created_at, true) as is_new_eor_organization,

        -- Tags
        all_tags.contract_tags,
        all_tags.profile_tags,
        all_tags.organization_tags,
        all_tags.all_tags,

        -- Mobility Fields
        mob.has_mobility_revenue,
        mob.has_mobility_management_fee_revenue,

        -- Benefits offer and enrollment fields
        bf.is_healthcare_benefit_offered,
        bf.is_life_benefit_offered,
        bf.is_pension_benefit_offered,
        bf.is_meal_voucher_offered,
        bf.is_enrolled_to_healthcare_benefit,
        bf.is_enrolled_to_life_benefit,
        bf.is_enrolled_to_pension_benefit,
        bf.is_enrolled_to_meal_voucher_benefit,

        -- SOW fields; Exclude those that are already in int_eor_contracts, as we only want the "miscellaneous" fields
        case
            when es.holidays is not null and es.is_last_amendment then es.holidays
            when es.holidays is null then eorcountry.min_holiday
        end as holidays_per_ea,
        {{ dbt_utils.star(from=ref('int_eor_sow'),
                          except=[
                                    'start_date', 'late_start_date', 'probation_period', 'end_date',
                                    'effective_date', 'status', 'is_initial', 'amendment_type', 'scope',
                                    'job_title', 'employee_legal_name', 'employee_email', 'employee_address',
                                    'employee_nationality', 'employee_personal_id', 'employment_type',
                                    'employee_qualification', 'time_off_type', 'sent_to_client_at',
                                    'sent_to_employee_at', 'employer_cost', 'salary', 'salary_usd',
                                    'variable', 'has_variable_compensation', 'annual_variable_compensation',
                                    'organization_type', 'holidays_type', 'probation_period_type',
                                    'probation_period', 'has_probation_period', 'management_fee_usd',
                                    'management_fee', 'health_benefit', 'salary_effective_timezone',
                                    'salary_effective_at', 'updated_at'
                                ],
                          relation_alias = 'es', prefix = 'SOW_') }},

        -- EOR Country Fields
        eorcountry.country_code as eor_country_code,
        eorcountry.country_owner_email as eor_country_owner_email,
        {{ dbt_utils.star(from=ref('int_eor_country_data'),
                          except=['country_data_id', 'country_owner_email', 'eor_country_owner_email',
                                  'is_fx_currency_allowed', 'is_ea_wet_ink_signature_required'],
                                  relation_alias = 'eorcountry', prefix = 'EOR_COUNTRY_') }},

        -- EOR fields; Explicitly select those that already start with the desired prefix (eor_)
        eors.eor_profile_id,
        eors.eor_taxdata_id,
        eors.eor_internal_name,
        eors.eor_email,
        eors.eor_legal_name,
        eors.eor_legal_entity_name,
        eors.eor_state,
        eors.eor_city,
        eors.eor_address,
        eors.eor_zip,
        {{ dbt_utils.star(from=ref('int_eors'),
                          except=['eor_id', 'is_internal', 'eor_type', 'has_work_visa','eor_profile_id', 'eor_taxdata_id',
                                  'eor_internal_name', 'eor_name', 'eor_email','eor_legal_name', 'eor_state', 'eor_city',
                                  'eor_address', 'eor_zip'],
                                  relation_alias = 'eors', prefix = 'EOR_') }},

        -- Team Fields
        {{ dbt_utils.star(from=ref('base_team'),
                          except=['team_id', 'organization_id'],
                                  relation_alias = 'team', prefix = 'TEAM_') }},

        -- I9 Fields
        {{ dbt_utils.star(from=ref('stg_deel_public__i9_sections_1'),
                          except=['contract_id'],
                                  relation_alias = 'i9_1', prefix = 'I9_SECTIONS_1_') }},
        {{ dbt_utils.star(from=ref('stg_deel_public__i9_sections_2'),
                          except=['contract_id'],
                                  relation_alias = 'i9_2', prefix = 'I9_SECTIONS_2_') }},
        -- Deposit Fields
        depo.currency as deposit_currency,
        {{ dbt_utils.star(from=ref('int_master_eor_deposits'),
                          except=['eor_contract_id', 'contract_id', 'currency'],
                                  relation_alias = 'depo') }},

        -- Onboarding fields
        onb.eor_contract_id is not null as has_onboarding_details,
        onb.current_step = 'Cancelled' as onboarding_is_cancelled,
        {{ dbt_utils.star(from=ref('base_eor_employee_onboarding_flows'), except=['eor_contract_id'],
                          relation_alias = 'onb', prefix = 'ONBOARDING_') }},
        -- Query Onboarding Obstacle Flags, but remove redundant fields
        {{ dbt_utils.star(from=ref('int_eor_onboarding_obstacle_flags'), except=['eor_contract_id', 'onboarding_flow_id', 'onboarding_duration_days',
                                                                                 'onboarding_duration_percentile_group', 'is_ea_wet_ink_signature_required', 'has_redline', 'is_hourly'],
                          relation_alias = 'onb_flags', prefix = 'ONBOARDING_') }},

        -- Termination fields
        t.eor_contract_id is not null as has_termination_details,
        c.termination_end_date,
        c.is_termination_executed,
        iff(t.status in ('AWAITING_REFUND', 'AWAITING_TRIAGE', 'PROCESSING'), 1, 0) as is_termination_in_progress,
        iff(t.status in ('COMPLETED'), 1, 0) as is_termination_completed,
        iff(t.created_at < ec.end_of_probation_period, true, false) as has_termination_requested_during_probation_period,
        convert_timezone(ec.timezone, t.desired_end_date) as requested_termination_timezone,
        {{ dbt_utils.star(from=ref('int_eor_termination_flows'),
                          except=['eor_contract_id', 'contract_id','desired_end_date', 'end_date','created_at'],
                          relation_alias = 't', prefix = 'TERMINATION_') }},

        -- EOR Tax Reduction Fields
        tax.tax_reduction_id,
        tax.tax_reduction_rule_id,
        {{ dbt_utils.star(from=ref('stg_deel_eor_experience__tax_reduction'), except=['tax_reduction_id', 'tax_reduction_rule_id', 'eor_contract_id',
                                                                     'client_confirmed_data', 'has_client_confirmed','has_employee_confirmed',
                                                                     'invoice_id'],
                          relation_alias = 'tax', prefix = 'TAX_REDUCTION_') }},

        -- EOR Quote Validation Logs Fields
        qvl.is_ai_validation_task_1_passed,
        qvl.is_ai_validation_task_2_passed,
        qvl.is_ai_validation_task_3_passed,
        qvl.is_ai_validation_task_4_passed,
        qvl.is_ai_validation_task_5_passed,
        qvl.is_ai_validation_task_38_passed,

        -- To consider: Should we add organization-level fields?

        {{ dbt_greatest(['ec.eor_contract_updated_at', 'ec.sow_updated_at']) }} as updated_at,
        {{ dbt_greatest(['ec.eor_contract_updated_at', 'ec.contract_updated_at', 'ec.sow_updated_at', 'ec.employee_profile_updated_at']
        ) }} as start_end_date_updated_at --noqa: PRS

    from
        -- Main joins
        {{ ref('int_eor_contracts') }} as ec
        left join {{ ref('base_eor_employee_onboarding_flows') }} as onb
            on ec.eor_contract_id = onb.eor_contract_id
        left join {{ ref('int_eor_onboarding_obstacle_flags') }} as onb_flags
            on ec.eor_contract_id = onb_flags.eor_contract_id
        left join {{ ref('int_contracts') }} as c
            on ec.contract_id = c.contract_id
        left join {{ ref('int_contracts') }} as empc
            on ec.employee_contract_id = empc.contract_id
        left join terminations as t
            on ec.eor_contract_id = t.eor_contract_id
        left join {{ ref('int_eor_sow') }} as es
            on ec.active_eor_sow_id = es.eor_sow_id
        left join {{ ref('int_eors') }} as eors
            on ec.eor_id = eors.eor_id
        left join {{ ref('int_eor_country_data') }} as eorcountry
            on ec.country_data_version_id = eorcountry.country_data_id
        left join {{ ref('base_team') }} as team
            on ec.team_id = team.team_id
        left join {{ ref('master_eor_deposits') }} as depo
            on ec.contract_id = depo.contract_id
        left join {{ ref('stg_deel_public__i9_sections_1') }} as i9_1
            on ec.employee_contract_id = i9_1.contract_id
        left join {{ ref('stg_deel_public__i9_sections_2') }} as i9_2
            on ec.employee_contract_id = i9_2.contract_id
        left join {{ ref('stg_deel_eor_experience__tax_reduction') }} as tax
            on ec.eor_contract_id = tax.eor_contract_id
        left join {{ ref('int_eor_quote_validation_logs') }} as qvl
            on ec.eor_contract_id = qvl.eor_contract_id
        left join mobility_flags as mob
            on ec.contract_id = mob.contract_id
        left join benefits_flags as bf
            on ec.contract_id = bf.contract_id
        left join org_first_eor_contract_activity as org_act
            on ec.organization_id = org_act.organization_id
        left join all_tags
            on ec.eor_contract_id = all_tags.eor_contract_id

)

-- Keeping column order so that columns from different business areas (SOW, Onboardings, Terminations) are together
select *
from final
