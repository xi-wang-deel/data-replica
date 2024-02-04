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
            when base_url = '/rest/v1/internal' or contains(raw_endpoint, '/internal/people') then 'internal'
            when base_url = '/rest/v1/managers' or contains(raw_endpoint, 'managers') then 'managers'
            when contains(raw_endpoint, 'invoice-adjustments') then 'invoice-adjustments' -- invoice-adjustments takes precedent as it might overlaps with accounting
            when contains(raw_endpoint, '/rest/v2/adjustments') then 'adjustments'
            when
                base_url in ('/rest/v1/invoices', '/rest/v2/invoices', '/rest/v1/billing', '/rest/v1/payments')
                or contains(raw_endpoint, 'accounting')
                or contains(raw_endpoint, 'billing')
                or contains(raw_endpoint, 'invoices') then 'accounting'
            when
                contains(raw_endpoint, 'time-offs')
                or (contains(raw_endpoint, 'time-offs') and base_url in ('/rest/v1/people', '/rest/v2/people')) then 'time-offs'  -- 'time-offs' priorised over 'people
            when
                base_url in ('/rest/v1/people', '/rest/v2/people')
                or (base_url in ('/rest/v1/people', '/rest/v2/people') and contains(raw_endpoint, 'eor'))
                or contains(raw_endpoint, '/rest/v1/people') then 'people'  -- 'people' priorised over 'eor'

            when base_url = '/rest/v1/engage' or contains(raw_endpoint, '/engage') then 'engage'
            when base_url = '/scim/v2' or contains(raw_endpoint, '/scim/v2') then 'scim'
            when base_url = '/rest/v1/candidates' or contains(raw_endpoint, '/rest/v1/candidates') then 'onboarding'
            when base_url = '/rest/v1/gp/workers' or contains(raw_endpoint, '/gp') then 'gp'
            when contains(raw_endpoint, 'eor') then 'eor'
            when contains(raw_endpoint, 'tasks') then 'tasks'
            when contains(raw_endpoint, 'timesheets') then 'timesheets'
            when contains(raw_endpoint, 'milestones') then 'milestones'
            when contains(raw_endpoint, 'off-cycle-payments') then 'off-cycle-payments'
            when contains(raw_endpoint, 'time-offs') then 'time-offs'
            when contains(raw_endpoint, 'lookups') then 'lookups'
            when contains(raw_endpoint, 'webhooks') then 'webhooks'
            when contains(raw_endpoint, '/rest/v1/departments') then 'hr'
            -- contracts or contract_templates
            when contains(raw_endpoint, 'contract') then 'contracts'
            when raw_endpoint like any ('%legal-entities%', '%organizations%', '%teams%') then 'organizations'
            else 'unknown'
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
