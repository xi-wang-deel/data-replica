-- int_api_logs_unioned.sql

{{
  config(
    materialized = 'incremental',
    transient = false,
    schema = 'connectivity',
    incremental_strategy='delete+insert',
    unique_key=['request_id'],
    tags = ['bi_daily']
  )
}}

with api_logs_unioned as (
-- noqa: disable=all
    {% if not is_incremental() %}
    -- Include old table only in the first run
    select
        * exclude (request, response),
        'external-api' as api_service
    from {{ ref('stg_api__raw_datadog_logs') }}
    union all -- Union only needed on the first run
    {% endif %}

    -- Always include new table
    select
        * exclude (request, response),
        'backend-api' as api_service
    from {{ ref('stg_api__datadog_logs_v2') }}
    {% if is_incremental() %}
        where record_synced_on >= (select max(record_synced_on) - interval '1 hour' from {{ this }})
    {% endif %}

),

api_logs_enriched as ( -- noqa: enable=all

    select
        *,
        regexp_substr(raw_endpoint, '\/workers\/([^\/]+)', 1, 1, 'i', 1) as worker_id,

        case
            when base_url in ('/rest/v1/internal', '/rest/v2/internal') or contains(raw_endpoint, '/internal/') then 'internal'
            when base_url = '/rest/v1/managers' or contains(raw_endpoint, 'managers') then 'managers'
            when contains(raw_endpoint, 'invoice-adjustments') then 'invoice-adjustments' -- invoice-adjustments takes precedent as it might overlaps with accounting
            when contains(raw_endpoint, '/rest/v2/adjustments') then 'adjustments'
            when
                base_url in ('/rest/v1/invoices', '/rest/v2/invoices', '/rest/v1/billing', '/rest/v1/payments', '/rest/v2/payments')
                or contains(raw_endpoint, 'accounting')
                or contains(raw_endpoint, 'billing')
                or contains(raw_endpoint, 'invoices') then 'accounting'
            when
                contains(raw_endpoint, 'time-offs') or base_url in ('/rest/v1/people', '/rest/v2/people', '/rest/v1/time-offs', '/rest/v2/time_offs') then 'time-offs'  -- 'time-offs' is taken over 'people
            when
                base_url in ('/rest/v1/people', '/rest/v2/people')
                or (base_url in ('/rest/v1/people', '/rest/v2/people') and contains(raw_endpoint, 'eor'))
                or contains(raw_endpoint, '/rest/v1/people') then 'people'  -- 'people' prioritised over 'eor'

            when base_url in ('/rest/v1/engage', '/rest/v2/engage') or contains(raw_endpoint, '/engage') then 'engage'
            when base_url = '/scim/v2' or contains(raw_endpoint, '/scim/v2') then 'scim'
            when base_url in ('/rest/v1/candidates', '/rest/v2/candidates') then 'onboarding'
            when base_url = '/rest/v1/gp/workers' or contains(raw_endpoint, '/gp') then 'gp'
            when contains(raw_endpoint, 'eor') then 'eor'
            when contains(raw_endpoint, 'tasks') then 'tasks'
            when contains(raw_endpoint, 'timesheets') then 'timesheets'
            when contains(raw_endpoint, 'milestones') then 'milestones'
            when contains(raw_endpoint, 'off-cycle-payments') then 'off-cycle-payments'
            when contains(raw_endpoint, 'lookups') then 'lookups'
            when contains(raw_endpoint, 'webhooks') then 'webhooks'
            when base_url in ('/rest/v1/departments', '/rest/v2/departments', '/rest/v2/hris') then 'hr'
            -- contracts or contract_templates
            when contains(raw_endpoint, 'contract') then 'contracts'
            when raw_endpoint like any ('%legal-entities%', '%organizations%', '%teams%') then 'organizations'
            when base_url = '/rest/v2/background-checks' then 'background-checks'
            when base_url = '/rest/v2/working-locations' then 'working-locations'
            when base_url = '/rest/v2/equity' then 'equity'
            when base_url = '/rest/v2/reports' then 'reports'
            else 'unknown'
        end as api_resource,

        /* contract_oid exists in various places e.g. in requested/responded data or in the URL endpoint */
        coalesce(
            contract_oid,
            case
                when regexp_substr(raw_endpoint, '/contracts/([^/?%&@=_$*]+)', 1, 1, 'e') in ('timesheets', 'contract') then null
                else regexp_substr(raw_endpoint, '/contracts/([^/?%&@=_$*]+)', 1, 1, 'e')
            end,
            iff(api_resource = 'contracts', resource_id, null)
        ) as contract_oid_filled,

        -- hris_profile_id must be <=6 if integer, or 36 chars if string
        regexp_substr(raw_endpoint, '/people/([a-zA-Z0-9\-]+)', 1, 1, 'e') as raw_hris_profile_id,
        case
            when
                length(raw_hris_profile_id) between 1 and 6 and regexp_like(raw_hris_profile_id, '^[0-9]+$')
                or length(raw_hris_profile_id) = 36 and regexp_like(raw_hris_profile_id, '^[a-zA-Z0-9\-]+$') then raw_hris_profile_id
        end as hris_profile_id,

        case
            when api_resource in ('internal', 'engage') then 'internal'
            when oauth_client_id is null then 'direct'
            when oauth_client_id is not null then 'indirect'
        end as request_type,

        iff(raw_endpoint in ('/rest/v1/contracts', '/rest/v2/contracts') and is_success = true and method = 'post', true, null)
            as is_contract_created,
        iff(contains(raw_endpoint, 'terminations') and is_success = true and method = 'post', true, null) as is_contract_terminated,
        iff(contains(raw_endpoint, 'employment_cost') and is_success = true and method = 'post', true, null) as is_employee_cost_calculator,
        iff((
            (contains(raw_endpoint, 'adjustments') and contract_oid_filled is not null and api_resource = 'contracts') /* adjustments to contracts */
            or raw_endpoint = '/rest/v2/adjustments'  /* other adjustments */
        )
        and is_success = true, true, false) as is_adjustment

    from api_logs_unioned

),

contracts as (

    select
        contract_oid,
        contract_type_main,
        contract_type_group,
        contract_type
    from {{ ref('stg_deel_public__contract') }}

),

final as (

    select
        -- IDs
        api_logs.request_id,
        api_logs.user_id,
        api_logs.organization_id,
        api_logs.profile_id,
        api_logs.oauth_client_id,
        api_logs.resource_id,
        api_logs.worker_id,
        api_logs.contract_oid_filled as contract_oid,
        api_logs.hris_profile_id,

        -- Strings
        api_logs.method,
        api_logs.api_resource as resource,
        api_logs.api_version,
        api_logs.api_service,
        api_logs.request_type,
        api_logs.base_url,
        api_logs.raw_endpoint,
        contracts.contract_type_main,

        -- Numerics
        api_logs.status_code,
        api_logs.resource_amount,
        api_logs.resource_quantity,

        -- Booleans
        api_logs.is_success,
        api_logs.is_contract_created,
        api_logs.is_contract_terminated,
        api_logs.is_employee_cost_calculator,
        api_logs.is_adjustment,

        -- Timestamps
        api_logs.requested_at,
        api_logs.responsed_at as response_at,
        api_logs.record_synced_on

    from api_logs_enriched as api_logs
        left join contracts on api_logs.contract_oid_filled = contracts.contract_oid

)

select *
from final
