-- dim_immigration_cases_source.sql

{{
  config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_CUSTOMER_ANALYTICS_REPORTING_DB'),
    unique_key = 'case_id',
    schema = 'ddd_immigration',
    tags = ['ddd', 'ddd_source'],
    enabled = False
  )
}}

with final as (
    select
        -- IDs
        cases.case_id as case_id,
        org.organization_uuid as organization_id,
        cases.contract_oid as contract_id,
        hp.hris_profile_oid as applicant_deel_people_id,
        contracts.legal_entity_id,
        contracts.group_id,

        -- Strings
        countries.name as country_name,
        ct.case_type_friendly_name as case_type,
        cases.status,
        pt.process_type_friendly_name as process,
        ps.process_status_friendly_name as process_status,


        -- Dates
        cases.created_at::date as created_date,
        cases.expected_completion_date

    from {{ ref('stg_deel_mobility__cases') }} as cases
        left join {{ ref('stg_deel_mobility__case_types') }} as ct
            on cases.case_type_id = ct.case_type_id
        left join {{ ref('stg_deel_public__hris_profiles') }} as hp
            on cases.applicant_id = hp.hris_profile_oid
        left join {{ ref('stg_deel_public__organizations') }} as org
            on hp.organization_id = org.organization_id
        left join {{ ref('stg_seeds_countries') }} as countries
            on cases.country = countries.alpha_2
        left join {{ ref('stg_deel_mobility__processes') }} as pr
            on cases.current_process_id = pr.process_id
        left join {{ ref('stg_deel_mobility__process_types') }} as pt
            on pr.process_type_id = pt.process_type_id
        left join {{ ref('stg_deel_mobility__process_status_updates') }} as psu
            on pr.last_process_status_update_id = psu.process_status_update_id
        left join {{ ref('stg_deel_mobility__process_statuses') }} as ps
            on psu.process_status_id = ps.process_status_id
        left join {{ ref('ddd_int_worker_contracts') }} as contracts
            on cases.contract_oid = contracts.contract_oid
    where
        cases.deleted_at is null
        and org.organization_uuid is not null
        and cases.status != 'CLOSED'
)

select *
from final
