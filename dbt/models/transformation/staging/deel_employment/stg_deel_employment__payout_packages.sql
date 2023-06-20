-- stg_deel_employment__payout_packages.sql

{{
  config(
    materialized = 'view',
    schema = 'deel_employment',
    tags = ['daily'],
    enabled = false
  )
}}

select
    -- IDs
    id::text as payout_package_id,
    payroll_event_id::text as payroll_event_id,
    legal_entity_id::int as legal_entity_id,
    s3_file_id::text as s3_file_id,

    -- Strings
    original_file_s3_key::text as original_file_s3_key,
    name::text as name,
    legal_entity_name::text as legal_entity_name,
    country::text as country,
    currency::text as currency,
    payout_type::text as payout_type,

    -- Numerics
    number_of_payout_requests::int as number_of_payout_requests,
    amount::number(30, 4) as amount,

    -- Booleans
    is_completed::boolean as is_completed,
    (name ilike '%OCP%')::boolean as is_ocp,

    -- Dates
    due_date::date as due_date,

    -- Timestamps
    created_at::timestamp_ntz as created_at,
    updated_at::timestamp_ntz as updated_at,
    deleted_at::timestamp_ntz as deleted_at,
    dbt_updated_at::timestamp_ntz as dbt_updated_at,
    dbt_valid_to::timestamp_ntz as dbt_valid_to,
    dbt_valid_from::timestamp_ntz as dbt_valid_from,

    _fivetran_synced::timestamp_ntz as _fivetran_synced,
    _fivetran_deleted::boolean as _fivetran_deleted

    -- Semi-structured data

from {{ ref('deel_employment__payout_packages_snapshot') }}
{# from {{ active_snapshot('deel_employment__payout_packages_snapshot') }} #}
