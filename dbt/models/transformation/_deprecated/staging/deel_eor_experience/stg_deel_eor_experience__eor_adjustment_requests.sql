-- stg_deel_eor_experience__eor_adjustment_requests

{{
  config(
    materialized = 'view',
    schema = 'deel_eor_experience',
    tags = ['hourly'],
    enabled = False
  )
}}

with final as (
    select
        -- IDs
        id as adjustment_request_id,
        eorcontractid as eor_contract_id,
        hourlyreportid as hourly_report_id,
        adjusterprofileid as adjuster_profile_id,
        reviewerprofileid as reviewer_profile_id,
        payroll_verification_detail_id,
        expensify_id,
        s3fileid as s3_file_id,
        payrollreportcolumnid as payroll_report_column_id,
        payrolleventid as payroll_event_id,
        recurringadjustmentrequestid as recurring_adjustment_request_id,
        fixed_adjustment_id,
        adjustment_category_id,
        one_off_payment_id,

        -- Strings
        original_currency,
        original_value,
        description,
        adjustertype as adjuster_type,
        status,
        payrolleventreference as payroll_event_reference,
        title,
        payroll_verification_status,
        declinereason as decline_reason,
        -- Numerics
        value::numeric as amount,

        -- Booleans
        isrecurring as is_recurring,
        -- Dates

        -- Timestamps
        reviewedat as reviewed_at,
        createdat as created_at,
        updatedat as updated_at

        -- Semi-structured data

    from {{ source('deel_eor_experience', 'adjustmentrequest') }}
    where
        _fivetran_deleted = false
        and deleted_at is null
)

select *
from final
