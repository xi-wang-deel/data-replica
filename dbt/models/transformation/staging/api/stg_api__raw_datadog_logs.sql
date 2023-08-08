-- stg_api__raw_datadog_logs.sql

{{
  config(
    materialized = 'incremental',
    schema = 'api',
    tags = ['hourly'],
    unique_key = 'request_id',
    on_schema_change = 'sync_all_columns',
  )
}}

with clean_logs as (
    select
        parse_json(replace(request, ': None', ': null')) as request,
        parse_json(replace(response, ': None', ': null')) as response,
        created_on
    from {{ source('api','raw_datadog_logs') }}
    {% if is_incremental() %}
    where created_on > (select max(record_synced_on) from {{ this }})
    {% endif %}
),

final as (
    select
        -- IDs
        request['extApiReqId']::string as request_id,
        request['customerId']::string as user_id,
        request['reqHeaders']['x-deel-org-id']::string as organization_id,
        request['reqHeaders']['x-deel-profile-id']::string as profile_id,
        request['reqHeaders']['x-client-id']::string as oauth_client_id,
        response['body']['data']['id']::string as resource_id,

        -- Strings
        request['baseUrl']::string as base_url,
        request['endPoint']::string as raw_endpoint,
        lower(request['method'])::string as method,
        case
            when contains(request['endPoint'], 'eor')
                then 'eor'
            when contains(request['endPoint'], 'tasks')
                then 'tasks'
            when contains(request['endPoint'], 'timesheets')
                then 'timesheets'
            when contains(request['endPoint'], 'milestones')
                then 'milestones'
            when contains(request['endPoint'], 'off-cycle-payments')
                then 'off-cycle-payments'
            when contains(request['endPoint'], 'time-offs')
                then 'time-offs'
            when contains(request['endPoint'], 'invoice-adjustments')
                then 'invoice-adjustments'
            when contains(request['endPoint'], 'legal-entities')
            or contains(request['endPoint'], 'organizations')
            or contains(request['endPoint'], 'teams')
                then 'organizations'
            when contains(request['endPoint'], 'lookups')
                then 'lookups'
            when contains(request['endPoint'], 'webhooks')
                then 'webhooks'
            -- contracts or contract_templates
            when contains(request['endPoint'], 'contract')
                then 'contracts'
        end as resource,

        -- Numerics
        response['status'] as status_code,
        iff(response['status'] in ('201', '200'), request['body']['data']['amount'], null)::float as resource_amount,

        -- Booleans
        iff(response['status'] in ('201', '200'), true, false) as is_success,

        -- Timestamps
        request['reqHeaders']['x-request-utc']::timestamp as requested_at,
        response['resHeaders']['x-response-utc']::timestamp as response_at,
        created_on as record_synced_on

    from clean_logs
    qualify row_number() over (partition by request_id order by created_on desc) = 1
)

select *
from final
