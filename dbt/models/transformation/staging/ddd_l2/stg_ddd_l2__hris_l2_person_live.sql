-- stg_ddd_l2__hris_l2_person_live

{{
  config(
    materialized = 'view',
    schema = 'ddd_l2',
    tags = ['ddd_source']
  )
}}

with final as (
    select
        -- Primary Key
        id as deel_people_id,

        -- IDs
        organization_id,
        external_id,
        _transaction_id as transaction_id,
        slack_user_id,
        _id,
        worker_id,

        -- Strings
        work_email,
        preferred_first_name,
        personal_email,
        legal_first_name,
        legal_last_name,
        hiring_type,
        birthday,
        _source_schema as source_schema,
        preferred_last_name,
        _version as version,
        hiring_status,
        _source_table as source_table,
        pic_url,

        -- Numerics

        -- Booleans

        -- Dates
        start_date,
        date_of_birth,

        -- Timestamps
        updated_at,
        _processing_timestamp as processing_timestamp,
        created_at,
        _source_ts_ms as source_system_timestamp,

        -- Semi-structured data
        citizenships,
        phone_numbers,
        demographics,
        addresses,
        emergency_contacts

        -- Other

    from {{ source('ddd_l2', 'hris_l2_person_live') }}
)

select *
from final
