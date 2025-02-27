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
        sf_main_poc_id,
        count_eor_contracts_active
    from {{ ref('dim_organization') }}
    where organization_id != 3536 -- filter out internal deel org
),

ic_contracts as (
    select *
    from {{ ref('int_contracts') }}
    where
        contract_type_main = 'ic'
        and contract_type_group in ('fixed', 'payg')
),

eor_contracts as (
    select *
    from {{ ref('int_eor_contracts') }}
),

misclassification_assessments as (
    select *
    from {{ ref('stg_deel_public__worker_misclassification_assessments') }}
    where
        is_ai_answered = false
        and misclassification_assessment_result = 'Employee'
        and assessment_status = 'COMPLETED'
),

amplitude_events as (
    select *
    from {{ ref('int_amplitude_events') }}
    where event_type in ('EOR Cost Calculator - Calculate costs', 'EOR Cost Calculator - Employee Cost Calculated')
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
        m.organization_id,
        'Client got the Employee result from a manual misclassification assessment, but did not create a quote for this worker after 3 days'
            as signal_name,
        {{ dbt_utils.generate_surrogate_key(['signal_name']) }} as signal_id,
        count(distinct eor.hris_profile_id) as unit_ct,
        listagg(distinct eor.hris_profile_id, ', ') as unit_details
    from
        misclassification_assessments as m
        left join eor_contracts as eor
            on
                m.hris_profile_id = eor.hris_profile_id
                and m.created_at < eor.quote_requested_at
    where
        eor.hris_profile_id is null
        and datediff(day, m.created_at, current_date) = 3
    group by 1, 2, 3
),

signal_3 as (
    select
        ic.organization_id,
        'Client has IC with more than 18 months on same contract' as signal_name,
        {{ dbt_utils.generate_surrogate_key(['signal_name']) }} as signal_id,
        count(distinct ic.contract_oid) as unit_ct,
        listagg(distinct ic.contract_oid, ', ') as unit_details
    from
        ic_contracts as ic
        left join organizations as o
            on
                ic.organization_id = o.organization_id
    where
        dateadd(month, 18, ic.start_date) = current_date
        and ic.actual_end_date is null
    group by 1, 2, 3
),

signal_4 as (
    select
        eor.organization_id,
        'Client used the cost calculator but didn’t create a contract within 2 days' as signal_name,
        {{ dbt_utils.generate_surrogate_key(['signal_name']) }} as signal_id,
        count(distinct a.event_uuid) as unit_ct,
        listagg(distinct a.event_uuid, ', ') as unit_details
    from
        amplitude_events as a
        left join eor_contracts as eor
            on
                a.organization_id = eor.organization_id
                and a.event_at < eor.quote_requested_at
    where
        eor.contract_id is null
        and datediff(day, a.event_at, current_date) = 2
    group by 1, 2, 3
),

union_all_signal_results as (
    select * from signal_1

    union all

    select * from signal_2

    union all

    select * from signal_3

    union all

    select * from signal_4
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
