-- stg_data_dog__external_api_logs.sql

{{
  config(
    materialized = 'view',
    schema = 'data_dog',
    tags = ['hourly'],
    enabled = false
  )
}}

-- has data from 2022-10-31 to 2022-12-08
with parsed_prod_logs as (
    select
        data['request']['reqHeaders']['x-request-id']::string as client_request_id,
        data['request']['baseUrl']::string as base_url,
        data['request']['customerId']::string as user_id,
        data['request']['endPoint']::string as raw_endpoint,
        data['request']['method']::string as method,
        data['request']['reqHeaders']['x-deel-org-id']::string as organization_id,
        data['request']['reqHeaders']['x-deel-profile-id']::string as profile_id,
        data['request']['reqHeaders']['x-client-id']::string as oauth_client_id,
        data['request']['body']['data']['amount']::float as resource_amount,
        data['response']['body']['data']['id']::string as resource_id,
        data['response']['status']::number as status_code,
        ts as response_at
    from {{ source('data_dog','external_apis_logs') }}
    where data:stage::string = 'prod'
),

final as (
    select
        -- IDs
        {{ dbt_utils.generate_surrogate_key(['client_request_id', 'response_at']) }} as request_id,
        user_id,
        organization_id,
        profile_id,
        oauth_client_id,
        resource_id,
        regexp_substr(raw_endpoint, '/contracts/([^/?%&@=_]+)', 1, 1, 'e') as contract_oid,

        -- Strings
        {{ nullify('base_url') }} as base_url,
        raw_endpoint,
        lower(method) as method,
        'v1' as api_version, -- only v1 exists
        case
            when contains(raw_endpoint, 'eor')
                then 'eor'
            when contains(raw_endpoint, 'tasks')
                then 'tasks'
            when contains(raw_endpoint, 'timesheets')
                then 'timesheets'
            when contains(raw_endpoint, 'milestones')
                then 'milestones'
            when contains(raw_endpoint, 'off-cycle-payments')
                then 'off-cycle-payments'
            when contains(raw_endpoint, 'time-offs')
                then 'time-offs'
            when contains(raw_endpoint, 'invoice-adjustments')
                then 'invoice-adjustments'
            when
                contains(raw_endpoint, 'legal-entities')
                or contains(raw_endpoint, 'organizations')
                or contains(raw_endpoint, 'teams')
                then 'organizations'
            when contains(raw_endpoint, 'lookups')
                then 'lookups'
            when contains(raw_endpoint, 'webhooks')
                then 'webhooks'
            -- contracts or contract_templates
            when contains(raw_endpoint, 'contract')
                then 'contracts'
        end as resource,
        case
            when resource = 'internal' then 'internal'
            when oauth_client_id is null then 'direct'
            when oauth_client_id is not null then 'indirect'
        end as request_type,

        -- Numerics
        status_code,
        resource_amount,

        -- Booleans
        iff(status_code in ('201', '200'), true, false) as is_success,
        iff(raw_endpoint = '/rest/v1/contracts' and is_success = true and method = 'post', true, null) as is_contract_created,

        -- Timestamps
        --missing requested_at for history
        response_at as requested_at,
        response_at

    from parsed_prod_logs
    where {{ filter_out_test_org_id('organization_id') }}
)

select *
from final
