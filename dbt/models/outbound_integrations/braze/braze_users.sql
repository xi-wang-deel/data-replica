-- braze_users.sql

{{ config(
    materialized = 'incremental',
    transient = false,
    database = env_var('SNOWFLAKE_OUTBOUND_INTEGRATIONS_DB'),
    schema = 'braze_cloud_ingestion',
    tags = ['daily']
) }}

{% set profile_properties = [
    'first_name', 'last_name', 'role', 'profile_type', 'is_eligible_for_advance',
    'num_active_contracts', 'profile_country', 'job_title', 'is_employee', 'department', 'hire_date',
     'city', 'management_level', 'mql_date', 'has_open_opportunity'] %}

{% set organization_properties = [
    'salesforce_account_name', 'company_size',  'company_segment', 'account_csm_segment', 'csm_name',
    'csm_email_alias', 'csm_calendar_link', 'account_owner_name', 'account_owner_email_alias', 'onboarding_journey_types', 'active_eor_country_list', 'active_ic_country_list',
    'active_gp_country_list', 'active_immigration_country_list', 'has_had_timeoff_request', 'has_used_workflows', 'deel_hr_enabled', 'has_active_eor',
    'is_main_poc', 'has_active_ic', 'has_active_immigration', 'has_paid_invoice', 'is_scale_control_group', 'has_multiple_entities',
    'account_company_hq_country_name', 'survey_submission_list', 'product_of_interest_list', 'has_embedded_payroll_enabled',
    'has_active_gp', 'has_active_shield', 'has_active_peo', 'current_accounting_software', 'current_hris',
    'current_contractor_eor_provider', 'current_domestic_payroll_provider', 'is_in_onboarding',
    'eor_hiring_objectives_list', 'is_churned', 'industry', 'dhr_setup_date', 'dhr_aha_date', 'dhr_habit_date', 'count_invoices_gp_outstanding',
    'count_invoices_gp_pending', 'count_invoices_eor_outstanding',  'count_invoices_ic_pending', 'count_invoices_peo_outstanding', 'is_deel_engage_enabled', 'has_usp_enabled', 'is_golden_organization', 'has_hourly_compensated_worker',
    'count_invoices_usp_outstanding', 'total_amount_usd_invoices_usp_outstanding', 'has_ic_invoice_outstanding_5d_plus', 'has_gp_invoice_outstanding_3d_plus',
    'has_gp_invoice_pending_2d_plus', 'has_ic_invoice_pending_2d_plus', 'has_peo_invoice_outstanding_3d_plus', 'has_usp_invoice_outstanding_3d_plus','kyc','tax_residence_country',
    'onboarding_completed_at', 'legal_entity_country_list', 'is_whitelabel_enabled', 'is_deel_it_enabled', 'recommended_product_list_3',
    'recommended_product_list_2', 'recommended_product_list_1', 'has_active_integration', 'account_owner_region', 'healthcare_benefit_available_country_list',
    'life_insurance_benefit_available_country_list', 'pension_benefit_available_country_list', 'meal_voucher_benefit_available_country_list', 'fertility_benefit_available_country_list',
    'mental_health_benefit_available_country_list', 'healthcare_benefit_mandatory_country_list', 'life_insurance_benefit_mandatory_country_list', 'pension_benefit_mandatory_country_list',
    'meal_voucher_benefit_mandatory_country_list', 'fertility_benefit_mandatory_country_list', 'mental_health_benefit_mandatory_country_list', 'has_active_contract'] %}

{% set organization_time_properties = ['first_contract_start_date', 'first_shield_contractor_start_date'] %}

-- Get all rows for the last updated_at timestamp; those are the updated user+org combos we should send to Braze
with users_organizations as (
    select *
    from {{ ref('braze_users_organizations') }}
    where
        updated_at is not null
        and user_id is not null
        and email not like '%_archived'
    qualify rank() over (order by updated_at desc) = 1
),

-- For new users, grab add all their properties to add to the payload JSON. Technically, all these users properties have
-- changed (the user didn't exist before)
new_users as (
    select
        user_id,
        email,
        profile_id,
        case
            when is_poc
                then organization_id
        end as organization_id,
        {% for property in profile_properties %}
            {{ property }},
        {% endfor %}
        {% for property in organization_properties %}
            case
                when is_poc
                    then {{ property }}
            end as {{ property }},
        {% endfor %}
        {% for property in organization_time_properties %}
            case
                when is_poc
                    then
                        object_construct(
                            '$time',
                            {{ property }}
                        )
            end as {{ property }}
            {% if not loop.last %}
                ,
            {% endif %}
        {% endfor %}
    from users_organizations
    where change_type = 'New User'
),

-- For all changed users, we loop through all their properties, and add their new values for any that have changed
-- (unchanged properties will have NULL values, which means they will not be included in the 'properties' object in the
-- final step)
changed_users as (
    select
        user_id,
        email,
        profile_id,
        change_type,
        case
            when is_poc
                then organization_id
        end as organization_id,
        {% for property in profile_properties %}
            case
                when {{ property }}_changed
                    then {{ property }}
            end as {{ property }},
        {% endfor %}
        {% for property in organization_properties %}
            case
                when
                    {{ property }}_changed and is_poc
                    then {{ property }}
            end as {{ property }},
        {% endfor %}
        {% for property in organization_time_properties %}
            case
                when is_poc
                    then
                        object_construct(
                            '$time',
                            {{ property }}
                        )
            end as {{ property }}
            {% if not loop.last %}
                ,
            {% endif %}
        {% endfor %}
    from users_organizations
    where change_type in ('New Organization', 'New Property Values')
),

new_users_aggregated as (
    select
        user_id::varchar as external_id,
        email,
        to_json(
            object_construct(
                'profile_orgs',
                array_agg(
                    object_delete(object_construct(*), 'USER_ID', 'EMAIL')
                )
            )
        ) as payload
    from new_users
    group by 1, 2
),

changed_orgs_aggregated as (
    select
        user_id::varchar as external_id,
        email,
        to_json(
            object_construct(
                '_merge_objects', 'true',
                'profile_orgs',
                object_construct(
                    '$update',
                    array_agg(
                        object_construct(
                            '$identifier_key', 'PROFILE_ID',
                            '$identifier_value', profile_id,
                            '$new_object',
                            object_delete(object_construct(*), 'CHANGE_TYPE', 'PROFILE_ID', 'USER_ID', 'EMAIL')
                        )
                    )
                )
            )
        ) as payload
    from changed_users
    where change_type = 'New Property Values'
    group by 1, 2
),

new_orgs_aggregated as (
    select
        user_id::varchar as external_id,
        email,
        to_json(
            object_construct(
                '_merge_objects', 'true',
                'profile_orgs',
                object_construct(
                    '$add',
                    array_agg(
                        object_delete(object_construct(*), 'CHANGE_TYPE', 'USER_ID', 'EMAIL')
                    )
                )
            )
        ) as payload
    from changed_users
    where change_type = 'New Organization'
    group by 1, 2
),

unioned as (
    select * from new_users_aggregated
    union distinct
    select * from changed_orgs_aggregated
    union distinct
    select * from new_orgs_aggregated
),

final as (
    select
        *,
        current_timestamp as updated_at
    from unioned
)

select * from final
