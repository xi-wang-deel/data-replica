-- stg_api__raw_datadog_logs.sql

{{
  config(
    materialized = 'incremental',
    incremental_strategy = 'delete+insert',
    unique_key = 'request_id',
    on_schema_change = 'append_new_columns',
    snowflake_warehouse = 'TRANSFORMING_S',
    schema = 'api',
    tags = ['bi_daily'],
  )
}}

-- parsing string as JSON
with logs_parsed as (

    select
        parse_json(replace(request, ': None', ': null')) as request,
        parse_json(replace(response, ': None', ': null')) as response,
        created_on
    from {{ source('api','raw_datadog_logs') }}
    {% if is_incremental() %}
        where created_on >= (select max(record_synced_on)::date from {{ this }})
    {% endif %}

),

-- extracting data from JSON to columns
final as (

    select
        -- IDs
        request['extApiReqId']::string as request_id,
        nullif(request['customerId']::string, 'undefined') as user_id,
        request['reqHeaders']['x-deel-org-id']::string as organization_id,
        request['reqHeaders']['x-deel-profile-id']::string as profile_id,
        request['reqHeaders']['x-client-id']::string as oauth_client_id,
        request['body']['data']['contract_id']::string as contract_oid,
        response['body']['data']['id']::string as resource_id,

        -- Strings
        request['baseUrl']::string as base_url_extracted,
        {{ nullify('base_url_extracted') }} as base_url,
        request['endPoint']::string as raw_endpoint,
        lower(request['method'])::string as method,
        regexp_substr(raw_endpoint, '\/(v[1-9])', 1, 1, 'i', 1) as api_version,

        -- Numerics
        response['status']::number as status_code,
        try_to_double(request:body:data:amount::string) as resource_amount,
        request['body']['data']['quantity']::float as resource_quantity,

        -- Booleans
        iff(status_code in (201, 200), true, false) as is_success,

        -- Timestamps
        request['reqHeaders']['x-request-utc']::timestamp as requested_at,
        response['resHeaders']['x-response-utc']::timestamp as responsed_at,
        created_on as record_synced_on,

        -- Semi-structured
        request,
        response

    from logs_parsed
    where
        try_to_number(organization_id) is not null  /* 5 cases, excluding non-numeric or null id's */
        or organization_id is not null
    qualify row_number() over (partition by request_id order by created_on desc) = 1

)

select * exclude (base_url_extracted)
from final
where {{ filter_out_test_org_id('organization_id') }}
