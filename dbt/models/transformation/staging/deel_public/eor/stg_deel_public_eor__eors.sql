-- stg_deel_public_eor__eors.sql

{{
  config(
    materialized = 'view',
    schema = 'deel_public',
    tags = ['hourly']
  )
}}

with final as (
    select
        -- IDs
        id as eor_id,
        userid as profile_id,
        teamid as team_id,
        eortaxdataid as eor_taxdata_id,
        healthproviderid as last_health_provider_id,
        icpid as icp_id,
        legalentityid as legal_entity_id,
        billinglegalentityid as billing_legal_entity_id,

        -- Strings
        internal_name,
        country,
        try_to_number(managementcommission::varchar) as original_eor_management_commission,
        quotecurrency as quote_currency,
        firstpayrolllock as first_payroll_lock,
        secondpayrolllock as second_payroll_lock,
        firstpayrollend as first_payroll_end,
        payrollcycletype as payroll_cycle_type,
        signatory_position,
        sample_ea_file_name,
        healthinsurance_old as health_insurance_status,
        paydaytype as pay_day_type,
        null::number as one_off_payment_buffer,

        -- Numerics
        odp_payroll_processing_sla,
        odp_payment_processing_sla,
        odp_payment_settlement_sla,

        -- Booleans
        isdeel as is_deel,
        enabled as is_enabled,
        null::varchar as has_health_insurance,
        workvisa as has_work_visa,
        depositaccrualenabled as is_deposit_accrual_enabled,
        isaffiliate as is_affiliate,
        internal as is_internal,
        isinvoicebreakdownenabled as is_invoice_breakdown_enabled,
        is_countersign_enabled,
        is_auto_quote_validation_enabled,
        isdeel = true or isaffiliate = true as is_deel_or_affiliate,
        is_employee_agreement_countersign_enabled,

        -- Dates
        paymentdueday as payment_due_day,
        payday as pay_day,

        -- Timestamps
        auto_quote_validation_enabled_at::timestamp_tz as auto_quote_validation_enabled_at,

        "_meta/op" = 'd' as _fivetran_deleted,
        _record_merged_at::timestamp_tz as _fivetran_synced
    from {{ source('deel_public_stream', 'eors') }}
    where
        "_meta/op" != 'd'
)

select *
from final
