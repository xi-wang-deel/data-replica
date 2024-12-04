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

eor_contracts as (

    select *
    from {{ ref('int_eor_contracts') }}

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

union_all_signal_results as (
    select *
    from signal_1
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
