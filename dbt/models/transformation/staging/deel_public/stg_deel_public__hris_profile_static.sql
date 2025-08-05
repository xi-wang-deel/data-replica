-- stg_deel_public__hris_profile_static.sql

{{
  config(
    materialized = 'view',
    schema = 'deel_public',
    tags = ['hourly']
  )
}}

with final as (
    select
        id as internal_static_id,
        hris_profile_id,
        client_legal_entity_id,
        primary_contract_id,
        direct_manager_id,
        hiring_status,
        hiring_type,
        country,
        state,
        job_title,
        currency,
        contract_coverage,
        worker_entity_type,

        has_contract_on_probation,
        worker_termination_last_date_of_work::date as worker_termination_last_date_of_work,

        created_at,
        updated_at,
        oldest_contract_start_date,
        completion_date,
        _fivetran_synced
    from {{ source('deel_public', 'hris_profile_static') }}
    where _fivetran_deleted = false
)

select *
from final
