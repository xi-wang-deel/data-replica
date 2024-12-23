-- stg_api__raw_datadog_logs.sql

{{
  config(
    materialized = 'incremental',
    transient = false,
    incremental_strategy = 'delete+insert',
    unique_key = 'request_id',
    on_schema_change = 'append_new_columns',
    snowflake_warehouse = 'TRANSFORMING_S',
    schema = 'api',
    tags = ['do_not_run'],
  )
}}

-- parsing string as JSON
with logs_parsed as (

    select
        reqid,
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
        coalesce(request['extApiReqId']::string, reqid) as request_id,
        nullif(request['customerId']::string, 'undefined') as user_id,
        coalesce(request['reqHeaders']['x-deel-org-id']::string, request['orgId']::string) as organization_id,
        coalesce(request['reqHeaders']['x-deel-profile-id']::string, request['profileId']::string) as profile_id,
        coalesce(request['reqHeaders']['x-client-id']::string, request['oAuth2ClientId']::string) as oauth_client_id,
        request['body']['data']['contract_id']::string as contract_oid,
        response['body']['data']['id']::string as resource_id,

        -- Strings
        request['endPoint']::string as raw_endpoint,
        coalesce(
            request['baseUrl']::string,  -- when not available, extract it from endpoint
            lower(regexp_substr(split_part(raw_endpoint, '?', 1), '(/[^/]+){1,3}'))
        ) as base_url_extracted,
        {{ nullify('base_url_extracted') }} as base_url,

        lower(request['method'])::string as method,

        coalesce(
            regexp_substr(raw_endpoint, '\/(v[1-9])', 1, 1, 'i', 1),  -- in rare cases, when endpoint doesn't contain version,
            concat('v', request['reqHeaders']['x-api-version']::string), -- extract it from reqHeaders or apiVersion
            concat('v', request['apiVersion']::string)
        ) as api_version,

        -- Numerics
        response['status']::number as status_code,
        try_to_double(request['body']['data']['amount']::string) as resource_amount,
        request['body']['data']['quantity']::float as resource_quantity,

        -- Booleans
        iff(status_code in (201, 200), true, false) as is_success,

        -- Timestamps
        coalesce(request['reqHeaders']['x-request-utc']::timestamp, request['requestDateUtc']::timestamp) as requested_at,
        coalesce(response['resHeaders']['x-response-utc']::timestamp, response['responseDateUtc']::timestamp) as responsed_at,
        created_on as record_synced_on,

        -- Semi-structured
        request,
        response

    from logs_parsed
    where
        try_to_number(organization_id) is not null  /* 5 cases, excluding non-numeric or null id's */
        and request_id is not null /* one row has null */
    qualify row_number() over (partition by request_id order by created_on desc) = 1

)

select * exclude (base_url_extracted)
from final
where
    {{ filter_out_test_org_id('organization_id') }}
    and {{ filter_out_test_profile_id('profile_id') }}
