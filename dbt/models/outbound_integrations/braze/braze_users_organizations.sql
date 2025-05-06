-- braze_users_organizations

{{ config(
    materialized = 'incremental',
    transient = false,
    unique_key = 'user_profile_organization_key',
    database = env_var('SNOWFLAKE_OUTBOUND_INTEGRATIONS_DB'),
    schema = 'braze_cloud_ingestion',
    tags = ['daily'],
    on_schema_change = 'sync_all_columns'
) }}

-- All user and organization level properties we want to export to Braze
{% set properties = [
    'profile_type', 'is_eligible_for_advance', 'role', 'first_name', 'last_name', 'salesforce_account_name',
    'company_size',  'company_segment', 'account_csm_segment', 'onboarding_journey_types', 'csm_name',
    'csm_email_alias', 'csm_calendar_link', 'account_owner_name', 'account_owner_email_alias', 'active_eor_country_list', 'active_ic_country_list',
    'active_gp_country_list', 'active_immigration_country_list', 'has_had_timeoff_request', 'has_used_workflows', 'deel_hr_enabled', 'has_active_eor',
    'has_active_ic', 'has_active_immigration', 'first_contract_start_date', 'first_shield_contractor_start_date', 'num_active_contracts', 'is_main_poc',
    'has_paid_invoice', 'is_scale_control_group', 'has_multiple_entities', 'account_company_hq_country_name',
    'survey_submission_list', 'product_of_interest_list', 'has_embedded_payroll_enabled', 'has_active_gp',
    'has_active_shield', 'has_active_peo', 'current_accounting_software', 'current_hris', 'current_contractor_eor_provider',
    'current_domestic_payroll_provider', 'is_in_onboarding', 'eor_hiring_objectives_list', 'is_churned',
    'profile_country', 'job_title', 'industry', 'dhr_setup_date', 'dhr_aha_date', 'dhr_habit_date', 'is_employee', 'count_invoices_gp_outstanding',
    'count_invoices_gp_pending', 'count_invoices_eor_outstanding',  'count_invoices_ic_pending', 'count_invoices_peo_outstanding', 'is_deel_engage_enabled', 'has_usp_enabled', 'is_golden_organization',
    'has_hourly_compensated_worker', 'count_invoices_usp_outstanding', 'total_amount_usd_invoices_usp_outstanding', 'has_ic_invoice_outstanding_5d_plus', 'has_gp_invoice_outstanding_3d_plus',
     'has_gp_invoice_pending_2d_plus', 'has_ic_invoice_pending_2d_plus', 'has_peo_invoice_outstanding_3d_plus', 'has_usp_invoice_outstanding_3d_plus','kyc','tax_residence_country',
     'onboarding_completed_at', 'legal_entity_country_list', 'is_whitelabel_enabled', 'is_deel_it_enabled', 'recommended_product_list_3',
     'recommended_product_list_1', 'recommended_product_list_2', 'has_active_integration', 'account_owner_region', 'healthcare_benefit_available_country_list',
    'life_insurance_benefit_available_country_list', 'pension_benefit_available_country_list', 'meal_voucher_benefit_available_country_list', 'fertility_benefit_available_country_list',
    'mental_health_benefit_available_country_list', 'healthcare_benefit_mandatory_country_list', 'life_insurance_benefit_mandatory_country_list', 'pension_benefit_mandatory_country_list',
    'meal_voucher_benefit_mandatory_country_list', 'fertility_benefit_mandatory_country_list', 'mental_health_benefit_mandatory_country_list'] %}

{% set old_column_names = get_column_names_in_table(this) %}

with profiles as (
    select
        user_id,
        email,
        first_name,
        last_name,
        profile_id,
        profile_type,
        is_employee,
        country as profile_country,
        is_eligible_for_advance,
        kyc,
        tax_residence_country
    from {{ ref('dim_profile') }}
    where not is_unsubscribed
),

roles as (
    select
        profile_id,
        organization_id,
        role,
        job_title
    from {{ ref('stg_deel_public__organization_profiles') }}
),

organizations as (
    select * from {{ ref('dim_organization') }}
),

organization_contracts as (
    select * from {{ ref('braze_organizations_contracts') }}
),

user_contracts as (
    select * from {{ ref('braze_users_contracts') }}
),

salesforce_gainsight as (
    select * from {{ ref('braze_organizations_salesforce_gainsight') }}
),

misc as (
    select * from {{ ref('braze_organizations_misc') }}
),

organization_properties as (
    select
        -- IDs
        organizations.organization_id,
        organizations.poc_profile_id,
        organizations.poc_email,
        organizations.count_entities > 1 as has_multiple_entities,
        organizations.industry as industry,
        organizations.onboarding_completed_at,
        organizations.is_whitelabel_enabled,
        organizations.is_deel_it_enabled,
        organizations.account_owner_region,
        salesforce_gainsight.salesforce_account_name,
        salesforce_gainsight.account_company_hq_country_name,
        split_part(organizations.company_size_segment, ': ', 2) as company_size,
        split_part(organizations.company_size_segment, ': ', 1) as company_segment,
        salesforce_gainsight.account_csm_segment,
        salesforce_gainsight.onboarding_journey_types,
        salesforce_gainsight.current_accounting_software,
        salesforce_gainsight.current_hris,
        salesforce_gainsight.current_contractor_eor_provider,
        salesforce_gainsight.current_domestic_payroll_provider,
        salesforce_gainsight.csm_name,
        salesforce_gainsight.csm_email_alias,
        salesforce_gainsight.csm_calendar_link,
        salesforce_gainsight.account_owner_name,
        salesforce_gainsight.account_owner_email_alias,
        salesforce_gainsight.count_invoices_gp_outstanding,
        salesforce_gainsight.count_invoices_gp_pending,
        salesforce_gainsight.count_invoices_eor_outstanding,
        salesforce_gainsight.count_invoices_ic_pending,
        salesforce_gainsight.count_invoices_peo_outstanding,
        salesforce_gainsight.count_invoices_usp_outstanding,
        salesforce_gainsight.total_amount_usd_invoices_usp_outstanding,
        salesforce_gainsight.has_ic_invoice_outstanding_5d_plus,
        salesforce_gainsight.has_gp_invoice_outstanding_3d_plus,
        salesforce_gainsight.has_gp_invoice_pending_2d_plus,
        salesforce_gainsight.has_ic_invoice_pending_2d_plus,
        salesforce_gainsight.has_peo_invoice_outstanding_3d_plus,
        salesforce_gainsight.has_usp_invoice_outstanding_3d_plus,
        misc.survey_submission_list,
        misc.product_of_interest_list,
        misc.eor_hiring_objectives_list,
        organization_contracts.active_eor_country_list,
        organization_contracts.active_ic_country_list,
        organization_contracts.active_gp_country_list,
        organization_contracts.active_immigration_country_list,
        misc.legal_entity_country_list,
        misc.has_had_timeoff_request,
        misc.has_used_workflows,
        misc.has_paid_invoice,
        misc.has_embedded_payroll_enabled,
        misc.is_golden_organization,
        misc.recommended_product_list_1,
        misc.recommended_product_list_2,
        misc.recommended_product_list_3,
        right(organizations.organization_id::varchar, 1) = '0' as is_scale_control_group,
        organizations.deel_hr_enabled,
        organizations.is_deel_engage_enabled,
        organizations.is_usp_enabled,
        organization_contracts.has_active_eor,
        organization_contracts.has_active_ic,
        (organization_contracts.has_active_gp or salesforce_gainsight.is_gp_cw_l90d) as has_active_gp,
        organization_contracts.has_active_shield,
        organization_contracts.has_active_peo,
        organization_contracts.has_active_immigration,
        organization_contracts.has_hourly_compensated_worker,
        organization_contracts.healthcare_benefit_available_country_list,
        organization_contracts.life_insurance_benefit_available_country_list,
        organization_contracts.pension_benefit_available_country_list,
        organization_contracts.meal_voucher_benefit_available_country_list,
        organization_contracts.fertility_benefit_available_country_list,
        organization_contracts.mental_health_benefit_available_country_list,
        organization_contracts.healthcare_benefit_mandatory_country_list,
        organization_contracts.life_insurance_benefit_mandatory_country_list,
        organization_contracts.pension_benefit_mandatory_country_list,
        organization_contracts.meal_voucher_benefit_mandatory_country_list,
        organization_contracts.fertility_benefit_mandatory_country_list,
        organization_contracts.mental_health_benefit_mandatory_country_list,
        organizations.is_churn as is_churned,
        organizations.has_active_integration as has_active_integration,
        salesforce_gainsight.is_in_onboarding,
        organization_contracts.first_contract_start_date,
        organization_contracts.first_shield_contractor_start_date,
        misc.dhr_setup_date,
        misc.dhr_aha_date,
        misc.dhr_habit_date

    from organizations
        left join organization_contracts
            on organizations.organization_id = organization_contracts.organization_id
        left join salesforce_gainsight
            on organizations.organization_id = salesforce_gainsight.organization_id
        left join misc
            on organizations.organization_id = misc.organization_id
    where
        organization_contracts.organization_id is not null
        or salesforce_gainsight.has_onboarding_opportunity
),

-- One row per user+profile+organization. Note that users can have multiple profiles in an org, and the same profile ID
-- can belong to multiple orgs, but the combination of all three IDs will always be unique. We use COALESCE to set
-- default values to be able to distinguish between:
-- Properties that are null because they have not changed since the last sync (we don't want to export those)
-- Properties that have changed from having a value to being null (we do want to export those)

users_all_orgs as (
    select
        profiles.user_id,
        profiles.profile_id,
        roles.organization_id,
        profiles.email,
        coalesce(profiles.first_name, '') as first_name,
        coalesce(profiles.last_name, '') as last_name,
        coalesce(roles.role, '') as role,
        coalesce(roles.job_title, '') as job_title,
        coalesce(profiles.profile_type, '') as profile_type,
        coalesce(profiles.is_employee, false) as is_employee,
        coalesce(profiles.profile_country, '') as profile_country,
        coalesce(profiles.kyc, '') as kyc,
        coalesce(profiles.tax_residence_country, '') as tax_residence_country,
        coalesce(organization_properties.has_multiple_entities, false) as has_multiple_entities,
        coalesce(profiles.is_eligible_for_advance, false) as is_eligible_for_advance,
        coalesce(organization_properties.salesforce_account_name, '') as salesforce_account_name,
        coalesce(organization_properties.account_company_hq_country_name, '') as account_company_hq_country_name,
        coalesce(organization_properties.company_size, '') as company_size,
        coalesce(organization_properties.company_segment, '') as company_segment,
        coalesce(organization_properties.industry, '') as industry,
        coalesce(organization_properties.account_csm_segment, '') as account_csm_segment,
        coalesce(organization_properties.onboarding_journey_types, '') as onboarding_journey_types,
        coalesce(organization_properties.current_accounting_software, '') as current_accounting_software,
        coalesce(organization_properties.current_hris, '') as current_hris,
        coalesce(organization_properties.current_contractor_eor_provider, '') as current_contractor_eor_provider,
        coalesce(organization_properties.current_domestic_payroll_provider, '') as current_domestic_payroll_provider,
        coalesce(organization_properties.csm_name, '') as csm_name,
        coalesce(organization_properties.csm_email_alias, '') as csm_email_alias,
        coalesce(organization_properties.csm_calendar_link, '') as csm_calendar_link,
        coalesce(organization_properties.account_owner_name, '') as account_owner_name,
        coalesce(organization_properties.account_owner_email_alias, '') as account_owner_email_alias,
        coalesce(organization_properties.account_owner_region, '') as account_owner_region,
        coalesce(organization_properties.count_invoices_gp_outstanding, 0) as count_invoices_gp_outstanding,
        coalesce(organization_properties.count_invoices_gp_pending, 0) as count_invoices_gp_pending,
        coalesce(organization_properties.count_invoices_eor_outstanding, 0) as count_invoices_eor_outstanding,
        coalesce(organization_properties.count_invoices_ic_pending, 0) as count_invoices_ic_pending,
        coalesce(organization_properties.count_invoices_peo_outstanding, 0) as count_invoices_peo_outstanding,
        coalesce(organization_properties.count_invoices_usp_outstanding, 0) as count_invoices_usp_outstanding,
        coalesce(organization_properties.total_amount_usd_invoices_usp_outstanding, 0) as total_amount_usd_invoices_usp_outstanding,
        coalesce(organization_properties.has_ic_invoice_outstanding_5d_plus, 0) as has_ic_invoice_outstanding_5d_plus,
        coalesce(organization_properties.has_gp_invoice_outstanding_3d_plus, 0) as has_gp_invoice_outstanding_3d_plus,
        coalesce(organization_properties.has_gp_invoice_pending_2d_plus, 0) as has_gp_invoice_pending_2d_plus,
        coalesce(organization_properties.has_ic_invoice_pending_2d_plus, 0) as has_ic_invoice_pending_2d_plus,
        coalesce(organization_properties.has_peo_invoice_outstanding_3d_plus, 0) as has_peo_invoice_outstanding_3d_plus,
        coalesce(organization_properties.has_usp_invoice_outstanding_3d_plus, 0) as has_usp_invoice_outstanding_3d_plus,
        coalesce(organization_properties.survey_submission_list, '') as survey_submission_list,
        coalesce(organization_properties.product_of_interest_list, '') as product_of_interest_list,
        coalesce(organization_properties.eor_hiring_objectives_list, '') as eor_hiring_objectives_list,
        coalesce(organization_properties.active_eor_country_list, '') as active_eor_country_list,
        coalesce(organization_properties.active_ic_country_list, '') as active_ic_country_list,
        coalesce(organization_properties.active_gp_country_list, '') as active_gp_country_list,
        coalesce(organization_properties.active_immigration_country_list, '') as active_immigration_country_list,
        coalesce(organization_properties.legal_entity_country_list, '') as legal_entity_country_list,
        coalesce(organization_properties.recommended_product_list_1, '') as recommended_product_list_1,
        coalesce(organization_properties.recommended_product_list_2, '') as recommended_product_list_2,
        coalesce(organization_properties.recommended_product_list_3, '') as recommended_product_list_3,
        coalesce(user_contracts.num_active_contracts, 0) as num_active_contracts,
        coalesce(organization_properties.has_had_timeoff_request, false) as has_had_timeoff_request,
        coalesce(organization_properties.has_used_workflows, false) as has_used_workflows,
        coalesce(organization_properties.deel_hr_enabled, false) as deel_hr_enabled,
        coalesce(organization_properties.is_deel_engage_enabled, false) as is_deel_engage_enabled,
        coalesce(organization_properties.is_usp_enabled, false) as has_usp_enabled,
        coalesce(organization_properties.has_active_eor, false) as has_active_eor,
        coalesce(organization_properties.has_active_ic, false) as has_active_ic,
        coalesce(organization_properties.has_active_gp, false) as has_active_gp,
        coalesce(organization_properties.has_active_shield, false) as has_active_shield,
        coalesce(organization_properties.has_active_peo, false) as has_active_peo,
        coalesce(organization_properties.has_active_immigration, false) as has_active_immigration,
        coalesce(organization_properties.has_hourly_compensated_worker, false) as has_hourly_compensated_worker,
        coalesce(organization_properties.healthcare_benefit_available_country_list, '')    as healthcare_benefit_available_country_list,
        coalesce(organization_properties.life_insurance_benefit_available_country_list, '') as life_insurance_benefit_available_country_list,
        coalesce(organization_properties.pension_benefit_available_country_list, '')        as pension_benefit_available_country_list,
        coalesce(organization_properties.meal_voucher_benefit_available_country_list, '')   as meal_voucher_benefit_available_country_list,
        coalesce(organization_properties.fertility_benefit_available_country_list, '')      as fertility_benefit_available_country_list,
        coalesce(organization_properties.mental_health_benefit_available_country_list, '')  as mental_health_benefit_available_country_list,
        coalesce(organization_properties.healthcare_benefit_mandatory_country_list, '')     as healthcare_benefit_mandatory_country_list,
        coalesce(organization_properties.life_insurance_benefit_mandatory_country_list, '') as life_insurance_benefit_mandatory_country_list,
        coalesce(organization_properties.pension_benefit_mandatory_country_list, '')        as pension_benefit_mandatory_country_list,
        coalesce(organization_properties.meal_voucher_benefit_mandatory_country_list, '')   as meal_voucher_benefit_mandatory_country_list,
        coalesce(organization_properties.fertility_benefit_mandatory_country_list, '')      as fertility_benefit_mandatory_country_list,
        coalesce(organization_properties.mental_health_benefit_mandatory_country_list, '')  as mental_health_benefit_mandatory_country_list,
        coalesce(organization_properties.is_in_onboarding, false) as is_in_onboarding,
        coalesce(organization_properties.is_churned, false) as is_churned,
        coalesce(organization_properties.has_active_integration, false) as has_active_integration,
        coalesce(organization_properties.has_paid_invoice, false) as has_paid_invoice,
        coalesce(organization_properties.has_embedded_payroll_enabled, false) as has_embedded_payroll_enabled,
        coalesce(organization_properties.is_scale_control_group, false) as is_scale_control_group,
        coalesce(organization_properties.is_golden_organization, false) as is_golden_organization,
        coalesce(organization_properties.is_whitelabel_enabled, false) as is_whitelabel_enabled,
        coalesce(organization_properties.is_deel_it_enabled, false) as is_deel_it_enabled,
        organization_properties.first_contract_start_date as first_contract_start_date,
        organization_properties.first_shield_contractor_start_date as first_shield_contractor_start_date,
        organization_properties.dhr_setup_date as dhr_setup_date,
        organization_properties.dhr_aha_date as dhr_aha_date,
        organization_properties.dhr_habit_date as dhr_habit_date,
        organization_properties.onboarding_completed_at,
        coalesce(profiles.profile_id = organization_properties.poc_profile_id, false) as is_main_poc,
        roles.profile_id is not null
        or is_main_poc as is_poc
    from
        profiles
        left join roles
            on profiles.profile_id = roles.profile_id
        left join organization_properties
            on
                roles.organization_id = organization_properties.organization_id
                and roles.role = 'ORGANIZATION_ADMIN'
        left join user_contracts
            on profiles.profile_id = user_contracts.contractor_profile_id
    where
        organization_properties.organization_id is not null
        or user_contracts.contractor_profile_id is not null
),

-- Add a unique key based on the grain of the table, and a massive hash of all properties' values for the new entry
with_keys as (
    select
        {{ dbt_utils.generate_surrogate_key([
            'user_id',
            'profile_id',
            'organization_id'
        ]) }} as user_profile_organization_key,
        {{ dbt_utils.generate_surrogate_key(properties) }} as properties_key,
        *
    from users_all_orgs
),

{% if is_incremental() %}
-- Collect users that have already exist on Braze, possibly with other organizations
    existing_users as (
        select distinct user_id
        from {{ this }}
    ),
{% endif %}

-- Compare all newly extracted values (in with_keys) to the last version of the table (old). For all properties X that
-- have changed (including newly tracked ones that didn't exist in old), we set a boolean value X_changed, to be used
-- for building the JSON in the next step (in braze_users). We update the 'updated_at' field only for users whose
-- properties have changed since the last sync

-- change_type is set to 'New User' when the user did not exist in old; 'New Organization' if the user existed but not
-- the organization being sent, and 'New Property Values' if at least one property has changed
final as (
    {% if is_incremental() %}
        select
            with_keys.*,
            case
                when existing_users.user_id is null then 'New User'
                when old.properties_key is null then 'New Organization'
                when with_keys.properties_key != old.properties_key then 'New Property Values'
            end as change_type,
            {% for property in properties %}
                {% if property in old_column_names %}
                    with_keys.{{ property }} != old.{{ property }}
                    or (old.{{ property }} is null and with_keys.{{ property }} is not null)
                {% else %}
                    true
                {% endif %} as {{ property }}_changed,
            {% endfor %}
            case
                when
                    with_keys.properties_key != old.properties_key
                    or old.properties_key is null
                    then current_timestamp
                else old.updated_at
            end as updated_at
        from
            with_keys
            left join {{ this }} as old
                on with_keys.user_profile_organization_key = old.user_profile_organization_key
            left join existing_users
                on with_keys.user_id = existing_users.user_id

    {% else %}
        select
            *,
            'New User' as change_type,
            {% for property in properties %}
                false as {{ property }}_changed,
            {% endfor %}
            current_timestamp as updated_at
        from
            with_keys
    {% endif %}
)

select * from final
