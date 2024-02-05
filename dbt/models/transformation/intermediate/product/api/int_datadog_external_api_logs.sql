-- int_datadog_external_api_logs.sql

{{
  config(
    materialized = 'table',
    unique_key = 'request_id',
    schema = 'product',
    tags = ['hourly']
  )
}}

with old_logs as (
    select *
    from {{ ref('stg_data_dog__external_api_logs') }}
    where requested_at >= '2022-11-01'
),

new_logs as (
    select *
    from {{ ref('stg_api__raw_datadog_logs') }}
),

final as (
    select
        -- IDs
        request_id,
        user_id,
        organization_id,
        profile_id,
        oauth_client_id,
        resource_id,

        -- Strings
        base_url,
        raw_endpoint,
        method,
        resource,

        -- Numerics
        status_code,
        resource_amount,

        -- Booleans
        is_success,

        -- Timestamps
        requested_at,
        response_at

    from old_logs
    union
    select
        -- IDs
        request_id,
        user_id,
        organization_id,
        profile_id,
        oauth_client_id,
        resource_id,

        -- Strings
        base_url,
        raw_endpoint,
        method,
        resource,

        -- Numerics
        status_code::number as status_code, -- Todo: Casting this here because the stg file is an incremental model and doesn't allow for casting anymore
        resource_amount,

        -- Booleans
        is_success,

        -- Timestamps
        requested_at,
        response_at

    from new_logs
    where {{ filter_out_test_org_id('organization_id') }}
)

select *
from final
where try_to_number(organization_id) is not null  -- api data has org ids as non-integer, add filter to avoid broken joins downstream
