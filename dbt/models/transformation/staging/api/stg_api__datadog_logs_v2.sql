-- stg_api__datadog_logs_v2.sql

{{
  config(
    materialized = 'incremental',
    transient = false,
    incremental_strategy = 'delete+insert',
    unique_key = 'request_id',
    on_schema_change = 'append_new_columns',
    snowflake_warehouse = 'TRANSFORMING_S',
    schema = 'api',
    tags = ['bi_daily'],
  )
}}

with logs as (

    select
        reqid as request_id,
        request,
        response,
        run_timestamp
    from {{ source('api','datadog_logs_v2') }}
    where
        reqid is not null
    {% if is_incremental() %}
      and run_timestamp >= (select max(record_synced_on)::date from {{ this }}) -- noqa
    {% endif %}

),

-- extracting relevant fields from request and response objects
final as (

    select
        -- IDs
        request_id,
        request['customerId']::string as user_id,
        request['orgId']::string as organization_id,
        request['profileId']::string as profile_id,
        request['oAuth2ClientId']::string as oauth_client_id,
        request['body']['data']['contract_id']::string as contract_oid,
        response['body']['data']['id']::string as resource_id,

        -- Strings
        request['endPoint']::string as raw_endpoint,
        lower(regexp_substr(split_part(raw_endpoint, '?', 1), '(/[^/]+){1,3}')) as base_url,
        lower(request['method'])::string as method,
        coalesce(
            concat('v', request['apiVersion']::string), -- in rare cases, when apiVersion not available, extract version from base_url
            replace(regexp_substr(base_url, '/v[0-9]+'), '/', '')
        ) as api_version,

        -- Numerics
        response['status']::number as status_code,
        try_to_double(request['body']['data']['amount']::string) as resource_amount,
        request['body']['data']['quantity']::float as resource_quantity,

        -- Booleans
        iff(status_code in (201, 200), true, false) as is_success,

        -- Timestamps
        request['requestDateUtc']::timestamp as requested_at,
        response['responseDateUtc']::timestamp as responsed_at,
        run_timestamp::timestamp as record_synced_on,

        -- Semi-structured
        request,
        response

    from logs
    where organization_id is not null
    qualify row_number() over (partition by request_id order by requested_at desc) = 1

)

select *
from final
where
    {{ filter_out_test_org_id('organization_id') }}
    and {{ filter_out_test_profile_id('profile_id') }}
