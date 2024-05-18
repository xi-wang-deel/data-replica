-- int_datadog_external_api_logs.sql

{{
  config(
    materialized = 'table',
    unique_key = 'request_id',
    schema = 'deel_api',
    tags = ['bi_daily']
  )
}}

-- has data from 2022-10-31 to 2022-12-08
with old_logs as (

    select
        *,
        null as worker_id,  -- no worker_id info
        null as hris_profile_id,
        'v1' as api_version, -- only v1 exists
        null as is_contract_terminated,
        null as is_employee_cost_calculator
    from {{ ref('stg_data_dog__external_api_logs') }}
    where {{ filter_out_test_org_id('organization_id') }}

),

new_logs as (

    select
        *,
        regexp_substr(raw_endpoint, '\/workers\/([^\/]+)', 1, 1, 'i', 1) as worker_id,
        regexp_substr(raw_endpoint, '/contracts/([^/?%&@=_]+)', 1, 1, 'e') as contract_oid,
        regexp_substr(raw_endpoint, '\/(v[1-9])', 1, 1, 'i', 1) as api_version,

        -- hris_profile_id must be <=6 if integer, or 36 chars if string
        regexp_substr(raw_endpoint, '/people/([a-zA-Z0-9\-]+)', 1, 1, 'e') as raw_hris_profile_id,
        case
            when
                length(raw_hris_profile_id) between 1 and 6 and regexp_like(raw_hris_profile_id, '^[0-9]+$')
                or length(raw_hris_profile_id) = 36 and regexp_like(raw_hris_profile_id, '^[a-zA-Z0-9\-]+$') then raw_hris_profile_id
        end as hris_profile_id,

        case
            when resource = 'internal' then 'internal'
            when oauth_client_id is null then 'direct'
            when oauth_client_id is not null then 'indirect'
        end as request_type,

        iff(raw_endpoint in ('/rest/v1/contracts', '/rest/v2/contracts') and is_success = true and method = 'post', true, null)
            as is_contract_created,
        iff(contains(raw_endpoint, 'terminations') and is_success = true and method = 'post', true, null) as is_contract_terminated,
        iff(contains(raw_endpoint, 'employment_cost') and is_success = true and method = 'post', true, null) as is_employee_cost_calculator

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
        contract_oid,
        hris_profile_id,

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
        is_contract_created,
        is_contract_terminated,
        is_employee_cost_calculator,

        -- Timestamps
        requested_at,
        response_at

    from old_logs
    union all
    select
        -- IDs
        request_id,
        user_id,
        organization_id,
        profile_id,
        oauth_client_id,
        resource_id,
        worker_id,
        contract_oid,
        hris_profile_id,

        -- Strings
        {{ nullify('base_url') }} as base_url,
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
        is_contract_created,
        is_contract_terminated,
        is_employee_cost_calculator,

        -- Timestamps
        requested_at,
        response_at

    from new_logs

)

select * from final
