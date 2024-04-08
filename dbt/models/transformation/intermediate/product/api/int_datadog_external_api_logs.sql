-- int_datadog_external_api_logs.sql

{{
  config(
    materialized = 'table',
    unique_key = 'request_id',
    schema = 'product',
    tags = ['bi_daily']
  )
}}

-- has data from 2022-10-31 to 2022-12-08
with old_logs as (

    select
        *,
        null as worker_id,  -- no worker_id info
        'v1' as api_version, -- only v1 exists
        case
            when resource = 'internal' then 'internal'
            when oauth_client_id is null then 'direct'
            when oauth_client_id is not null then 'indirect'
        end as request_type
    from {{ ref('stg_data_dog__external_api_logs') }}
    where
        requested_at >= '2022-11-01'
        and {{ filter_out_test_org_id('organization_id') }}

),

new_logs as (

    select
        *,
        regexp_substr(raw_endpoint, '\/workers\/([^\/]+)', 1, 1, 'i', 1) as worker_id,
        regexp_substr(raw_endpoint, '\/(v[1-9])', 1, 1, 'i', 1) as api_version,
        case
            when resource = 'internal' then 'internal'
            when oauth_client_id is null then 'direct'
            when oauth_client_id is not null then 'indirect'
        end as request_type
    from {{ ref('stg_api__raw_datadog_logs') }}
    where
        {{ filter_out_test_org_id('organization_id') }}
        and try_to_number(organization_id) is not null  -- has 4 ids as NaN, filtering them out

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
        worker_id,

        -- Strings
        base_url,
        raw_endpoint,
        method,
        resource,
        api_version,
        request_type,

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
        worker_id,

        -- Strings
        base_url,
        raw_endpoint,
        method,
        resource,
        api_version,
        request_type,

        -- Numerics
        status_code::number as status_code,
        resource_amount,

        -- Booleans
        is_success,

        -- Timestamps
        requested_at,
        response_at

    from new_logs

)

select * from final
