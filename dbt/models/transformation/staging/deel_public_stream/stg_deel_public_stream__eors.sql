-- stg_deel_public_stream__eors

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
        id as eor_id,

        -- IDs
        local_collection_billing_legal_entity_id,
        auto_quote_validation_enabled_at,
        userid,
        netsuite_subsidiary_id,
        legalentityid,
        eortaxdataid,
        icpid,
        billinglegalentityid,
        public_id,
        teamid,
        is_auto_quote_validation_enabled,
        billinglegalentityprofileid,
        healthproviderid,

        -- Strings
        healthinsurance_old,
        internal_name,
        special_jobs_learn_more_file_name,
        paydaytype,
        monthly_invoice_breakdown_one_line_description,
        signatory_position_sow,
        signature_sow,
        signatory_position,
        quotecurrency,
        "_meta/op" as meta_op,
        payrollcycletype,
        sample_ea_file_key,
        country,
        fee_invoice_breakdown_one_line_description,
        sample_ea_file_name,
        special_jobs_learn_more_file_key,
        signatory_position_ea,
        city_name,
        signature_ea,

        -- Numerics
        odp_payment_processing_sla,
        odp_payroll_processing_sla,
        one_off_post_termination_buffer,
        priority,
        odp_payment_settlement_sla,
        paymentdueday,
        managementcommission,
        payday,
        firstpayrollend,
        secondpayrolllock,
        firstpayrolllock,

        -- Booleans
        enable_special_jobs,
        is_consultant_mode_enabled_old,
        workvisa,
        split_payroll_settings,
        use_legal_name_for_signature,
        isaffiliate,
        enabled,
        internal,
        is_countersign_enabled,
        is_routing_priority,
        depositaccrualenabled,
        is_employee_agreement_countersign_enabled,
        isdeel,
        isinvoicebreakdownenabled,

        -- Dates

        -- Timestamps

        -- Semi-structured data
        disabled_automation_items,


        -- Other
        flow_published_at

    from {{ source('deel_public_stream', 'eors_live') }}
    where "_meta/op" != 'd'
)

select *
from final
