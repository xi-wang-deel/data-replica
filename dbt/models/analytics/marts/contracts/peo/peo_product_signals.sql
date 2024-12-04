-- peo_product_signals.sql

{{
   config(
    materialized = 'incremental',
    transient = false,
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'peo',
    on_schema_change = 'append_new_columns',
    full_refresh = false,
    tags = ['daily']
    )
}}

with organizations as ( -- get organization and salesforce data
    select
        organization_id,
        name as organization_name,
        account_id as sf_account_id,
        owner_id as sf_owner_user_id,
        is_deel_peo_enabled,
        sf_main_poc_id
    from {{ ref('base_organization') }}
    where organization_id != 3536 -- filter out internal deel org
),

legal_entities as (
    select *
    from {{ ref('int_legal_entity') }}
),

amplitude_events as (
    select
        organization_id,
        event_type,
        event_at::date as event_date
    from
        {{ ref('int_amplitude_events') }}
    where
        organization_id is not null
        and event_type in ('PEO Activation - Add PEO employee', 'PEO Activation - Submit PEO Services')
),

signal_1 as (
    select
        organization_id,
        'Client has created PEO entity but has not submitted Services Selected after 3 days' as signal_name,
        {{ dbt_utils.generate_surrogate_key(['signal_name']) }} as signal_id
    from legal_entities
    where
        client_added_to_peo_prospect_tracker_timestamp is not null
        and services_selected_timestamp is null
        and datediff(day, client_added_to_peo_prospect_tracker_timestamp, current_date) = 3
    group by all
),

signal_2 as (
    select
        organization_id,
        'Client has submitted Services Selected but has not submitted RU after 5 days' as signal_name,
        {{ dbt_utils.generate_surrogate_key(['signal_name']) }} as signal_id
    from legal_entities
    where
        client_added_to_peo_prospect_tracker_timestamp is not null
        and services_selected_timestamp is not null
        and ru_submitted_timestamp is null
        and datediff(day, services_selected_timestamp, current_date) = 5
    group by all
),

signal_3_pre_cte as (
    select
        organization_id,
        event_date,
        boolor_agg(event_type = 'PEO Activation - Add PEO employee') as was_peo_employee_flow_started,
        boolor_agg(event_type = 'PEO Activation - Submit PEO Services') as was_peo_employee_flow_completed
    from
        amplitude_events
    group by 1, 2
),

signal_3 as (
    select
        s.organization_id,
        'Client has shown interested in PEO but has not selected the services' as signal_name,
        {{ dbt_utils.generate_surrogate_key(['signal_name']) }} as signal_id
    from signal_3_pre_cte as s
        left join organizations as o
            on s.organization_id = o.organization_id
    where
        datediff('day', s.event_date, current_date) = 1 -- events created
        and s.was_peo_employee_flow_started = true
        and s.was_peo_employee_flow_completed = false -- filter for orgs where the employee flow was started but not completed on the same day
        and o.is_deel_peo_enabled = false
    group by all
),

union_all_signal_results as (
    select *
    from signal_1

    union all

    select *
    from signal_2

    union all

    select *
    from signal_3
),

final as (
    select
        {{ dbt_utils.generate_surrogate_key(['current_timestamp()', 'o.organization_id', 'a.signal_id']) }} as unique_key,
        a.signal_id,
        o.sf_account_id,
        o.sf_owner_user_id,
        o.sf_main_poc_id,
        o.organization_id,
        o.organization_name,
        a.signal_name,
        'Q' || quarter(current_timestamp()) || ' ' || year(current_timestamp()) as created_quarter,
        'Domestic Payroll/PEO' as recommended_product,
        current_timestamp() as created_at,
        current_timestamp() as updated_at
    from
        union_all_signal_results as a
        inner join organizations as o
            on a.organization_id = o.organization_id

)

select *
from final
