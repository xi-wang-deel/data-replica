-- eor_product_signals.sql

{{ config(
    materialized = 'incremental',
    transient = false,
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'eor',
    on_schema_change = 'append_new_columns',
    full_refresh = false,
    tags = ['daily']
) }}

with organizations as ( -- get organization and salesforce data
    select
        organization_id,
        name as organization_name,
        account_id as sf_account_id,
        owner_id as sf_owner_user_id,
        sf_main_poc_id
    from {{ ref('base_organization') }}
    where organization_id != 3536 -- filter out internal deel org
),

organization_profiles as (

    select *
    from {{ ref('dim_organization_profiles') }}

),

eor_contracts as (

    select *
    from {{ ref('int_eor_contracts') }}

),

amplitude_events as (

    select *
    from {{ ref('int_amplitude_events') }}

),

signal_1 as (
    select
        organization_id,
        'Temporary EOR quote requested while client opens entity' as signal_name,
        {{ dbt_utils.generate_surrogate_key(['signal_name']) }} as signal_id,
        count(distinct eor_contract_id) as unit_ct,
        listagg(distinct contract_oid, ', ') as unit_details
    from eor_contracts
    where
        hiring_objective = 'TEMP_EOR_OPENING_ENTITY'
        and datediff(day, cast(quote_requested_at as date), current_date) = 1
    group by 1, 2, 3
),

signal_2 as (
    select
        o.organization_id,
        'Client used in-app EOR employment cost calculator and do not submit a quote in 5 days' as signal_name,
        {{ dbt_utils.generate_surrogate_key(['signal_name']) }} as signal_id,
        count(distinct q.eor_contract_id) as unit_ct,
        listagg(distinct q.contract_oid, ', ') as unit_details
    from amplitude_events as a
        left join organization_profiles as o
            on a.client_profile_uuid = o.profile_id
        left join eor_contracts as q
            on o.organization_id = q.organization_id
    where
        a.event_type = 'EOR Cost Calculator - Employee Cost Calculated'
        and o.organization_id is not null
    group by 1, 2, 3
    having
        max(q.quote_requested_at) is null -- no quote has been created
        and datediff(day, cast(max(a.event_at) as date), current_date) = 5 -- the calculator was used +5 days ago
        and unit_ct > 0
),

signal_3 as (
    select
        ec.organization_id,
        'Client submits EOR quote and do not accept in 5 days' as signal_name,
        {{ dbt_utils.generate_surrogate_key(['signal_name']) }} as signal_id,
        count(distinct ec.eor_contract_id) as unit_ct,
        listagg(distinct ec.contract_oid, ', ') as unit_details
    from eor_contracts as ec
        left join {{ ref('int_eor_sow') }} as es
            on ec.active_eor_sow_id = es.eor_sow_id
    where
        es.client_signed_at is null
        and datediff(day, cast(ec.quote_requested_at as date), current_date) = 5
    group by 1, 2, 3
),

signal_4 as (
    select
        o.organization_id,
        'Client interacts with in app entity set up touchpoints' as signal_name,
        {{ dbt_utils.generate_surrogate_key(['signal_name']) }} as signal_id,
        count(distinct q.eor_contract_id) as unit_ct,
        listagg(distinct q.contract_oid, ', ') as unit_details
    from amplitude_events as a
        left join organization_profiles as o
            on a.client_profile_uuid = o.profile_id
        left join eor_contracts as q
            on o.organization_id = q.organization_id
    where
        (a.page_path in ('/services/global-expansion', '/global-payroll') or a.page_url = 'https://www.deel.com/es/global-payroll')
        and o.organization_id is not null
        and datediff(day, cast(a.event_at as date), current_date) = 1
    group by 1, 2, 3
    having unit_ct > 0
),

signal_5_pre_cte as (

    select
        organization_id,
        min(activated_at) as first_creation_date
    from {{ ref('int_all_contracts_activity') }}
    where is_active = true
    group by 1

),

signal_5 as (
    select
        c.organization_id,
        'First contract created' as signal_name,
        {{ dbt_utils.generate_surrogate_key(['signal_name']) }} as signal_id,
        count(distinct c.contract_id) as unit_ct,
        listagg(distinct c.contract_oid, ', ') as unit_details
    from {{ ref('int_all_contracts_activity') }} as c
        inner join signal_5_pre_cte as pre
            on
                c.organization_id = pre.organization_id
                and c.activated_at = pre.first_creation_date
    where
        datediff('day', c.activated_at, current_date) = 1
        and c.is_active = true
    group by 1, 2, 3
),

signal_6 as (
    select
        organization_id,
        'Contractor - may become EOR hiring reason' as signal_name,
        {{ dbt_utils.generate_surrogate_key(['signal_name']) }} as signal_id,
        count(distinct contract_id) as unit_ct,
        listagg(distinct contract_oid, ', ') as unit_details
    from {{ ref('int_contracts') }}
    where
        hiring_objective = 'MAY_BE_CONVERTED_TO_EMPLOYEE_IN_FUTURE'
    group by 1, 2, 3
),

signal_7 as (
    select
        o.organization_id,
        'Contractor - moving to EOR with another provider offboarding reason' as signal_name,
        {{ dbt_utils.generate_surrogate_key(['signal_name']) }} as signal_id,
        count(distinct q.eor_contract_id) as unit_ct,
        listagg(distinct q.contract_oid, ', ') as unit_details
    from amplitude_events as a
        left join organization_profiles as o
            on a.client_profile_uuid = o.profile_id
        left join eor_contracts as q
            on o.organization_id = q.organization_id
    where
        a.page_title = 'Contract termination - Moving to EOR with another provider'
        and o.organization_id is not null
        and datediff(day, cast(a.event_at as date), current_date) = 1
    group by 1, 2, 3
    having unit_ct > 0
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

    union all

    select *
    from signal_4

    union all

    select *
    from signal_5

    union all

    select *
    from signal_6

    union all

    select *
    from signal_7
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
        a.unit_ct,
        'Q' || quarter(current_timestamp()) || ' ' || year(current_timestamp()) as created_quarter,
        case -- there is a limit on this field of 10K, so we have a case statement to treat cases over 10K
            when length(a.unit_details) > 10000 then a.unit_ct || ' Contracts Impacted'
            else a.unit_details
        end as unit_details,
        'EOR' as recommended_product,
        current_timestamp() as created_at,
        current_timestamp() as updated_at
    from
        union_all_signal_results as a
        inner join organizations as o
            on a.organization_id = o.organization_id

    {% if var('model_execution') is false %} --noqa

        -- variable used to apply filter functionality, set the variable to TRUE in airflow to run results for an existing quarter
        where date_trunc(day, created_at) not in (select distinct date_trunc(day, created_at) from {{ this }})

    {% endif %}
)

select *
from final
