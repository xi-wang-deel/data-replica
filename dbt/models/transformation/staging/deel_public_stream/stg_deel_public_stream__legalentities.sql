-- stg_deel_public_stream__legalentities

{{
  config(
    materialized = 'view',
    schema = 'deel_public_stream',
    tags = ['ddd_source', 'estuary_staging']
  )
}}

with final as (
    select
        -- Primary Key
        id as legal_entity_id,

        -- IDs
        hofy_uuid,
        opted_out_vat_id,
        vatid,
        contractor_id,
        vatiderror,
        onboarded_with_existing_payroll_provider,
        taxid,
        user_id,
        netsuite_subsidiary_id,
        creatorid,
        usevatid,
        individualprofileid,
        processing_entity_id,
        public_id,
        isshieldprovider,
        organizationid as organization_id,
        creditsafe_connect_id,
        archiver_id,
        payroll_implementation_tracker_board_id,

        -- Strings
        discovery_sheet_file_link_old,
        industry_name,
        payment_method,
        registration_status,
        entitytype,
        email,
        handover_file_link,
        taxed_as,
        localized_name,
        phone,
        payer,
        legaltype,
        timezone,
        vatcountry,
        gp_service_fee_invoice_currency,
        entity_stamp_file_key,
        naics_code,
        business_type,
        logo_url,
        internal_sic_number,
        name,
        "_meta/op" as meta_op,
        custom_payment_description,
        registrationnumber,
        dnb_duns_number,
        fx_contract_rule,
        entity_stamp_file_name,
        sic_number,
        handover_status,
        handover_outcome,

        -- Numerics
        fx_invoice_basis_points,
        gp_vat_percentage,
        paygroup_invoice_due_days,
        funding_days,
        fx_payout_basis_points,
        variance_tolerance,
        eor_local_payments_percentage,

        -- Booleans
        use_address_as_business_address,
        is_eor_local_payments_enabled,
        isdeelshield,
        is_local_billing_deel_entity,
        is_fer_entity,
        is_gp_expenses_enabled,
        opted_out_registration_number,
        is_draft_old,
        should_run_us_contractors_at_deel,
        should_run_payroll_at_deel,
        embedded_managed_experience_enabled,
        is_aso_enabled,
        useaddressaspostaladdress,
        should_check_payslips_funding,
        is_peo,

        -- Dates

        -- Timestamps

        -- Semi-structured data
        contact_emails,
        postaladdress,
        address,

        product_codes,
        registrationaddress,
        credit_report,

        -- Other
        deletedat,
        archived_at,
        flow_published_at,
        gp_expenses_enabled_at,
        payment_method_updated_at,
        tax_report_setup_generated_at,
        updatedat,
        onboarding_completed_at,
        createdat,
        payer_updated_at

    from {{ source('deel_public_stream', 'legalentities_live') }}
    where meta_op != 'd'
)

select *
from final
