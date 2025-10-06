-- int_peo_contract_changelog.sql

{{
  config(
    materialized = 'table',
    schema = 'contracts',
    tags = ['hourly'],
  )
}}

with

hris_profile_history as (

    select
        c.contract_id,
        nullif(
            trim(
                concat_ws(' ', coalesce(ad.street, ''), coalesce(ad.city, ''), coalesce(ad.zip, ''), coalesce(ad.state, ''), coalesce(ad.country, ''))
            ),
            ''
        ) as address,
        ad.state,
        hris.dbt_updated_at
    from {{ ref('stg_deel_public__contract') }} as c
        left join {{ ref('deel_public__hris_profiles_snapshot') }} as hris
            on c.hris_profile_id = hris.id
        left join {{ ref('stg_deel_public__addresses') }} as ad
            on hris.address_id = ad.address_id
    where c.contract_type = 'peo'

),

final as (

    -- PEO Prism Contract Statuses, First Names, and Last Names
    -- Note: From analysis, PEO Contract data is the best source-of-truth for names. For now, no need to coalesce with HRIS Profile data
    select
        deel_contract_id as contract_id,
        'prism_contract_status' as field_changed,
        lag(peo_contract_status) over (partition by deel_contract_id order by dbt_updated_at) as previous_prism_contract_status,
        peo_contract_status as new_prism_contract_status,
        null as previous_first_name,
        null as new_first_name,
        null as previous_last_name,
        null as new_last_name,
        null as previous_job_title,
        null as new_job_title,
        null as previous_address,
        null as new_address,
        null as previous_state,
        null as new_state,
        to_timestamp_ntz(dbt_updated_at) as updated_at
    from {{ ref('deel_peo__peo_contracts_snapshot') }}
    qualify
        lower(previous_prism_contract_status) != lower(new_prism_contract_status)

    union all

    select
        deel_contract_id as contract_id,
        'first_name' as field_changed,
        null as previous_prism_contract_status,
        null as new_prism_contract_status,
        lag(first_name) over (partition by deel_contract_id order by dbt_updated_at) as previous_first_name,
        first_name as new_first_name,
        null as previous_last_name,
        null as new_last_name,
        null as previous_job_title,
        null as new_job_title,
        null as previous_address,
        null as new_address,
        null as previous_state,
        null as new_state,
        to_timestamp_ntz(dbt_updated_at) as updated_at
    from {{ ref('deel_peo__peo_contracts_snapshot') }}
    qualify lower(previous_first_name) != lower(new_first_name)

    union all

    select
        deel_contract_id as contract_id,
        'last_name' as field_changed,
        null as previous_prism_contract_status,
        null as new_prism_contract_status,
        null as previous_first_name,
        null as new_first_name,
        lag(last_name) over (partition by deel_contract_id order by dbt_updated_at) as previous_last_name,
        last_name as new_last_name,
        null as previous_job_title,
        null as new_job_title,
        null as previous_address,
        null as new_address,
        null as previous_state,
        null as new_state,
        to_timestamp_ntz(dbt_updated_at) as updated_at
    from {{ ref('deel_peo__peo_contracts_snapshot') }}
    qualify lower(previous_last_name) != lower(new_last_name)

    union all

    -- Job Titles
    select
        contract_id,
        'job_title' as field_changed,
        null as previous_prism_contract_status,
        null as new_prism_contract_status,
        null as previous_first_name,
        null as new_first_name,
        null as previous_last_name,
        null as new_last_name,
        lag(job_title_name) over (partition by contract_id order by dbt_updated_at) as previous_job_title,
        job_title_name as new_job_title,
        null as previous_address,
        null as new_address,
        null as previous_state,
        null as new_state,
        to_timestamp_ntz(dbt_updated_at) as updated_at
    from {{ ref('contract_snapshot') }}
    where contract_type = 'peo'
    qualify lower(previous_job_title) != lower(new_job_title)

    union all

    -- Addresses
    select
        contract_id,
        'address' as field_changed,
        null as previous_prism_contract_status,
        null as new_prism_contract_status,
        null as previous_first_name,
        null as new_first_name,
        null as previous_last_name,
        null as new_last_name,
        null as previous_job_title,
        null as new_job_title,
        lag(address) over (partition by contract_id order by dbt_updated_at) as previous_address,
        address as new_address,
        null as previous_state,
        null as new_state,
        to_timestamp_ntz(dbt_updated_at) as updated_at
    from hris_profile_history
    qualify lower(previous_address) != lower(new_address)

    union all

    -- States
    select
        contract_id,
        'state' as field_changed,
        null as previous_prism_contract_status,
        null as new_prism_contract_status,
        null as previous_first_name,
        null as new_first_name,
        null as previous_last_name,
        null as new_last_name,
        null as previous_job_title,
        null as new_job_title,
        null as previous_address,
        null as new_address,
        lag(state) over (partition by contract_id order by dbt_updated_at) as previous_state,
        state as new_state,
        to_timestamp_ntz(dbt_updated_at) as updated_at
    from hris_profile_history
    qualify lower(previous_state) != lower(new_state)
)

select
    {{ dbt_utils.generate_surrogate_key(['contract_id', 'field_changed', 'updated_at']) }} as unique_key,
    *
from final
