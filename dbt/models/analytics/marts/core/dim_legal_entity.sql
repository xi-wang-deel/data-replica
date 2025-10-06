-- dim_legal_entity.sql

{{ config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'core',
    tags = ['postgres_rds_dimensions', 'hourly', 'transform']
) }}


with final as (

    select
        -- IDs
        legal_entity_id,
        legal_entity_uuid,
        organization_id,
        vat_id,
        insurance_buyer_id,
        payroll_implementation_tracker_board_id,
        prism_client_id,

        -- Strings
        legal_entity_name,
        legal_type,
        entity_type,
        registration_number,
        sic_number,
        country_code,
        province,
        city,
        street,
        zip,
        phone_number,
        payment_method,
        credit_score,
        credit_limit_currency,
        postal_address_city,
        postal_address_country,
        postal_address_province,
        postal_address_street,
        postal_address_zip,
        handover_file_link,
        handover_status,
        handover_outcome,
        alviere_status,
        alviere_status_reason,
        registration_status,
        payroll_type,
        industry,
        user_provided_industry,
        industry_category,
        division,
        array_distinct(product_codes) as product_codes,

        -- Numerics
        sequence_number_of_entity_per_org,
        credit_limit,
        insurance_amount,
        /* count of active contracts dimensions */
        count_total_contracts_active,
        count_eor_contracts_active,
        count_milestone_contracts_active,
        count_fixed_contracts_active,
        count_payg_contracts_active,
        count_shielded_contracts_active,
        count_hris_contracts_active,
        count_gp_contracts_active,
        count_peo_contracts_active,
        count_total_contracts_active_w_work_visa,
        count_total_contracts_active_w_premium,
        count_eor_contracts_active_with_mobility,
        count_hourly_eor_contracts_active,
        count_usp_contracts_active,
        count_hris_not_lw_contracts_active,
        alviere_approval_duration_mins,

        -- Booleans
        is_deel_shield,
        was_onboarded_with_existing_payroll_provider,
        is_gp_customer_deliverables_enabled,
        is_gp_expenses_enabled,
        is_gp_plugin_enabled,
        is_missing_information,
        has_org_opted_in_ghq_for_peo,
        is_registration_action_required,
        is_expense_card_enabled,
        has_embedded_managed_experience_enabled,
        has_cor,
        has_mob,
        has_eor,
        has_ic,
        has_eng,
        has_peo,
        has_other,
        has_gp,
        has_it,
        has_usp,
        has_dhr,
        is_entity_management_enabled,
        is_sgp_entity,
        is_paygroup_entity,
        is_sgp_360,
        is_sgp_express,

        -- Timestamps
        gp_plugin_enabled_at,
        created_at,
        updated_at,
        deleted_at,
        archived_at,
        credit_score_created_at,
        credit_score_updated_at,
        gp_customer_deliverables_enabled_at,
        first_gp_cycle_start_date,
        first_gp_regular_cycle_start_date,
        first_eor_cycle_start_date,
        first_eor_regular_cycle_start_date,
        first_peo_cycle_start_date,
        first_peo_regular_cycle_start_date,

        first_eor_msa_signed_at,
        first_peo_csa_signed_at,

        services_selected_timestamp,
        ghq_started_timestamp,
        ghq_submitted_timestamp,
        ru_started_timestamp,
        ru_submitted_timestamp,
        client_added_to_peo_prospect_tracker_timestamp,
        alviere_start_at,
        alviere_updated_at,
        entity_management_enabled_at

    from
        {{ ref('int_legal_entity') }}

)

select *
from final
