-- int_contract_country_mapping.sql
{{
 config(
   materialized = 'table',
   schema = 'contracts',
   tags = ['hourly']
 )
}}

-- Standardize country fields to 2 letter code from worker profile source
with worker_profiles as (
    select
        worker_profile.contract_id,
        case
            when length(worker_profile.residential_country) = 2 then worker_profile.residential_country
            when length(worker_profile.residential_country) > 2 and res_country.name is null then null
            else res_country.alpha_2
        end as residential_country,
        case
            when length(worker_profile.citizen_country) = 2 then worker_profile.citizen_country
            else citizen_country.alpha_2
        end as citizen_country,
        worker_profile.tax_residence_country,
        worker_profile.company_data
    from {{ ref('int_worker_profile_to_contract_mapping') }} as worker_profile
        left join {{ ref('stg_seeds_countries') }} as res_country
            on worker_profile.residential_country = res_country.name
        left join {{ ref('stg_seeds_countries') }} as citizen_country
            on worker_profile.citizen_country = citizen_country.name
),

-- Union all contract/worker country fields for each contract type
country_fields as (

    -- IC Shield sources
    select
        c.contract_id,
        c.contract_oid,
        c.contract_type_main,
        c.country as contract_country, -- use country (shown as tax residency in UI) as proxy
        c.state as contract_state,
        worker_profiles.residential_country as worker_residential_country,
        c.country as worker_tax_residence_country,
        worker_profiles.citizen_country as worker_citizen_country,
        c.client_legal_entity_id as contract_owning_legal_entity_id,
        lg.country_code as contract_owning_legal_entity_country,
        shield_msa_contract.client_legal_entity_id as client_legal_entity_id,
        msa_lg.country_code as client_legal_entity_country

    from {{ ref('stg_deel_public__contract') }} as c
        left join {{ ref('stg_deel_public__shield_contracts') }} as shield_contracts
            on c.contract_id = shield_contracts.contract_id
        left join worker_profiles
            on c.contract_id = worker_profiles.contract_id
        left join {{ ref('stg_deel_public__legal_entities') }} as lg
            on c.client_legal_entity_id = lg.legal_entity_id
        left join {{ ref('int_contract_msa') }} as msa
            on c.contract_id = msa.contract_id
        left join {{ ref('stg_deel_public__contract') }} as shield_msa_contract
            on msa.msa_contract_id = shield_msa_contract.contract_id
        left join {{ ref('stg_deel_public__legal_entities') }} as msa_lg
            on shield_msa_contract.client_legal_entity_id = msa_lg.legal_entity_id
    where c.contract_type_main = 'ic' and shield_contracts.contract_id is not null

    union all

    -- IC non-Shield sources
    select
        c.contract_id,
        c.contract_oid,
        c.contract_type_main,
        c.country as contract_country,
        c.state as contract_state,
        worker_profiles.residential_country as worker_residential_country,
        c.country as worker_tax_residence_country,
        worker_profiles.citizen_country as worker_citizen_country,
        c.client_legal_entity_id as contract_owning_legal_entity_id,
        lg.country_code as contract_owning_legal_entity_country,
        c.client_legal_entity_id as client_legal_entity_id,
        lg.country_code as client_legal_entity_country

    from {{ ref('stg_deel_public__contract') }} as c
        left join {{ ref('stg_deel_public__shield_contracts') }} as shield_contracts
            on c.contract_id = shield_contracts.contract_id
        left join worker_profiles
            on c.contract_id = worker_profiles.contract_id
        left join {{ ref('stg_deel_public__legal_entities') }} as lg
            on c.client_legal_entity_id = lg.legal_entity_id
    where c.contract_type_main = 'ic' and shield_contracts.contract_id is null

    union all

    -- EOR sources
    select
        c.contract_id,
        c.contract_oid,
        c.contract_type_main,
        coalesce(et.country, eor_contracts.employment_country) as contract_country,
        case
            when
                employment_country in ('US', 'CA')
                then
                    coalesce(
                        eor_contracts.employment_state,
                        worker_profiles.company_data['personal']['province']::varchar,
                        worker_profiles.company_data['province']::varchar,
                        worker_profiles.company_data['state']::varchar,
                        worker_profiles.company_data['personal']['state']::varchar
                    )
            else eor_contracts.employment_state
        end as contract_state,
        worker_profiles.residential_country as worker_residential_country,
        worker_profiles.tax_residence_country as worker_tax_residence_country,
        coalesce(
            worker_profiles.citizen_country,
            case
                when eor_sow.employee_nationality in ('American', 'United States', 'USA') then 'US'
                when eor_sow.employee_nationality = 'CAN' then 'CA'
                when eor_sow.employee_nationality = 'South African' then 'ZA'
                when eor_sow.employee_nationality = 'N/A' then null
                else eor_sow.employee_nationality
            end
        ) as worker_citizen_country,
        eors.legal_entity_id as contract_owning_legal_entity_id,
        eors.country as contract_owning_legal_entity_country,
        c.client_legal_entity_id as client_legal_entity_id,
        lg.country_code as client_legal_entity_country

    from {{ ref('stg_deel_public__contract') }} as c
        left join {{ ref('stg_deel_public__eor_contracts') }} as eor_contracts
            on c.contract_id = eor_contracts.contract_id
        left join worker_profiles
            on c.contract_id = worker_profiles.contract_id
        left join {{ ref('int_eor_contract_mapping') }} as eor
            on c.contract_id = eor.contract_id
        left join {{ ref('int_eors') }} as eors
            on eor.eor_id = eors.eor_id
        left join {{ ref('stg_deel_public_eor__eor_sow') }} as eor_sow
            on
                eor_contracts.eor_contract_id = eor_sow.eor_contract_id
                and eor_sow.status = 'active'
        left join {{ ref('stg_deel_public__hris_profiles') }} as hris
            on c.hris_profile_id = hris.hris_profile_id
        left join {{ ref('stg_deel_public__legal_entities') }} as lg
            on c.client_legal_entity_id = lg.legal_entity_id
        left join {{ ref('int_employment_terms') }} as et
            on
                c.contract_id = et.contract_id
                and et.is_active_employment_term
    where c.contract_type_main = 'eor'

    union all

    -- PEO sources
    select
        c.contract_id,
        c.contract_oid,
        c.contract_type_main,
        c.country as contract_country,
        c.state as contract_state,
        worker_profiles.residential_country as worker_residential_country,
        worker_profiles.tax_residence_country as worker_tax_residence_country,
        worker_profiles.citizen_country as worker_citizen_country,
        c.client_legal_entity_id as contract_owning_legal_entity_id,
        lg.country_code as contract_owning_legal_entity_country,
        c.client_legal_entity_id as client_legal_entity_id,
        lg.country_code as client_legal_entity_country

    from {{ ref('stg_deel_public__contract') }} as c
        left join worker_profiles
            on c.contract_id = worker_profiles.contract_id
        left join {{ ref('stg_deel_public__legal_entities') }} as lg
            on c.client_legal_entity_id = lg.legal_entity_id
    where c.contract_type_main = 'peo'

    union all

    -- GP sources
    select
        c.contract_id,
        c.contract_oid,
        c.contract_type_main,
        c.country as contract_country,
        c.state as contract_state,
        a.country as worker_residential_country,
        null as worker_tax_residence_country,
        pn.code as worker_citizen_country,
        c.client_legal_entity_id as contract_owning_legal_entity_id,
        lg.country_code as contract_owning_legal_entity_country,
        c.client_legal_entity_id as client_legal_entity_id,
        lg.country_code as client_legal_entity_country

    from {{ ref('stg_deel_public__contract') }} as c
        left join worker_profiles
            on c.contract_id = worker_profiles.contract_id
        left join {{ ref('stg_deel_public__legal_entities') }} as lg
            on c.client_legal_entity_id = lg.legal_entity_id
        left join {{ ref('stg_deel_public__contract_addresses') }} as ca
            on c.contract_id = ca.contract_id
        left join {{ ref('stg_deel_public__addresses') }} as a
            on ca.address_id = a.address_id
        left join {{ ref('stg_deel_public__hris_profile_nationalities') }} as pn
            on c.hris_profile_id = pn.hris_profile_id
    where c.contract_type_main = 'gp'

    union all

    -- HRIS & CMOD sources
    select
        c.contract_id,
        c.contract_oid,
        c.contract_type_main,
        c.country as contract_country,
        c.state as contract_state,
        a.country as worker_residential_country,
        worker_profiles.tax_residence_country as worker_tax_residence_country,
        hpn.code as worker_citizen_country,
        c.client_legal_entity_id as contract_owning_legal_entity_id,
        lg.country_code as contract_owning_legal_entity_country,
        c.client_legal_entity_id as client_legal_entity_id,
        lg.country_code as client_legal_entity_country

    from {{ ref('stg_deel_public__contract') }} as c
        left join worker_profiles
            on c.contract_id = worker_profiles.contract_id
        left join {{ ref('stg_deel_public__legal_entities') }} as lg
            on c.client_legal_entity_id = lg.legal_entity_id
        left join {{ ref('stg_deel_public__hris_profile_addresses') }} as hpa
            on c.hris_profile_id = hpa.hris_profile_id
        left join {{ ref('stg_deel_public__hris_profile_nationalities') }} as hpn
            on c.hris_profile_id = hpn.hris_profile_id
        left join {{ ref('stg_deel_public__addresses') }} as a
            on hpa.address_id = a.address_id
    where c.contract_type_main in ('hris', 'cmod')
),

-- Select one of the citizenships to display for people with multiple citizenships
random_citizen_country_selection as (
    select
        contract_id,
        contract_oid,
        contract_type_main,
        contract_country,
        contract_state,
        worker_residential_country,
        worker_tax_residence_country,
        worker_citizen_country,
        contract_owning_legal_entity_id,
        contract_owning_legal_entity_country,
        client_legal_entity_id,
        client_legal_entity_country
    from country_fields
    qualify row_number() over (partition by contract_id order by worker_tax_residence_country) = 1
    -- select the citizenship based on tax residency
),

-- Create an array column to display all the citizenships a worker have
aggregated_data as (
    select
        contract_id,
        array_agg(worker_citizen_country) as worker_citizen_country_array
    from country_fields
    group by contract_id
),

final as (
    select
        r.contract_id,
        r.contract_oid,
        r.contract_type_main,
        r.contract_country,
        r.contract_state,
        r.worker_residential_country,
        r.worker_tax_residence_country,
        r.worker_citizen_country,
        a.worker_citizen_country_array,
        r.contract_owning_legal_entity_id,
        r.contract_owning_legal_entity_country,
        r.client_legal_entity_id,
        r.client_legal_entity_country
    from random_citizen_country_selection as r
        left join aggregated_data as a
            on r.contract_id = a.contract_id
)

select *
from final
