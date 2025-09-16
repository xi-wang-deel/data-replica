-- stg_deel_public__advance_eligibility_intervals.sql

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
        id::integer as eligibility_check_id,
        contractor_id::integer as contractor_id,
        last_check_details['checkCriteria']['contract']['id']::string as contract_id,

        -- Strings
        last_check_details['checkCriteria']['contract']['clientName']::string as client_name,
        last_check_details['checkCriteria']['contract']['criteria']['isEligibleType']['currentValue']::string as contract_type,
        last_check_details['checkCriteria']['contract']['criteria']['hasEligibleCycleLength']['currentValue']::string as current_payment_cycle_length,
        last_check_details['checkCriteria']['contract']['criteria']['hasEligibleCycleLength']['maxValue']::string
            as max_payment_cycle_length_threshold,

        -- Numerics
        last_check_details['checkCriteria']['contract']['criteria']['hasPaymentContinuity']['currentValue']['payments']::integer as payments_count,
        last_check_details['checkCriteria']['contract']['criteria']['hasPaymentContinuity']['minValue']['qty']::integer as min_payments_threshold,

        -- Booleans
        last_check_details['checkCriteria']['contract']['criteria']['hasEligibleCycleLength']['result']::boolean as has_eligible_cycle_length,
        last_check_details['checkCriteria']['contract']['criteria']['hasPaymentContinuity']['result']::boolean as has_payment_continuity,
        last_check_details['checkCriteria']['contract']['criteria']['isEligibleType']['result']::boolean as is_eligible_contract_type,
        last_check_details['checkCriteria']['contract']['criteria']['isNotPendingTermination']['result']::boolean as is_not_pending_termination,
        last_check_details['checkCriteria']['contract']['criteria']['organization']['result']::boolean as is_eligible_organization,
        last_check_details['checkCriteria']['contract']['result']::boolean as is_contract_eligible_for_advance,
        last_check_details['checkCriteria']['isKycVerified']['result']::boolean as is_kyc_verified,

        -- Dates

        -- Timestamps
        last_check_details['checkCriteria']['contract']['criteria']['isNotPendingTermination']['currentValue']['endDate']::timestamp_tz
            as contract_end_at,
        created_at::timestamp as created_at,
        validity_start::timestamp as validity_start_at,
        validity_end::timestamp as validity_end_at,
        last_checked_at::timestamp as last_checked_at,
        updated_at::timestamp as updated_at,
        flow_published_at::timestamp as _fivetran_synced,

        -- Semi-structured data
        try_parse_json(last_check_details)::object as last_check_details
    from {{ source('deel_public_stream', 'advance_eligibility_intervals') }}
    where "_meta/op" != 'd'
)

select *
from final
