-- stg_deel_employment__payout_packages.sql

{{
  config(
    materialized = 'view',
    schema = 'deel_employment',
    tags = ['hourly']
  )
}}

with test_packages as (
    select id
    from {{ source('deel_employment_stream', 'payout_packages') }}
    where
        -- penny tests are real tests for PARALLEL payroll cycles and should be kept
        name not ilike '%penny%'
        and name ilike '%test%'
),

final as (
    select
        -- IDs
        pp.id as payout_package_id,
        pp.payroll_event_id,
        pp.legal_entity_id,
        pp.s3_file_id,

        -- Strings
        pp.original_file_s3_key,
        pp.name,
        pp.legal_entity_name,
        pp.country,
        pp.currency,
        pp.payout_type::text as payout_type,
        pp.status,
        {{ fivetran_estuary_variant_mapping('creation_reasons') }}::text as creation_reasons,
        pp.creation_reasons_description,
        pp.payer_type::text as payer_type,
        pp.informational_status::text as informational_status,

        -- Numerics
        pp.number_of_payout_requests,
        try_to_number(pp.amount::varchar) as amount,

        -- Booleans
        pp.is_completed,
        (pp.name ilike '%OCP%')::boolean as is_ocp,
        pp.has_been_updated,
        pp.automated_flow as is_automated_flow,
        pp.creation_reasons is not null or pp.name ilike '%-manual%' as is_manual_payout_package,
        pp.is_concerned_by_fx_contracts,

        -- Dates
        pp.due_date,

        -- Timestamps
        pp.created_at::timestamp_ntz as created_at,
        pp.updated_at::timestamp_ntz as updated_at,
        pp.deleted_at::timestamp_ntz as deleted_at

        -- Semi-structured data

    from {{ source('deel_employment_stream', 'payout_packages') }} as pp
        left join test_packages as test
            on pp.id = test.id
    where
        pp."_meta/op" != 'd'
        and {{ filter_out_test_entity_id('pp.legal_entity_id') }}
        and test.id is null
)

select *
from final
