-- stg_deel_employment__payout_packages.sql

{{
  config(
    materialized = 'view',
    schema = 'deel_employment',
    tags = ['hourly']
  )
}}

with final as (
    select
        -- IDs
        id as payout_package_id,
        payroll_event_id,
        legal_entity_id,
        s3_file_id,

        -- Strings
        original_file_s3_key,
        name,
        legal_entity_name,
        country,
        currency,
        payout_type::text as payout_type,
        status,
        creation_reasons::text as creation_reasons,
        creation_reasons_description,
        payer_type::text as payer_type,
        informational_status::text as informational_status,

        -- Numerics
        number_of_payout_requests,
        amount,

        -- Booleans
        is_completed,
        (name ilike '%OCP%')::boolean as is_ocp,
        has_been_updated,
        automated_flow as is_automated_flow,
        creation_reasons is not null or name ilike '%-manual%' as is_manual_payout_package,
        is_concerned_by_fx_contracts,

        -- Dates
        due_date,

        -- Timestamps
        created_at::timestamp_ntz as created_at,
        updated_at::timestamp_ntz as updated_at,
        deleted_at::timestamp_ntz as deleted_at

        -- Semi-structured data

    from {{ source('deel_employment', 'payout_packages') }}
    where
        _fivetran_deleted = false
        and {{ filter_out_test_entity_id('legal_entity_id') }}
        and name not ilike '% test%'
)

select *
from final
