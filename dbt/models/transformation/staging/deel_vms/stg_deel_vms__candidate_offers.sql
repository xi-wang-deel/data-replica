-- stg_deel_vms__candidate_offers.sql

{{
  config(
    materialized = 'view',
    schema = 'deel_vms',
    tags = ['hourly']
  )
}}

with final as (
    select
        -- IDs
        id as candidate_offer_id,
        candidate_id,
        public_id,
        created_by as created_by_id,
        updated_by as updated_by_id,
        country as country_id,

        -- Strings
        contract_type,
        contract_length_type,
        employment_type,
        job_title,
        work_mode,
        response_note,
        note,
        rate_currency,
        rate_scale,
        fee_currency,
        fee_condition,

        -- Numerics
        rate,
        fee_amount,
        fee_delay,
        hours_per_month,

        -- Timestamps
        approved_at,
        rejected_at,
        start_date,
        end_date,
        created_at,
        updated_at

    from
        {{ source('deel_vms', 'candidate_offers') }}
    where
        _fivetran_deleted = false
)

select *
from final
