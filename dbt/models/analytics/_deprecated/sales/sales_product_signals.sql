-- sales_product_signals.sql

{{ config(
    materialized = 'incremental',
    transient = false,
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'sales',
    on_schema_change = 'append_new_columns',
    full_refresh = false,
    enabled = false
) }}

-- ----------------------
-- Pull in sources
-- ----------------------

with contracts as ( -- fetch contract data
    select *
    from {{ ref('int_contracts') }}
),

organizations as ( -- get organization and salesforce data
    select
        organization_id,
        name as organization_name,
        account_id as sf_account_id,
        owner_id as sf_owner_user_id,
        sf_main_poc_id
    from {{ ref('dim_organization') }}
    where organization_id != 3536 -- filter out internal deel org
),

-- ----------------------
-- Create transformed bases
-- ----------------------

-- base for active contracts - signals 1,5 and signals 2-3
active_contracts as (
    select *
    from contracts
    where is_active_now = true
),

-- (signal 2-3.i)
ic_contract_job_title as (
    select
        organization_id,
        contract_country as ic_contract_country,
        contract_oid as ic_contract_oid,
        worker_name as ic_contractor_name,
        job_title_id as ic_job_title_id,
        lower(regexp_substr(job_title_name, '\\w+(\\s+\\w+)?')) as clean_ic_job_title_name,
        activated_at as ic_activated_at
    from active_contracts
    where
        contract_type_main = 'ic'
        and not is_shielded
),

-- (signal 2-3.ii)
eor_contract_job_title as (
    select
        organization_id,
        contract_country as eor_contract_country,
        contract_oid as eor_contract_oid,
        worker_name as eor_employee_name,
        job_title_id as eor_job_title_id,
        lower(regexp_substr(job_title_name, '\\w+(\\s+\\w+)?')) as eor_job_title_name,
        activated_at as eor_activated_at
    from active_contracts
    where contract_type in ('eor')
),

-- (signal 4.i)
org_first_ic_contract_per_country as (
    select
        organization_id,
        contract_country as country,
        contract_oid as first_ic_contract_oid,
        worker_name as first_contractor_name,
        concat(contract_country, ': ', first_ic_contract_oid, ', ', first_contractor_name) as country_first_ic_contract_oid_contractor_name,
        created_at as first_ic_created_at,
        actual_end_date as first_ic_completed_at,
        is_shielded as first_ic_is_shielded,
        count(distinct contract_country) over (partition by organization_id) as org_ic_countries
    from contracts
    where
        contract_type_main = 'ic'
        and activated_at is not null
    group by 1, 2, 3, 4, 5, 6, 7, 8
    qualify row_number() over (partition by organization_id, contract_country order by created_at asc) = 1
    order by 1
),


-- ----------------------
-- Create signals
-- ----------------------

-- signal 1
-- IC contract active > 2 years: identifying organizations with at least 1 IC contract that is currently active and has been active for >2 years.
ic_contracts_active_more_2yr as (
    select
        organization_id,
        'IC contract active > 1 year' as signal_name,
        {{ dbt_utils.generate_surrogate_key(['signal_name']) }} as signal_id,
        count(distinct contract_id) as unit_ct,
        listagg(distinct concat(contract_oid, ': ', worker_name), ', ') as unit_details
    from active_contracts
    where
        contract_type_main = 'ic'
        and is_shielded = false
        and datediff('day', activated_at, current_date()) > 365
    group by 1, 2, 3
),

-- signal 2
-- IC-EOR same job title: identifying organizations that have 1 active IC contract and 1 active EOR contract sharing the same title.
ic_eor_active_same_job_title as (
    select
        c.organization_id,
        'IC-EOR same job title' as signal_name,
        {{ dbt_utils.generate_surrogate_key(['signal_name']) }} as signal_id,
        count(*) as unit_ct,
        concat(
            'IC: ', listagg(
                distinct concat(c.ic_contract_oid, ': ', initcap(c.ic_contractor_name)),
                ', '
            ),
            '| EOR: ', listagg(
                distinct concat(e.eor_contract_oid, ': ', initcap(e.eor_employee_name)),
                ', '
            )
        ) as unit_details
    from
        ic_contract_job_title as c
        inner join eor_contract_job_title as e
            on c.organization_id = e.organization_id
    where
        c.ic_job_title_id = e.eor_job_title_id
        or c.clean_ic_job_title_name = e.eor_job_title_name
    group by 1, 2, 3
),

-- signal 3
-- IC-EOR same job title and country: identifying organizations that have 1 active IC contract and 1 active EOR contract sharing the same title in the same contract country.
ic_eor_active_same_job_title_same_country as (
    select
        c.organization_id,
        'IC-EOR same job title and country' as signal_name,
        {{ dbt_utils.generate_surrogate_key(['signal_name']) }} as signal_id,
        count(*) as unit_ct,
        concat(
            'IC: ', listagg(
                distinct concat(c.ic_contract_oid, ': ', initcap(c.ic_contractor_name)),
                ', '
            ),
            '| EOR: ', listagg(
                distinct concat(e.eor_contract_oid, ': ', initcap(e.eor_employee_name)),
                ', '
            )
        ) as unit_details
    from
        ic_contract_job_title as c
        inner join eor_contract_job_title as e
            on
                c.organization_id = e.organization_id
                and c.ic_contract_country = e.eor_contract_country
    where
        c.ic_job_title_id = e.eor_job_title_id
        or c.clean_ic_job_title_name = e.eor_job_title_name
    group by 1
),

-- signal 4
-- Org has expanded last 6 months: identifying organizations that have created at least 1 IC contract in a new country in the last 6 months and the contract is currently active.
org_expansion as (
    select
        organization_id,
        'Org has expanded last 6 months' as signal_name,
        {{ dbt_utils.generate_surrogate_key(['signal_name']) }} as signal_id,
        count(distinct country) as unit_ct,
        listagg(distinct country_first_ic_contract_oid_contractor_name, '; ') as unit_details
    from org_first_ic_contract_per_country
    where
        org_ic_countries > 1
        and first_ic_created_at > current_date() - interval '6 months'
        and first_ic_completed_at is null
        and not first_ic_is_shielded
    group by 1
),

-- signal 5
-- IC contract with PTO: identifying organizations that have at least 1 IC contract that is currently active and uses PTO.
org_has_active_contractor_with_pto as (
    select
        c.organization_id,
        'IC contract with PTO' as signal_name,
        {{ dbt_utils.generate_surrogate_key(['signal_name']) }} as signal_id,
        count(distinct c.contract_id) as unit_ct,
        listagg(distinct concat(c.contract_oid, ': ', c.worker_name), ', ') as unit_details
    from
        active_contracts as c
        inner join {{ ref('stg_deel_public__timeoffs') }} as t
            on c.contract_id = t.contract_id
    where
        c.contract_type_main = 'ic'
        and c.is_shielded = false
    group by 1
),

-- ---------------------
-- Union all signals
-- ---------------------

union_all_signal_results as (
    select *
    from ic_contracts_active_more_2yr

    union all

    select *
    from ic_eor_active_same_job_title

    union all

    select *
    from ic_eor_active_same_job_title_same_country

    union all

    select *
    from org_expansion

    union all

    select *
    from org_has_active_contractor_with_pto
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
        left(coalesce(o.organization_name, ''), 30) || '... ' || left(a.signal_name, 30) || '... ' || created_quarter as referral_name, -- there is a character limit on this field of 80, so we limit it to 78
        a.unit_ct,
        case -- there is a limit on this field of 10K, so we have a case statement to treat cases over 10K
            when length(a.unit_details) > 10000 and a.signal_name = 'Org has expanded last 6 months' then a.unit_ct || ' Countries Impacted'
            when length(a.unit_details) > 10000 then a.unit_ct || ' Contracts Impacted'
            else a.unit_details
        end as unit_details,
        'EOR; Shield' as recommended_product, -- WILL NEED UPDATE - for now only using these products for signals
        current_timestamp() as created_at,
        current_timestamp() as updated_at -- need this field for syncari incremental import
    from
        union_all_signal_results as a
        inner join organizations as o
            on a.organization_id = o.organization_id

    {% if var('model_execution') is false %} --noqa

        -- variable used to apply filter functionality, set the variable to TRUE in airflow to run results for an existing quarter
        where date_trunc(quarter, created_at) not in (select distinct date_trunc(quarter, created_at) from {{ this }})

    {% endif %}
)

select *
from final
