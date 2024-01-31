-- dim_eor_contracts.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'eor',
    tags = ['hourly', 'eor']
) }}

with

has_invoices_w_mobility_revenue as (
    select distinct contract_id
    from
        {{ ref('int_eor_revenues') }}
    where mobility_revenue_usd > '0'
),

has_invoices_w_mobility_mgmt_fee as (
    select distinct contract_id
    from
        {{ ref('int_eor_revenues') }}
    where mobility_management_fee_usd > '0'
),

terminations as (
    select t.*
    from {{ ref('int_eor_termination_flows') }} as t
    where
        t.status != 'CANCELLED'
        and t.cancelled_at is null
    qualify row_number() over (partition by t.eor_contract_id order by t.created_at desc) = 1
),

benefits_offered as (
    select
        contract_id,
        benefit_type
    from {{ ref('int_ba_benefits') }}
    where client_selected_provider_id is not null
    group by 1, 2
),

benefits_enrolled as (
    select
        contract_id,
        benefit_type
    from {{ ref('int_ba_benefits') }}
    where status = 'ENROLLED'
    group by 1, 2
),

benefits_offers_and_enrollments as (
    select
        c.contract_id,
        healthcare_offered.contract_id is not null as is_healthcare_benefit_offered,
        life_offered.contract_id is not null as is_life_benefit_offered,
        pension_offered.contract_id is not null as is_pension_benefit_offered,
        meal_voucher_offered.contract_id is not null as is_meal_voucher_benefit_offered,
        healthcare_enrolled.contract_id is not null as is_enrolled_to_healthcare_benefit,
        life_enrolled.contract_id is not null as is_enrolled_to_life_benefit,
        pension_enrolled.contract_id is not null as is_enrolled_to_pension_benefit,
        meal_voucher_enrolled.contract_id is not null as is_enrolled_to_meal_voucher_benefit

    from {{ ref('stg_deel_public__eor_contracts') }} as c
        --offered
        left join
            benefits_offered as healthcare_offered
            on c.contract_id = healthcare_offered.contract_id and healthcare_offered.benefit_type = 'HEALTHCARE'
        left join benefits_offered as life_offered on c.contract_id = life_offered.contract_id and life_offered.benefit_type = 'LIFE_INSURANCE'
        left join benefits_offered as pension_offered on c.contract_id = pension_offered.contract_id and pension_offered.benefit_type = 'PENSION'
        left join
            benefits_offered as meal_voucher_offered
            on c.contract_id = meal_voucher_offered.contract_id and meal_voucher_offered.benefit_type = 'MEAL_VOUCHER'

        --enrolled
        left join
            benefits_enrolled as healthcare_enrolled
            on c.contract_id = healthcare_enrolled.contract_id and healthcare_enrolled.benefit_type = 'HEALTHCARE'
        left join benefits_enrolled as life_enrolled on c.contract_id = life_enrolled.contract_id and life_enrolled.benefit_type = 'LIFE_INSURANCE'
        left join benefits_enrolled as pension_enrolled on c.contract_id = pension_enrolled.contract_id and pension_enrolled.benefit_type = 'PENSION'
        left join
            benefits_enrolled as meal_voucher_enrolled
            on c.contract_id = meal_voucher_enrolled.contract_id and meal_voucher_enrolled.benefit_type = 'MEAL_VOUCHER'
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

        -- Mobility Fields
        himr.contract_id is not null as has_mobility_revenue,
        himmf.contract_id is not null as has_mobility_management_fee_revenue,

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

        -- EOR fields; Exclude those that are already in int_eor_contracts, as we only want the "miscellaneous" fields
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

        -- Termination fields
        t.eor_contract_id is not null as has_termination_details,
        iff(t.status in ('AWAITING_REFUND', 'AWAITING_TRIAGE', 'PROCESSING'), 1, 0) as is_termination_in_progress,
        iff(t.status in ('COMPLETED'), 1, 0) as is_termination_completed,
        iff(t.created_at < ec.end_of_probation_period, true, false) as has_termination_requested_during_probation_period,
        convert_timezone(ec.timezone, t.desired_end_date) as requested_termination_timezone,
        t.created_at as termination_requested_at,
        {{ dbt_utils.star(from=ref('int_eor_termination_flows'), except=['eor_contract_id', 'desired_end_date', 'created_at'],
                          relation_alias = 't', prefix = 'TERMINATION_') }},

        -- Benefits offer and enrollment fields
        boae.is_healthcare_benefit_offered,
        boae.is_life_benefit_offered,
        boae.is_pension_benefit_offered,
        boae.is_meal_voucher_benefit_offered,
        boae.is_enrolled_to_healthcare_benefit,
        boae.is_enrolled_to_life_benefit,
        boae.is_enrolled_to_pension_benefit,
        boae.is_enrolled_to_meal_voucher_benefit,

        -- To consider: Should we add organization-level fields?

        {{ dbt_greatest(['ec.eor_contract_updated_at', 'ec.sow_updated_at']) }} as updated_at,
        {{ dbt_greatest(['ec.eor_contract_updated_at', 'ec.contract_updated_at', 'ec.sow_updated_at', 'ec.employee_profile_updated_at']
        ) }} as start_end_date_updated_at --noqa: PRS

    from
        -- Main joins
        {{ ref('int_eor_contracts') }} as ec
        left join {{ ref('base_eor_employee_onboarding_flows') }} as onb
            on ec.eor_contract_id = onb.eor_contract_id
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
        left join has_invoices_w_mobility_revenue as himr
            on ec.contract_id = himr.contract_id
        left join has_invoices_w_mobility_mgmt_fee as himmf
            on ec.contract_id = himmf.contract_id
        left join benefits_offers_and_enrollments as boae
            on ec.contract_id = boae.contract_id

)

-- Keeping column order so that columns from different business areas (SOW, Onboardings, Terminations) are together
select *
from final
