-- fact_api_requests

{{ config(
    materialized = 'incremental',
    transient = false,
    incremental_strategy='delete+insert',
    unique_key=['request_id'],
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'connectivity',
    tags = ['bi_daily']
) }}


with final as (

    select
        request_id,
        organization_id,
        user_id,
        profile_id,
        contract_oid,
        hris_profile_id,
        oauth_client_id,
        resource_id,
        worker_id,

        resource,
        method,
        api_version,
        api_service,
        request_type,
        contract_type_main,
        case
            when status_code like '2%' then '2xx'
            when status_code like '4%' then '4xx'
            when status_code like '5%' then '5xx'
        end as status_code_category,
        base_url as api_base_url,
        raw_endpoint as api_endpoint,

        status_code,

        is_success,
        is_contract_created,
        is_contract_terminated,
        is_employee_cost_calculator,
        is_adjustment,

        requested_at,
        response_at,
        {{ dbt.current_timestamp() }} as dbt_processed_at

    from {{ ref('int_api_logs_unioned') }}

    {% if is_incremental() %}
        where requested_at >= (select dateadd(day, -1, max(requested_at)::date) from {{ this }})
    {% endif %}

)

select * from final
